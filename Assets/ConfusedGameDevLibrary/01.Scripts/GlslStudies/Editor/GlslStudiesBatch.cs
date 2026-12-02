using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;

namespace ConfusedGameDev.GlslStudies.Editor
{
    /// <summary>
    /// Batch-mode entry points used by the parity harness and by CI:
    ///   -executeMethod ConfusedGameDev.GlslStudies.Editor.GlslStudiesBatch.RenderSamples -gsOut DIR
    ///   -executeMethod ConfusedGameDev.GlslStudies.Editor.GlslStudiesBatch.RenderParity  -gsJob FILE.json
    /// Both compile shaders synchronously, fail on any shader error and quit with a non-zero exit code.
    /// </summary>
    public static class GlslStudiesBatch
    {
        const string k_Menu = "Tools/ConfusedGameDev/GLSL Studies/";

        [Serializable]
        class ParityJob { public ParityItem[] items; }

        [Serializable]
        class ParityItem { public string shader; public string output; public int width = 512; public int height = 512; public float time; }

        // ------------------------------------------------------------------ sample materials (FR-15)

        [MenuItem(k_Menu + "Create Sample Materials", priority = 20)]
        public static void CreateSampleMaterials()
        {
            string root = GlslStudiesPaths.ToAssetPath(GlslStudiesPaths.graphsRoot);
            foreach (string guid in AssetDatabase.FindAssets("t:Shader", new[] { root }))
            {
                string graphPath = AssetDatabase.GUIDToAssetPath(guid);
                if (!graphPath.EndsWith(".shadergraph"))
                    continue;
                var shader = AssetDatabase.LoadAssetAtPath<Shader>(graphPath);
                string matPath = Path.ChangeExtension(graphPath, ".mat");
                var mat = AssetDatabase.LoadAssetAtPath<Material>(matPath);
                if (mat == null)
                {
                    mat = new Material(shader) { name = Path.GetFileNameWithoutExtension(matPath) };
                    AssetDatabase.CreateAsset(mat, matPath);
                }
                else if (mat.shader != shader)
                {
                    mat.shader = shader;
                    EditorUtility.SetDirty(mat);
                }
            }
            AssetDatabase.SaveAssets();
        }

        // ------------------------------------------------------------------ sample renders

        public static void RenderSamples()
        {
            string outDir = Arg("-gsOut") ?? Path.Combine(Path.GetTempPath(), "GlslStudiesSamples");
            Run(() =>
            {
                CreateSampleMaterials();
                string root = GlslStudiesPaths.ToAssetPath(GlslStudiesPaths.graphsRoot);
                var mats = AssetDatabase.FindAssets("t:Material", new[] { root })
                    .Select(AssetDatabase.GUIDToAssetPath).Distinct().OrderBy(p => p)
                    .Select(AssetDatabase.LoadAssetAtPath<Material>).ToList();
                if (mats.Count == 0)
                    throw new Exception("No sample materials under " + root);

                EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
                var lightGo = new GameObject("Key Light");
                var light = lightGo.AddComponent<Light>();
                light.type = LightType.Directional;
                light.intensity = 1.4f;
                lightGo.transform.rotation = Quaternion.Euler(35f, 35f, 0f);
                RenderSettings.ambientMode = AmbientMode.Flat;
                RenderSettings.ambientLight = new Color(0.25f, 0.27f, 0.3f);

                var quad = GameObject.CreatePrimitive(PrimitiveType.Quad);
                var camGo = new GameObject("Camera");
                var cam = camGo.AddComponent<Camera>();
                cam.orthographic = true;
                cam.orthographicSize = 0.5f;
                cam.transform.position = new Vector3(0, 0, -2);
                cam.clearFlags = CameraClearFlags.SolidColor;
                cam.backgroundColor = Color.black;

                Directory.CreateDirectory(outDir);
                foreach (var mat in mats)
                {
                    quad.GetComponent<MeshRenderer>().sharedMaterial = mat;
                    string file = Path.Combine(outDir, mat.name + ".png");
                    RenderCamera(cam, 512, 512, file);
                    Debug.Log($"[GLSL Studies] rendered {mat.name} -> {file}");
                }
            });
        }

        /// <summary>
        /// Renders every sample material (or those whose path contains <paramref name="filter"/>) to PNGs without
        /// touching the open scene, for an Editor that already has the project open. Returns a summary that lists
        /// shader errors.
        /// </summary>
        public static string RenderSamplesLive(string outDir, string filter, bool skipExisting = false)
        {
            bool wasAsync = ShaderUtil.allowAsyncCompilation;
            ShaderUtil.allowAsyncCompilation = false;
            var problems = new List<string>();
            int done = 0;
            var pru = new PreviewRenderUtility();
            try
            {
                CreateSampleMaterials();
                string root = GlslStudiesPaths.ToAssetPath(GlslStudiesPaths.graphsRoot);
                pru.camera.orthographic = true;
                pru.camera.orthographicSize = 0.5f;
                pru.camera.transform.position = new Vector3(0, 0, -2);
                pru.camera.transform.rotation = Quaternion.identity;
                pru.camera.nearClipPlane = 0.1f;
                pru.camera.farClipPlane = 10f;
                pru.camera.clearFlags = CameraClearFlags.SolidColor;
                pru.camera.backgroundColor = Color.black;
                pru.lights[0].intensity = 1.4f;
                pru.lights[0].transform.rotation = Quaternion.Euler(35f, 35f, 0f);
                pru.lights[1].intensity = 0f;
                pru.ambientColor = new Color(0.25f, 0.27f, 0.3f);
                var quad = Resources.GetBuiltinResource<Mesh>("Quad.fbx");
                Directory.CreateDirectory(outDir);
                foreach (string path in AssetDatabase.FindAssets("t:Material", new[] { root })
                             .Select(AssetDatabase.GUIDToAssetPath).Distinct().OrderBy(x => x))
                {
                    if (!path.EndsWith(".mat") || (!string.IsNullOrEmpty(filter) && path.IndexOf(filter, StringComparison.OrdinalIgnoreCase) < 0))
                        continue;
                    var mat = AssetDatabase.LoadAssetAtPath<Material>(path);
                    if (File.Exists(Path.Combine(outDir, mat.name + ".png")) && skipExisting)
                        continue;
                    // Tiles keep each draw short. Rendering whole 512 x 512 previews in the open Editor once ended
                    // in a D3D12 device-removed error (cause not identified); the tiled path has not.
                    const int size = 512, tiles = 16, tile = size / tiles;
                    var tex = new Texture2D(size, size, TextureFormat.RGBA32, false);
                    for (int ty = 0; ty < tiles; ty++)
                    {
                        for (int tx = 0; tx < tiles; tx++)
                        {
                            float x0 = -0.5f + tx / (float)tiles, y0 = -0.5f + ty / (float)tiles;
                            pru.camera.projectionMatrix = Matrix4x4.Ortho(x0, x0 + 1f / tiles, y0, y0 + 1f / tiles, 0.1f, 10f);
                            pru.BeginStaticPreview(new Rect(0, 0, tile, tile));
                            pru.DrawMesh(quad, Matrix4x4.identity, mat, 0);
                            pru.camera.Render();
                            var part = pru.EndStaticPreview();
                            tex.SetPixels(tx * tile, ty * tile, tile, tile, part.GetPixels());
                            UnityEngine.Object.DestroyImmediate(part);
                        }
                    }
                    tex.Apply();
                    var errs = ShaderUtil.GetShaderMessages(mat.shader)
                        .Where(m => m.severity == UnityEditor.Rendering.ShaderCompilerMessageSeverity.Error)
                        .Select(m => $"{path}: {m.message} ({m.file}:{m.line})").Distinct().ToList();
                    if (errs.Count > 0)
                        problems.AddRange(errs.Take(3));
                    else
                    {
                        File.WriteAllBytes(Path.Combine(outDir, mat.name + ".png"), tex.EncodeToPNG());
                        done++;
                    }
                    UnityEngine.Object.DestroyImmediate(tex);
                }
            }
            finally
            {
                pru.Cleanup();
                ShaderUtil.allowAsyncCompilation = wasAsync;
            }
            return $"rendered {done} samples -> {outDir}" + (problems.Count > 0 ? "; PROBLEMS:\n" + string.Join("\n", problems) : "");
        }

        /// <summary>Batch entry: -executeMethod ...GlslStudiesBatch.RenderSamplesTiled -gsOut DIR [-gsFilter TEXT]</summary>
        public static void RenderSamplesTiled()
        {
            string outDir = Arg("-gsOut") ?? Path.Combine(Path.GetTempPath(), "GlslStudiesSamples");
            int code = 0;
            try
            {
                string summary = RenderSamplesLive(outDir, Arg("-gsFilter"), skipExisting: true);
                Debug.Log("[GLSL Studies] " + summary);
                if (summary.Contains("PROBLEMS"))
                    code = 2;
            }
            catch (Exception e)
            {
                Debug.LogException(e);
                code = 1;
            }
            if (Application.isBatchMode)
                EditorApplication.Exit(code);
        }

        static void RenderCamera(Camera cam, int w, int h, string file)
        {
            var rt = new RenderTexture(w, h, 24, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB);
            var request = new RenderPipeline.StandardRequest { destination = rt };
            if (RenderPipeline.SupportsRenderRequest(cam, request))
                RenderPipeline.SubmitRenderRequest(cam, request);
            else
            {
                cam.targetTexture = rt;
                cam.Render();
                cam.targetTexture = null;
            }
            Save(rt, file, linear: false);
            rt.Release();
        }

        // ------------------------------------------------------------------ parity renders

        public static void RenderParity()
        {
            string jobPath = Arg("-gsJob") ?? throw new ArgumentException("missing -gsJob <file.json>");
            Run(() =>
            {
                var job = JsonUtility.FromJson<ParityJob>(File.ReadAllText(jobPath));
                foreach (var item in job.items)
                {
                    var shader = Shader.Find(item.shader);
                    if (shader == null)
                        throw new Exception("shader not found: " + item.shader);
                    var mat = new Material(shader);
                    mat.SetVector("_Resolution", new Vector4(item.width, item.height, 0, 0));
                    mat.SetFloat("_ProbeTime", item.time);
                    Directory.CreateDirectory(Path.GetDirectoryName(item.output));
                    SaveTiled(mat, item.width, item.height, item.output);
                    UnityEngine.Object.DestroyImmediate(mat);
                    Debug.Log($"[GLSL Studies] parity render {item.shader} -> {item.output}");
                }
            });
        }

        /// <summary>
        /// Same renders as <see cref="RenderParity"/>, for an Editor that already has the project open
        /// (parity.py unity-live). Returns a summary; shader errors are listed in it.
        /// </summary>
        public static string RenderParityJob(string jobPath)
        {
            bool wasAsync = ShaderUtil.allowAsyncCompilation;
            ShaderUtil.allowAsyncCompilation = false;
            var problems = new List<string>();
            int done = 0;
            try
            {
                var job = JsonUtility.FromJson<ParityJob>(File.ReadAllText(jobPath));
                foreach (var item in job.items)
                {
                    var shader = Shader.Find(item.shader);
                    if (shader == null)
                    {
                        problems.Add("shader not found: " + item.shader);
                        continue;
                    }
                    var mat = new Material(shader);
                    mat.SetVector("_Resolution", new Vector4(item.width, item.height, 0, 0));
                    mat.SetFloat("_ProbeTime", item.time);
                    var first = RenderTexture.GetTemporary(8, 8, 0, RenderTextureFormat.ARGB32, RenderTextureReadWrite.Linear);
                    Graphics.Blit(null, first, mat);   // compiles the shader so its messages are available
                    RenderTexture.ReleaseTemporary(first);
                    var errs = ShaderUtil.GetShaderMessages(shader)
                        .Where(m => m.severity == UnityEditor.Rendering.ShaderCompilerMessageSeverity.Error)
                        .Select(m => $"{item.shader}: {m.message} ({m.file}:{m.line})").Distinct().ToList();
                    if (errs.Count > 0)
                    {
                        problems.AddRange(errs.Take(3));
                    }
                    else
                    {
                        Directory.CreateDirectory(Path.GetDirectoryName(item.output));
                        SaveTiled(mat, item.width, item.height, item.output);
                        done++;
                    }
                    UnityEngine.Object.DestroyImmediate(mat);
                }
            }
            finally
            {
                ShaderUtil.allowAsyncCompilation = wasAsync;
            }
            return $"rendered {done} parity cases" + (problems.Count > 0 ? "; PROBLEMS:\n" + string.Join("\n", problems) : "");
        }

        // ------------------------------------------------------------------ helpers

        /// <summary>
        /// Renders a parity material tile by tile (the shader's _Tile maps each tile's UVs) and saves the PNG.
        /// One whole-frame draw of a heavy raymarched study can run long enough for Windows to reset the GPU.
        /// </summary>
        static void SaveTiled(Material mat, int width, int height, string file)
        {
            const int tile = 64;
            int nx = Mathf.Max(1, width / tile), ny = Mathf.Max(1, height / tile);
            int tw = width / nx, th = height / ny;
            var rt = RenderTexture.GetTemporary(tw, th, 0, RenderTextureFormat.ARGB32, RenderTextureReadWrite.Linear);
            var tex = new Texture2D(tw * nx, th * ny, TextureFormat.RGBA32, false, true);
            var prev = RenderTexture.active;
            for (int y = 0; y < ny; y++)
            {
                for (int x = 0; x < nx; x++)
                {
                    mat.SetVector("_Tile", new Vector4(1f / nx, 1f / ny, x / (float)nx, y / (float)ny));
                    Graphics.Blit(null, rt, mat);
                    RenderTexture.active = rt;
                    tex.ReadPixels(new Rect(0, 0, tw, th), x * tw, y * th);
                }
            }
            RenderTexture.active = prev;
            RenderTexture.ReleaseTemporary(rt);
            File.WriteAllBytes(file, tex.EncodeToPNG());
            UnityEngine.Object.DestroyImmediate(tex);
        }

        static void Save(RenderTexture rt, string file, bool linear)
        {
            var prev = RenderTexture.active;
            RenderTexture.active = rt;
            var tex = new Texture2D(rt.width, rt.height, TextureFormat.RGBA32, false, linear);
            tex.ReadPixels(new Rect(0, 0, rt.width, rt.height), 0, 0);
            tex.Apply();
            RenderTexture.active = prev;
            File.WriteAllBytes(file, tex.EncodeToPNG());
            UnityEngine.Object.DestroyImmediate(tex);
        }

        /// <summary>Runs a batch action with synchronous shader compilation; exits non-zero on any shader error.</summary>
        static void Run(Action action)
        {
            var errors = new List<string>();
            Application.LogCallback onLog = (msg, stack, type) =>
            {
                if ((type == LogType.Error || type == LogType.Exception || type == LogType.Assert) &&
                    msg.IndexOf("shader", StringComparison.OrdinalIgnoreCase) >= 0)
                    errors.Add(msg);
            };
            Application.logMessageReceived += onLog;
            int code = 0;
            try
            {
                ShaderUtil.allowAsyncCompilation = false;
                action();
                errors.AddRange(CollectShaderMessages());
                if (errors.Count > 0)
                {
                    code = 2;
                    Debug.LogError("[GLSL Studies] shader errors:\n" + string.Join("\n", errors.Distinct()));
                }
            }
            catch (Exception e)
            {
                Debug.LogException(e);
                code = 1;
            }
            finally
            {
                Application.logMessageReceived -= onLog;
            }
            if (Application.isBatchMode)
                EditorApplication.Exit(code);
        }

        /// <summary>Errors reported for every shader and Shader Graph in the collection's folders.</summary>
        public static IEnumerable<string> CollectShaderMessages()
        {
            var roots = new[] { GlslStudiesPaths.ToAssetPath(GlslStudiesPaths.graphicsRoot) }
                .Concat(Directory.Exists(Path.Combine(GlslStudiesPaths.packageRoot, "99.Testing", "GlslStudies"))
                    ? new[] { GlslStudiesPaths.ToAssetPath(Path.Combine(GlslStudiesPaths.packageRoot, "99.Testing", "GlslStudies")) }
                    : Array.Empty<string>())
                .Where(r => r != null).ToArray();
            foreach (string guid in AssetDatabase.FindAssets("t:Shader", roots))
            {
                string path = AssetDatabase.GUIDToAssetPath(guid);
                var shader = AssetDatabase.LoadAssetAtPath<Shader>(path);
                if (shader == null)
                    continue;
                foreach (var m in ShaderUtil.GetShaderMessages(shader))
                {
                    if (m.severity == UnityEditor.Rendering.ShaderCompilerMessageSeverity.Error)
                        yield return $"{path}: {m.message} ({m.file}:{m.line}) [{m.platform}]";
                }
            }
        }

        [MenuItem(k_Menu + "Check Shader Errors", priority = 21)]
        static void CheckMenu()
        {
            var errs = CollectShaderMessages().ToList();
            if (errs.Count == 0)
                Debug.Log("[GLSL Studies] No shader errors.");
            else
                Debug.LogError("[GLSL Studies] Shader errors:\n" + string.Join("\n", errs));
        }

        /// <summary>Batch entry: -executeMethod ConfusedGameDev.GlslStudies.Editor.GlslStudiesBatch.CheckShaderErrorsBatch. Exits 1 on any error.</summary>
        public static void CheckShaderErrorsBatch()
        {
            AssetDatabase.Refresh();
            var errs = CollectShaderMessages().ToList();
            Debug.Log(errs.Count == 0 ? "[GLSL Studies] No shader errors." : "[GLSL Studies] Shader errors:\n" + string.Join("\n", errs));
            if (Application.isBatchMode)
                EditorApplication.Exit(errs.Count == 0 ? 0 : 1);
        }

        static string Arg(string name)
        {
            var args = Environment.GetCommandLineArgs();
            int i = Array.IndexOf(args, name);
            return i >= 0 && i + 1 < args.Length ? args[i + 1] : null;
        }
    }
}
