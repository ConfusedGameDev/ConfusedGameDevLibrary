using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;

namespace ConfusedGameDev.GlslStudies.Editor
{
    /// <summary>
    /// Generates the showcase galleries (PRD FR-26): one scene per collection under Assets/GlslStudiesShowcase,
    /// every study on its preview mesh (the "display" field of its sample spec; Tier C scenes on a cube), with a
    /// label. Heavy and Tier C studies are gated by <see cref="GlslStudiesShowcaseFocus"/>. Re-running replaces
    /// the scenes; the materials it creates (Tier C, shared) are updated in place so their GUIDs survive.
    /// The galleries live outside the package folder on purpose: the package ships everything under its root, and
    /// <see cref="MirrorToSamples"/> copies them (with their .meta files) into Samples~, so an imported sample must not
    /// share GUIDs with assets the package already ships.
    /// </summary>
    public static class GlslStudiesShowcase
    {
        const int k_Columns = 6;
        const float k_SpacingX = 1.6f, k_SpacingZ = 2.0f, k_StandHeight = 0.6f, k_StandSize = 1.1f;

        /// <summary>Tier C studies that are live only on request: the barnacle study reset the GPU in the M3 depth check.</summary>
        static readonly HashSet<string> s_Manual = new HashSet<string> { "fungi_marine/05_acorn_barnacle_cluster" };

        public const string Folder = "Assets/GlslStudiesShowcase";
        public const string SampleName = "GLSL Studies Showcase";

        /// <summary>Samples~/GLSL Studies Showcase in the package, or null when the package is not editable (installed, not embedded under Assets).</summary>
        public static string SampleFolder
        {
            get
            {
                string assetPath = GlslStudiesPaths.ToAssetPath(GlslStudiesPaths.packageRoot);
                if (assetPath == null || !assetPath.StartsWith("Assets/"))
                    return null;
                return Path.Combine(GlslStudiesPaths.packageRoot, "Samples~", SampleName);
            }
        }

        class Entry
        {
            public string collection, study, name, tier, display, rating;
            public float ms;
            public Material material;
            public GlslStudiesShowcasePlinth.Gate gate;
        }

        [System.Serializable] class CostFile { public CostRow[] studies; }
        [System.Serializable] class CostRow { public string graph; public float ms; public string rating; }

        [MenuItem("Tools/ConfusedGameDev/GLSL Studies/Generate Showcase Scenes", priority = 61)]
        public static void GenerateMenu()
        {
            if (!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo())
                return;
            var current = EditorSceneManager.GetActiveScene().path;
            var written = Generate();
            if (!string.IsNullOrEmpty(current))
                EditorSceneManager.OpenScene(current);
            Debug.Log($"[GLSL Studies] {written.Count} showcase scenes written to {Folder}");
            LogMirror(MirrorToSamples());
        }

        [MenuItem("Tools/ConfusedGameDev/GLSL Studies/Copy Showcase To Package Sample", priority = 62)]
        public static void MirrorMenu() => LogMirror(MirrorToSamples());

        static void LogMirror(int files)
        {
            if (files >= 0)
                Debug.Log($"[GLSL Studies] showcase sample: {files} files copied to {SampleFolder}");
            else
                Debug.Log("[GLSL Studies] showcase sample not updated: the package is not embedded under Assets");
        }

        /// <summary>
        /// Replaces Samples~/GLSL Studies Showcase with a copy of <see cref="Folder"/>, .meta files included, so the
        /// scenes keep their references to the Tier C materials beside them. Returns the number of files copied, or -1
        /// when the package cannot be written (installed rather than embedded).
        /// </summary>
        public static int MirrorToSamples()
        {
            string dest = SampleFolder;
            if (dest == null)
                return -1;
            AssetDatabase.SaveAssets();
            string src = Path.GetFullPath(Folder);
            if (!Directory.Exists(src))
                throw new DirectoryNotFoundException($"no showcase at {Folder}: generate it first");
            if (Directory.Exists(dest))
                Directory.Delete(dest, true);
            int count = 0;
            foreach (string file in Directory.GetFiles(src, "*", SearchOption.AllDirectories))
            {
                string target = Path.Combine(dest, file.Substring(src.Length + 1));
                Directory.CreateDirectory(Path.GetDirectoryName(target));
                File.Copy(file, target);
                count++;
            }
            return count;
        }

        /// <summary>Batch entry: -executeMethod ConfusedGameDev.GlslStudies.Editor.GlslStudiesShowcase.GenerateBatch</summary>
        public static void GenerateBatch()
        {
            int code = 0;
            try
            {
                var written = Generate();
                Debug.Log($"[GLSL Studies] {written.Count} showcase scenes written to {Folder}");
                LogMirror(MirrorToSamples());
            }
            catch (System.Exception e)
            {
                Debug.LogException(e);
                code = 1;
            }
            if (Application.isBatchMode)
                EditorApplication.Exit(code);
        }

        public static List<string> Generate()
        {
            string folder = Folder;
            EnsureFolder(folder);
            EnsureFolder(folder + "/Materials");
            if (GlslStudiesPreviewMeshes.Load("object") == null)
                GlslStudiesPreviewMeshes.Generate();

            var shared = new SharedMaterials(folder + "/Materials");
            var entries = CollectSamples().Concat(CollectScenes(folder + "/Materials")).ToList();
            var written = new List<string>();
            foreach (var group in entries.GroupBy(e => e.collection).OrderBy(g => g.Key))
            {
                string path = $"{folder}/{Title(group.Key)}.unity";
                BuildScene(group.Key, group.OrderBy(e => e.study).ToList(), shared, path);
                written.Add(path);
            }
            AssetDatabase.SaveAssets();
            return written;
        }

        // ------------------------------------------------------------------ study lists

        static IEnumerable<Entry> CollectSamples()
        {
            var costs = new Dictionary<string, CostRow>();
            string costPath = Path.Combine(GlslStudiesPaths.graphicsRoot, "GlslStudiesCosts.json");
            if (File.Exists(costPath))
                foreach (var row in JsonUtility.FromJson<CostFile>(File.ReadAllText(costPath)).studies ?? new CostRow[0])
                    costs[row.graph] = row;

            string specs = Path.Combine(GlslStudiesPaths.toolsDir, "graphs", "samples");
            foreach (string file in Directory.GetFiles(specs, "*.json", SearchOption.AllDirectories).OrderBy(f => f))
            {
                string text = File.ReadAllText(file);
                string graph = Field(text, "graph");
                if (graph == null)
                    continue;
                string coll = Path.GetFileName(Path.GetDirectoryName(file));
                var mat = AssetDatabase.LoadAssetAtPath<Material>(
                    GlslStudiesPaths.ToAssetPath(Path.Combine(GlslStudiesPaths.graphsRoot, graph + ".mat")));
                if (mat == null)
                {
                    Debug.LogWarning($"[GLSL Studies] showcase: no sample material for {graph}");
                    continue;
                }
                costs.TryGetValue(graph + ".mat", out var cost);
                string rating = cost?.rating;
                yield return new Entry
                {
                    collection = coll,
                    study = coll + "/" + Path.GetFileNameWithoutExtension(file),
                    name = Path.GetFileName(graph).Replace(" Sample", ""),
                    tier = coll == "sculpt" || coll == "materials" ? "A" : "B",
                    display = Field(text, "display") ?? "object",
                    rating = rating,
                    ms = cost?.ms ?? 0f,
                    material = mat,
                    gate = rating == "Heavy" ? GlslStudiesShowcasePlinth.Gate.Heavy : GlslStudiesShowcasePlinth.Gate.None,
                };
            }
        }

        static IEnumerable<Entry> CollectScenes(string materialFolder)
        {
            string root = Path.Combine(GlslStudiesPaths.graphicsRoot, "Shaders", "Scenes");
            if (!Directory.Exists(root))
                yield break;
            foreach (string file in Directory.GetFiles(root, "*.shader", SearchOption.AllDirectories).OrderBy(f => f))
            {
                var shader = AssetDatabase.LoadAssetAtPath<Shader>(GlslStudiesPaths.ToAssetPath(file));
                if (shader == null)
                    continue;
                string coll = Path.GetFileName(Path.GetDirectoryName(file));
                string stem = Path.GetFileNameWithoutExtension(file);
                string study = coll + "/" + stem;
                yield return new Entry
                {
                    collection = coll,
                    study = study,
                    name = shader.name.Substring(shader.name.LastIndexOf('/') + 1),
                    tier = "C",
                    display = "cube",
                    material = SceneMaterial(shader, $"{materialFolder}/{coll}/{stem}.mat"),
                    gate = s_Manual.Contains(study) ? GlslStudiesShowcasePlinth.Gate.Manual : GlslStudiesShowcasePlinth.Gate.Scene,
                };
            }
        }

        /// <summary>A Tier C material at Low quality without the study backdrop, created once and then kept (edits survive).</summary>
        static Material SceneMaterial(Shader shader, string path)
        {
            var mat = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (mat != null)
            {
                if (mat.shader != shader)
                    mat.shader = shader;
                return mat;
            }
            EnsureFolder(Path.GetDirectoryName(path).Replace('\\', '/'));
            mat = new Material(shader) { enableInstancing = true };
            if (mat.HasProperty("_GsQuality"))
            {
                mat.SetFloat("_GsQuality", 0f);
                mat.DisableKeyword("_GSQUALITY_MEDIUM");
                mat.DisableKeyword("_GSQUALITY_HIGH");
                mat.EnableKeyword("_GSQUALITY_LOW");
            }
            if (mat.HasProperty("_Backdrop"))
                mat.SetFloat("_Backdrop", 0f);
            AssetDatabase.CreateAsset(mat, path);
            return mat;
        }

        // ------------------------------------------------------------------ scene

        class SharedMaterials
        {
            public readonly Material neutral, stand, dormant, ground;

            public SharedMaterials(string folder)
            {
                neutral = Lit($"{folder}/GS Showcase Base.mat", new Color(0.32f, 0.32f, 0.34f), 0.35f);
                stand = Lit($"{folder}/GS Showcase Stand.mat", new Color(0.16f, 0.16f, 0.17f), 0.2f);
                dormant = Lit($"{folder}/GS Showcase Dormant.mat", new Color(0.45f, 0.45f, 0.47f), 0.1f);
                ground = Lit($"{folder}/GS Showcase Ground.mat", new Color(0.09f, 0.09f, 0.1f), 0.05f);
            }

            static Material Lit(string path, Color color, float smoothness)
            {
                var mat = AssetDatabase.LoadAssetAtPath<Material>(path);
                if (mat != null)
                    return mat;
                mat = new Material(Shader.Find("Universal Render Pipeline/Lit"));
                mat.SetColor("_BaseColor", color);
                mat.SetFloat("_Smoothness", smoothness);
                AssetDatabase.CreateAsset(mat, path);
                return mat;
            }
        }

        static void BuildScene(string collection, List<Entry> entries, SharedMaterials shared, string path)
        {
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            int rows = (entries.Count + k_Columns - 1) / k_Columns;
            float width = (k_Columns - 1) * k_SpacingX, depth = (rows - 1) * k_SpacingZ;

            var sun = new GameObject("Key Light").AddComponent<Light>();
            sun.type = LightType.Directional;
            sun.intensity = 1.3f;
            sun.shadows = LightShadows.Soft;
            sun.transform.rotation = Quaternion.Euler(45f, -35f, 0f);
            var fill = new GameObject("Fill Light").AddComponent<Light>();
            fill.type = LightType.Directional;
            fill.intensity = 0.35f;
            fill.transform.rotation = Quaternion.Euler(20f, 150f, 0f);
            RenderSettings.ambientMode = AmbientMode.Trilight;
            RenderSettings.ambientSkyColor = new Color(0.36f, 0.38f, 0.42f);
            RenderSettings.ambientEquatorColor = new Color(0.2f, 0.2f, 0.22f);
            RenderSettings.ambientGroundColor = new Color(0.08f, 0.08f, 0.09f);

            var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Ground";
            ground.transform.position = new Vector3(width * 0.5f, 0f, depth * 0.5f);
            ground.transform.localScale = new Vector3(width / 10f + 1f, 1f, depth / 10f + 1f);
            ground.GetComponent<MeshRenderer>().sharedMaterial = shared.ground;

            var cam = new GameObject("Showcase Camera", typeof(Camera), typeof(AudioListener)).GetComponent<Camera>();
            cam.tag = "MainCamera";
            cam.fieldOfView = 50f;
            cam.nearClipPlane = 0.05f;
            cam.clearFlags = CameraClearFlags.SolidColor;
            cam.backgroundColor = new Color(0.1f, 0.11f, 0.13f);
            cam.transform.position = new Vector3(1.5f * k_SpacingX * 0.5f, 1.7f, -2.6f);
            cam.transform.rotation = Quaternion.Euler(22f, 0f, 0f);
            cam.gameObject.AddComponent<GlslStudiesShowcaseFlyCamera>();

            var root = new GameObject($"{Title(collection)} Studies");
            root.AddComponent<GlslStudiesShowcaseFocus>();

            var font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            for (int i = 0; i < entries.Count; i++)
            {
                var e = entries[i];
                var pos = new Vector3(i % k_Columns * k_SpacingX, 0f, i / k_Columns * k_SpacingZ);
                Plinth(e, pos, root.transform, shared, font);
            }

            EditorSceneManager.SaveScene(scene, path);
        }

        static void Plinth(Entry e, Vector3 pos, Transform parent, SharedMaterials shared, Font font)
        {
            var go = new GameObject(e.name);
            go.transform.SetParent(parent, false);
            go.transform.localPosition = pos;

            var stand = GameObject.CreatePrimitive(PrimitiveType.Cube);
            stand.name = "Stand";
            Object.DestroyImmediate(stand.GetComponent<Collider>());
            stand.transform.SetParent(go.transform, false);
            stand.transform.localPosition = new Vector3(0f, k_StandHeight * 0.5f, 0f);
            stand.transform.localScale = new Vector3(k_StandSize, k_StandHeight, k_StandSize);
            stand.GetComponent<MeshRenderer>().sharedMaterial = shared.stand;

            var mesh = GlslStudiesPreviewMeshes.Load(e.display) ?? GlslStudiesPreviewMeshes.Load("object");
            var study = new GameObject("Study", typeof(MeshFilter), typeof(MeshRenderer));
            study.transform.SetParent(go.transform, false);
            // The built-in cube is centred on its origin; the generated meshes stand on theirs.
            study.transform.localPosition = new Vector3(0f, k_StandHeight + (e.display == "cube" ? 0.5f : 0f), 0f);
            study.GetComponent<MeshFilter>().sharedMesh = mesh;
            var renderer = study.GetComponent<MeshRenderer>();
            bool gated = e.gate != GlslStudiesShowcasePlinth.Gate.None;
            var first = gated ? shared.dormant : e.material;
            renderer.sharedMaterials = mesh.subMeshCount > 1 ? new[] { first, shared.neutral } : new[] { first };
            if (e.tier == "C")
                renderer.shadowCastingMode = ShadowCastingMode.Off;   // the scene shaders have no shadow-caster pass

            var plinth = go.AddComponent<GlslStudiesShowcasePlinth>();
            plinth.study = e.study;
            plinth.summary = Summary(e);
            plinth.gate = e.gate;
            plinth.studyRenderer = renderer;
            plinth.liveMaterial = e.material;

            Label(go.transform, e.name, new Vector3(0f, k_StandHeight * 0.62f, -k_StandSize * 0.5f - 0.005f), 0.008f, Color.white, font);
            Label(go.transform, plinth.summary, new Vector3(0f, k_StandHeight * 0.36f, -k_StandSize * 0.5f - 0.005f), 0.0055f,
                  new Color(0.7f, 0.72f, 0.76f), font);
        }

        static string Summary(Entry e)
        {
            string s = $"Tier {e.tier}";
            if (e.tier == "C")
                s += e.gate == GlslStudiesShowcasePlinth.Gate.Manual ? " · manual (GPU stall risk)" : " · live when nearest";
            else if (!string.IsNullOrEmpty(e.rating))
                s += $" · {e.rating} {e.ms.ToString("0.#", CultureInfo.InvariantCulture)} ms";
            return s;
        }

        /// <summary>A TextMesh on the stand front. A line is about characterSize * fontSize / 10 units tall.</summary>
        static void Label(Transform parent, string text, Vector3 pos, float characterSize, Color color, Font font)
        {
            var go = new GameObject("Label", typeof(MeshRenderer));
            go.transform.SetParent(parent, false);
            go.transform.localPosition = pos;
            var tm = go.AddComponent<TextMesh>();
            tm.text = Wrap(text, 30);
            tm.font = font;
            tm.fontSize = 64;
            tm.characterSize = characterSize;
            tm.anchor = TextAnchor.MiddleCenter;
            tm.alignment = TextAlignment.Center;
            tm.color = color;
            go.GetComponent<MeshRenderer>().sharedMaterial = font.material;
        }

        static string Wrap(string text, int width)
        {
            var lines = new List<string>();
            string line = "";
            foreach (string word in text.Split(' '))
            {
                if (line.Length > 0 && line.Length + 1 + word.Length > width)
                {
                    lines.Add(line);
                    line = word;
                }
                else
                    line = line.Length == 0 ? word : line + " " + word;
            }
            lines.Add(line);
            return string.Join("\n", lines);
        }

        // ------------------------------------------------------------------ helpers

        static string Field(string json, string key)
        {
            var m = Regex.Match(json, "\"" + key + "\"\\s*:\\s*\"([^\"]+)\"");
            return m.Success ? m.Groups[1].Value : null;
        }

        static string Title(string collection)
            => string.Join(" ", collection.Split('_').Select(w => w.Length == 0 ? w : char.ToUpperInvariant(w[0]) + w.Substring(1)));

        static void EnsureFolder(string assetPath)
        {
            if (AssetDatabase.IsValidFolder(assetPath))
                return;
            string parent = Path.GetDirectoryName(assetPath).Replace('\\', '/');
            EnsureFolder(parent);
            AssetDatabase.CreateFolder(parent, Path.GetFileName(assetPath));
        }
    }
}
