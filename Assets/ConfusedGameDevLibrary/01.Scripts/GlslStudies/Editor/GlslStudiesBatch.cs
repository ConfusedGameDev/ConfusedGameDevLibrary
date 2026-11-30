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
                    var rt = new RenderTexture(item.width, item.height, 0, RenderTextureFormat.ARGB32, RenderTextureReadWrite.Linear);
                    Graphics.Blit(null, rt, mat);
                    Directory.CreateDirectory(Path.GetDirectoryName(item.output));
                    Save(rt, item.output, linear: true);
                    rt.Release();
                    UnityEngine.Object.DestroyImmediate(mat);
                    Debug.Log($"[GLSL Studies] parity render {item.shader} -> {item.output}");
                }
            });
        }

        // ------------------------------------------------------------------ helpers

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

        static string Arg(string name)
        {
            var args = Environment.GetCommandLineArgs();
            int i = Array.IndexOf(args, name);
            return i >= 0 && i + 1 < args.Length ? args[i + 1] : null;
        }
    }
}
