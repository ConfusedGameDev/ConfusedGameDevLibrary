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
    /// Depth-compositing check for Tier C scene shaders (FR-16): renders a study on a proxy cube together with
    /// two ordinary URP Lit objects, one pushed into the proxy and one in front of it, in a throw-away preview
    /// scene. The open scene is not touched.
    /// </summary>
    public static class GlslStudiesSceneCheck
    {
        /// <summary>All scene shaders in the collection, by shader name.</summary>
        public static List<string> SceneShaders()
        {
            string root = GlslStudiesPaths.ToAssetPath(Path.Combine(GlslStudiesPaths.graphicsRoot, "Shaders", "Scenes"));
            return AssetDatabase.FindAssets("t:Shader", new[] { root })
                .Select(AssetDatabase.GUIDToAssetPath).Where(p => p.EndsWith(".shader")).OrderBy(p => p, StringComparer.Ordinal)
                .Select(p => AssetDatabase.LoadAssetAtPath<Shader>(p)).Where(s => s != null).Select(s => s.name).ToList();
        }

        /// <summary>Batch entry: -executeMethod ...GlslStudiesSceneCheck.RenderBatch -gsOut DIR [-gsFilter TEXT] [-gsSize N] [-gsQuality 0..2]</summary>
        public static void RenderBatch()
        {
            int code = 0;
            try
            {
                var args = Environment.GetCommandLineArgs();
                string Arg(string n) { int i = Array.IndexOf(args, n); return i >= 0 && i + 1 < args.Length ? args[i + 1] : null; }
                if (string.IsNullOrEmpty(Shader.globalRenderPipeline))
                    Shader.globalRenderPipeline = "UniversalPipeline,LightweightPipeline";
                string summary = Render(Arg("-gsFilter"), Arg("-gsOut") ?? Path.Combine(Path.GetTempPath(), "GlslStudiesScenes"),
                    int.TryParse(Arg("-gsSize"), out int s) ? s : 384, true, int.TryParse(Arg("-gsQuality"), out int q) ? q : 2, true);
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

        /// <summary>
        /// Renders every scene shader whose name contains <paramref name="filter"/> to PNGs in
        /// <paramref name="outDir"/> and returns a summary that lists shader errors.
        /// </summary>
        public static string Render(string filter, string outDir, int size = 384, bool props = true, int quality = 2, bool skipExisting = false)
        {
            bool wasAsync = ShaderUtil.allowAsyncCompilation;
            ShaderUtil.allowAsyncCompilation = false;
            var problems = new List<string>();
            int done = 0;
            var scene = EditorSceneManager.NewPreviewScene();
            var made = new List<UnityEngine.Object>();
            var costs = new List<string> { "study	ms per 1080p frame where it fills the view	result" };
            string costsFile = Path.Combine(outDir, "costs.tsv");
            if (skipExisting && File.Exists(costsFile))
                costs = File.ReadAllLines(costsFile).ToList();
            try
            {
                Directory.CreateDirectory(outDir);
                var lit = Shader.Find("Universal Render Pipeline/Lit");

                GameObject Add(GameObject go)
                {
                    EditorSceneManager.MoveGameObjectToScene(go, scene);
                    return go;
                }

                Material Lit(Color c)
                {
                    var m = new Material(lit);
                    m.SetColor("_BaseColor", c);
                    made.Add(m);
                    return m;
                }

                var lightGo = Add(new GameObject("Key Light"));
                var light = lightGo.AddComponent<Light>();
                light.type = LightType.Directional;
                light.intensity = 1.2f;
                lightGo.transform.rotation = Quaternion.Euler(40f, 30f, 0f);

                var proxy = Add(GameObject.CreatePrimitive(PrimitiveType.Cube));
                var ground = Add(GameObject.CreatePrimitive(PrimitiveType.Cube));
                ground.transform.position = new Vector3(0f, -0.55f, 0f);
                ground.transform.localScale = new Vector3(4f, 0.1f, 4f);
                ground.GetComponent<MeshRenderer>().sharedMaterial = Lit(new Color(0.35f, 0.35f, 0.38f));

                if (props)
                {
                    // One sphere half inside the proxy (must cut into the study), one post in front of it (must cover it).
                    var inside = Add(GameObject.CreatePrimitive(PrimitiveType.Sphere));
                    inside.transform.position = new Vector3(0.38f, -0.2f, -0.1f);
                    inside.transform.localScale = Vector3.one * 0.45f;
                    inside.GetComponent<MeshRenderer>().sharedMaterial = Lit(new Color(0.9f, 0.25f, 0.2f));
                    var front = Add(GameObject.CreatePrimitive(PrimitiveType.Cube));
                    front.transform.position = new Vector3(0.1f, -0.1f, -0.8f);
                    front.transform.localScale = new Vector3(0.12f, 0.8f, 0.12f);
                    front.GetComponent<MeshRenderer>().sharedMaterial = Lit(new Color(0.2f, 0.5f, 0.9f));
                }

                var camGo = Add(new GameObject("Camera"));
                var cam = camGo.AddComponent<Camera>();
                cam.scene = scene;
                cam.fieldOfView = 40f;
                cam.nearClipPlane = 0.05f;
                cam.farClipPlane = 50f;
                cam.clearFlags = CameraClearFlags.SolidColor;
                cam.backgroundColor = new Color(0.08f, 0.09f, 0.11f);
                camGo.transform.position = new Vector3(0.9f, 0.75f, -2.1f);
                camGo.transform.LookAt(new Vector3(0f, -0.1f, 0f));

                foreach (string name in SceneShaders())
                {
                    if (!string.IsNullOrEmpty(filter) && name.IndexOf(filter, StringComparison.OrdinalIgnoreCase) < 0)
                        continue;
                    if (skipExisting && File.Exists(Path.Combine(outDir, name.Split('/').Reverse().Skip(1).First() + " - " + name.Substring(name.LastIndexOf('/') + 1) + ".png")))
                        continue;
                    var shader = Shader.Find(name);
                    var mat = new Material(shader);
                    made.Add(mat);
                    mat.SetFloat("_GsQuality", quality);
                    foreach (string k in new[] { "_GSQUALITY_LOW", "_GSQUALITY_MEDIUM", "_GSQUALITY_HIGH" })
                        mat.DisableKeyword(k);
                    mat.EnableKeyword(new[] { "_GSQUALITY_LOW", "_GSQUALITY_MEDIUM", "_GSQUALITY_HIGH" }[Mathf.Clamp(quality, 0, 2)]);
                    proxy.GetComponent<MeshRenderer>().sharedMaterial = mat;

                    // Never draw the whole view at once: a heavy study in one long draw makes Windows reset the GPU
                    // (it took the Editor down twice). The view is rendered in small tiles, and the first, tiny
                    // tile is timed so a study that is too slow even for that is reported instead of drawn.
                    const int tile = 48;
                    int tiles = Mathf.Max(1, size / tile);
                    var baseProj = cam.projectionMatrix;
                    Matrix4x4 Crop(float x0, float y0, float w)   // NDC window (0..1 coordinates) to the full target
                    {
                        var m = Matrix4x4.identity;
                        m.m00 = 1f / w; m.m11 = 1f / w;
                        m.m03 = (1f - 2f * x0 - w) / w; m.m13 = (1f - 2f * y0 - w) / w;
                        return m * baseProj;
                    }

                    double Draw(RenderTexture target, float x0, float y0, float w, Texture2D into, int dx, int dy)
                    {
                        cam.projectionMatrix = Crop(x0, y0, w);
                        var sw = System.Diagnostics.Stopwatch.StartNew();
                        var request = new RenderPipeline.StandardRequest { destination = target };
                        if (RenderPipeline.SupportsRenderRequest(cam, request))
                            RenderPipeline.SubmitRenderRequest(cam, request);
                        else
                        {
                            cam.targetTexture = target;
                            cam.Render();
                            cam.targetTexture = null;
                        }
                        var prev = RenderTexture.active;
                        RenderTexture.active = target;
                        into.ReadPixels(new Rect(0, 0, target.width, target.height), dx, dy);   // waits for the GPU
                        RenderTexture.active = prev;
                        return sw.Elapsed.TotalMilliseconds;
                    }

                    // Cost probe: a patch at the view centre, where the study fills the view. Start tiny (this draw
                    // also compiles the shader) and grow the patch only while a draw stays short.
                    double msPerPixel = 0.0;
                    foreach (int n in new[] { 8, 32, 96 })
                    {
                        if (msPerPixel * n * n > 250.0)
                            break;
                        var probeRt = new RenderTexture(n, n, 24, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB);
                        var probeTex = new Texture2D(n, n, TextureFormat.RGBA32, false);
                        float w = n / (float)size, c0 = 0.5f - 0.5f * w;
                        Draw(probeRt, c0, c0, w, probeTex, 0, 0);
                        proxy.SetActive(false);
                        double empty = Math.Min(Draw(probeRt, c0, c0, w, probeTex, 0, 0), Draw(probeRt, c0, c0, w, probeTex, 0, 0));
                        proxy.SetActive(true);
                        double probe = Math.Min(Draw(probeRt, c0, c0, w, probeTex, 0, 0), Draw(probeRt, c0, c0, w, probeTex, 0, 0));
                        probeRt.Release();
                        UnityEngine.Object.DestroyImmediate(probeRt);
                        UnityEngine.Object.DestroyImmediate(probeTex);
                        msPerPixel = Math.Max(0.0, probe - empty) / (n * n);
                    }
                    double ms1080 = msPerPixel * 1920.0 * 1080.0;
                    string file = name.Substring(name.LastIndexOf('/') + 1);
                    string coll = name.Split('/').Reverse().Skip(1).First();
                    var errs = ShaderUtil.GetShaderMessages(shader)
                        .Where(m => m.severity == UnityEditor.Rendering.ShaderCompilerMessageSeverity.Error)
                        .Select(m => $"{name}: {m.message} ({m.file}:{m.line})").Distinct().ToList();
                    if (errs.Count > 0)
                    {
                        problems.AddRange(errs.Take(3));
                    }
                    else if (msPerPixel * tile * tile > 400.0)
                    {
                        costs.Add($"{coll}/{file}	{ms1080:F0}	not rendered: too slow to draw safely");
                    }
                    else
                    {
                        var rt = new RenderTexture(tile, tile, 24, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB);
                        var tex = new Texture2D(tiles * tile, tiles * tile, TextureFormat.RGBA32, false);
                        for (int ty = 0; ty < tiles; ty++)
                        {
                            for (int tx = 0; tx < tiles; tx++)
                                Draw(rt, tx / (float)tiles, ty / (float)tiles, 1f / tiles, tex, tx * tile, ty * tile);
                        }
                        File.WriteAllBytes(Path.Combine(outDir, coll + " - " + file + ".png"), tex.EncodeToPNG());
                        UnityEngine.Object.DestroyImmediate(tex);
                        rt.Release();
                        UnityEngine.Object.DestroyImmediate(rt);
                        costs.Add($"{coll}/{file}	{ms1080:F0}	rendered");
                        done++;
                    }
                    cam.projectionMatrix = baseProj;
                    File.WriteAllLines(Path.Combine(outDir, "costs.tsv"), costs);
                }
            }
            finally
            {
                foreach (var o in made)
                    UnityEngine.Object.DestroyImmediate(o);
                EditorSceneManager.ClosePreviewScene(scene);
                ShaderUtil.allowAsyncCompilation = wasAsync;
            }
            return $"rendered {done} scene shaders -> {outDir}" + (problems.Count > 0 ? "; PROBLEMS:\n" + string.Join("\n", problems) : "");
        }
    }
}
