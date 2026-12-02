using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;

namespace ConfusedGameDev.GlslStudies.Editor
{
    /// <summary>
    /// Cost rating (PRD "Performance and platform targets"): times each sample graph full-screen at 1920 x 1080
    /// on this machine's GPU and writes GlslStudiesCosts.json next to the graphs.
    /// Bands: Cheap under 1 ms, Medium 1 to 4 ms, Heavy above 4 ms.
    /// </summary>
    public static class GlslStudiesCost
    {
        const int k_Width = 1920, k_Height = 1080;
        const float k_MaxDrawMs = 150f;   // never submit a draw predicted to run longer; extrapolate by pixel count instead

        [Serializable]
        class Entry
        {
            public string key;
            public string graph;
            public float ms;
            public string rating;
            public bool extrapolated;
            public int measuredAt;
        }

        [Serializable]
        class Costs
        {
            public string gpu;
            public string api;
            public string unity;
            public int width = k_Width;
            public int height = k_Height;
            public string method = "full-screen forward pass of the sample graph, minus the same pass of URP Lit";
            public List<Entry> studies = new List<Entry>();
        }

        public static string costsFile => Path.Combine(GlslStudiesPaths.graphicsRoot, "GlslStudiesCosts.json");

        /// <summary>Batch entry: -executeMethod ...GlslStudiesCost.RateSampleCostsBatch [-gsFilter TEXT]</summary>
        public static void RateSampleCostsBatch()
        {
            int code = 0;
            try
            {
                var args = Environment.GetCommandLineArgs();
                int i = Array.IndexOf(args, "-gsFilter");
                string summary = RateSampleCosts(i >= 0 && i + 1 < args.Length ? args[i + 1] : null);
                UnityEngine.Debug.Log("[GLSL Studies] " + summary);
                if (summary.Contains("PROBLEMS"))
                    code = 2;
            }
            catch (Exception e)
            {
                UnityEngine.Debug.LogException(e);
                code = 1;
            }
            if (Application.isBatchMode)
                EditorApplication.Exit(code);
        }

        [MenuItem("Tools/ConfusedGameDev/GLSL Studies/Rate Sample Costs", priority = 30)]
        static void RateMenu() => UnityEngine.Debug.Log("[GLSL Studies] " + RateSampleCosts(null));

        /// <summary>Rates every sample graph (or only those whose path contains <paramref name="filter"/>).</summary>
        public static string RateSampleCosts(string filter)
        {
            GlslStudiesBatch.CreateSampleMaterials();
            bool wasAsync = ShaderUtil.allowAsyncCompilation;
            ShaderUtil.allowAsyncCompilation = false;
            var costs = File.Exists(costsFile) ? JsonUtility.FromJson<Costs>(File.ReadAllText(costsFile)) : new Costs();
            costs.gpu = SystemInfo.graphicsDeviceName;
            costs.api = SystemInfo.graphicsDeviceType.ToString();
            costs.unity = Application.unityVersion;
            var problems = new List<string>();
            int rated = 0;
            // In batch mode nothing has rendered yet, so URP has not announced itself and every graph resolves
            // to its fallback subshader. URP sets this same value when its pipeline instance is created.
            if (string.IsNullOrEmpty(Shader.globalRenderPipeline))
                Shader.globalRenderPipeline = "UniversalPipeline,LightweightPipeline";
            try
            {
                var baseMat = new Material(Shader.Find("Universal Render Pipeline/Lit"));
                string root = GlslStudiesPaths.ToAssetPath(GlslStudiesPaths.graphsRoot);
                foreach (string path in AssetDatabase.FindAssets("t:Material", new[] { root })
                             .Select(AssetDatabase.GUIDToAssetPath).Distinct().OrderBy(p => p))
                {
                    if (!string.IsNullOrEmpty(filter) && path.IndexOf(filter, StringComparison.OrdinalIgnoreCase) < 0)
                        continue;
                    string graphPath = Path.ChangeExtension(path, ".shadergraph");
                    if (!path.EndsWith(".mat") || !File.Exists(graphPath))
                        continue;
                    var m = Regex.Matches(File.ReadAllText(graphPath), "\"m_providerKey\": \"(cgd\\.glslstudies\\.[^\"]+)\"")
                        .Cast<Match>().Select(x => x.Groups[1].Value).FirstOrDefault(k => !k.Contains(".samples."));
                    if (m == null)
                        continue;
                    var mat = AssetDatabase.LoadAssetAtPath<Material>(path);
                    int pass = mat.FindPass("ForwardLit");
                    if (pass < 0)
                    {
                        problems.Add($"{path}: no ForwardLit pass (shader {mat.shader.name}, {mat.passCount} passes)");
                        continue;
                    }
                    var e = Measure(mat, pass, baseMat);
                    var errs = ShaderUtil.GetShaderMessages(mat.shader)
                        .Where(x => x.severity == UnityEditor.Rendering.ShaderCompilerMessageSeverity.Error)
                        .Select(x => $"{path}: {x.message}").Distinct().ToList();
                    if (errs.Count > 0)
                    {
                        problems.AddRange(errs.Take(2));
                        continue;
                    }
                    e.key = m;
                    e.graph = path.Substring(root.Length + 1);
                    costs.studies.RemoveAll(x => x.key == e.key);
                    costs.studies.Add(e);
                    rated++;
                }
                UnityEngine.Object.DestroyImmediate(baseMat);
            }
            finally
            {
                ShaderUtil.allowAsyncCompilation = wasAsync;
            }
            costs.studies = costs.studies.OrderBy(x => x.key, StringComparer.Ordinal).ToList();
            File.WriteAllText(costsFile, JsonUtility.ToJson(costs, true) + "\n");
            AssetDatabase.ImportAsset(GlslStudiesPaths.ToAssetPath(costsFile));
            return $"rated {rated} sample graphs on {costs.gpu} ({costs.api}) -> {costsFile}"
                   + (problems.Count > 0 ? "; PROBLEMS:\n" + string.Join("\n", problems) : "");
        }

        static Entry Measure(Material mat, int pass, Material baseMat)
        {
            // Grow the target only while the next draw is predicted to stay short: heavy studies are extrapolated
            // by pixel count from the largest size that was safe to run.
            var sizes = new[] { new Vector2Int(32, 18), new Vector2Int(160, 90), new Vector2Int(480, 270), new Vector2Int(k_Width, k_Height) };
            float full = k_Width * (float)k_Height;
            float msFull = 0f;
            int measuredAt = 0;
            bool extrapolated = false;
            foreach (var size in sizes)
            {
                float pixels = size.x * (float)size.y;
                if (measuredAt > 0 && msFull * pixels / full > k_MaxDrawMs)
                {
                    extrapolated = true;
                    break;
                }
                float ms = Mathf.Max(0f, DrawMs(mat, pass, size) - DrawMs(baseMat, baseMat.FindPass("ForwardLit"), size));
                msFull = ms * full / pixels;
                measuredAt = size.y;
            }
            return new Entry
            {
                ms = (float)Math.Round(msFull, 3), extrapolated = extrapolated, measuredAt = measuredAt,
                rating = msFull < 1f ? "Cheap" : msFull <= 4f ? "Medium" : "Heavy"
            };
        }

        /// <summary>Average wall time of one full-target draw, GPU-synchronised by a 1-pixel readback.</summary>
        static float DrawMs(Material mat, int pass, Vector2Int size)
        {
            var rt = RenderTexture.GetTemporary(size.x, size.y, 24, RenderTextureFormat.ARGBHalf);
            var mesh = Resources.GetBuiltinResource<Mesh>("Quad.fbx");
            var cmd = new CommandBuffer { name = "GLSL Studies cost" };
            cmd.SetRenderTarget(rt);
            cmd.ClearRenderTarget(true, true, Color.black);
            cmd.SetViewProjectionMatrices(Matrix4x4.identity, Matrix4x4.Ortho(-0.5f, 0.5f, -0.5f, 0.5f, -1f, 1f));
            cmd.DrawMesh(mesh, Matrix4x4.identity, mat, 0, Mathf.Max(pass, 0));
            var probe = new Texture2D(1, 1, TextureFormat.RGBAHalf, false, true);

            void Sync()
            {
                var prev = RenderTexture.active;
                RenderTexture.active = rt;
                probe.ReadPixels(new Rect(size.x / 2, size.y / 2, 1, 1), 0, 0);
                RenderTexture.active = prev;
            }

            Graphics.ExecuteCommandBuffer(cmd);   // warm-up: compiles the variant
            Sync();
            var sw = Stopwatch.StartNew();
            Graphics.ExecuteCommandBuffer(cmd);
            Sync();
            double one = sw.Elapsed.TotalMilliseconds;
            int n = Mathf.Clamp((int)(200.0 / Math.Max(one, 0.05)), 1, 64);
            double ms = double.MaxValue;
            for (int rep = 0; rep < 3; rep++)   // best of three: the first timings still carry compile and upload work
            {
                sw.Restart();
                for (int i = 0; i < n; i++)
                    Graphics.ExecuteCommandBuffer(cmd);
                Sync();
                ms = Math.Min(ms, sw.Elapsed.TotalMilliseconds / n);
            }
            cmd.Release();
            UnityEngine.Object.DestroyImmediate(probe);
            RenderTexture.ReleaseTemporary(rt);
            return (float)ms;
        }
    }
}
