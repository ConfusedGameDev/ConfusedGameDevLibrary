using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEngine;

namespace ConfusedGameDev.GlslStudies.Editor
{
    /// <summary>
    /// Bake (FR-23, FR-24): renders a Tier A or B study node to albedo, normal, height and packed mask textures
    /// and creates a stock URP Lit material wired to them.
    ///
    /// The bake evaluates the node's exported function over UV 0..1 with the node's default inputs, then the
    /// sample graph's input values (Tools~/graphs/samples), then the caller's overrides. Outputs follow the
    /// sample graph's wiring, so the baked material is the textured twin of the sample material.
    ///
    /// Batch: -executeMethod ConfusedGameDev.GlslStudies.Editor.GlslStudiesBake.BakeBatch
    ///        -gsStudies sculpt/05_hammered,materials/15_leather   (or: all)
    ///        [-gsSize 2048] [-gsOut Assets/GlslStudiesBaked] [-gsSet scale=2,seed=3]
    /// </summary>
    public static class GlslStudiesBake
    {
        const string k_Menu = "Tools/ConfusedGameDev/GLSL Studies/";
        public const string defaultOutput = "Assets/GlslStudiesBaked";
        public const int maxSize = 4096;
        const int k_Tile = 256;   // each draw covers one tile, so no single draw runs long on a heavy study

        class Param
        {
            public bool isOut;
            public string type, name, hints;
            public bool isUV => hints.Contains("<UV/>");
        }

        class Node
        {
            public string study, file, function, displayName, key;
            public List<Param> parameters = new List<Param>();
            public Param Out(string name) => parameters.FirstOrDefault(p => p.isOut && p.name == name);
        }

        /// <summary>What a bake produced. Paths are asset paths; a map that the study has no source for is null.</summary>
        public class Result
        {
            public string study, material, albedo, normal, height, mask;
            public float heightMin, heightMax;
            public double seconds;

            public override string ToString() =>
                $"{study}: {material} (height range {heightMin:G4} .. {heightMax:G4}, {seconds:F1} s)";
        }

        // ------------------------------------------------------------------ study lookup

        static string nodesRoot => Path.Combine(GlslStudiesPaths.graphicsRoot, "Shaders", "Nodes");

        /// <summary>All studies that have a node wrapper, as "collection/stem".</summary>
        public static List<string> AllStudies()
        {
            var list = new List<string>();
            if (!Directory.Exists(nodesRoot))
                return list;
            foreach (string dir in Directory.GetDirectories(nodesRoot).OrderBy(d => d, StringComparer.Ordinal))
            {
                foreach (string f in Directory.GetFiles(dir, "*.Node.hlsl").OrderBy(f => f, StringComparer.Ordinal))
                    list.Add(Path.GetFileName(dir) + "/" + Path.GetFileName(f).Replace(".Node.hlsl", ""));
            }
            return list;
        }

        /// <summary>Resolves "collection/stem", or any unique part of it such as "hammered".</summary>
        public static string ResolveStudy(string text)
        {
            var all = AllStudies();
            if (all.Contains(text))
                return text;
            var hits = all.Where(s => s.IndexOf(text, StringComparison.OrdinalIgnoreCase) >= 0).ToList();
            if (hits.Count == 1)
                return hits[0];
            throw new ArgumentException(hits.Count == 0
                ? $"no study matches '{text}'"
                : $"'{text}' matches several studies: {string.Join(", ", hits.Take(8))}");
        }

        static Node ParseNode(string study)
        {
            string file = Path.Combine(nodesRoot, study.Replace('/', Path.DirectorySeparatorChar) + ".Node.hlsl");
            string src = File.ReadAllText(file);
            var m = Regex.Match(src, @"((?:^[ \t]*///.*\r?\n)+)\s*UNITY_EXPORT_REFLECTION\s+void\s+(\w+)\s*\(([^)]*)\)", RegexOptions.Multiline);
            if (!m.Success)
                throw new Exception("no exported function in " + file);
            string doc = m.Groups[1].Value;
            var node = new Node
            {
                study = study, file = file, function = m.Groups[2].Value,
                key = Regex.Match(doc, @"<sg:ProviderKey>(.*?)</sg:ProviderKey>").Groups[1].Value.Trim(),
                displayName = Regex.Match(doc, @"<sg:DisplayName>(.*?)</sg:DisplayName>").Groups[1].Value.Trim()
            };
            foreach (string raw in m.Groups[3].Value.Split(','))
            {
                var t = raw.Trim().Split((char[])null, StringSplitOptions.RemoveEmptyEntries);
                if (t.Length < 2)
                    continue;
                bool isOut = t[0] == "out";
                var p = new Param { isOut = isOut, type = t[isOut ? 1 : 0], name = t[isOut ? 2 : 1] };
                var h = Regex.Match(doc, "<paramhints name = \"" + p.name + "\">(.*?)</paramhints>", RegexOptions.Singleline);
                p.hints = h.Success ? h.Groups[1].Value : "";
                node.parameters.Add(p);
            }
            return node;
        }

        // ------------------------------------------------------------------ sample spec (mirrors make_sample_graphs.py)

        class Spec
        {
            public Dictionary<string, string> wires = new Dictionary<string, string>();     // output -> block
            public Dictionary<string, float[]> blocks = new Dictionary<string, float[]>();  // block -> constant
            public Dictionary<string, float[]> values = new Dictionary<string, float[]>();  // input -> value
        }

        static Spec LoadSpec(Node node)
        {
            var spec = new Spec();
            string path = Path.Combine(GlslStudiesPaths.toolsDir, "graphs", "samples", node.study.Replace('/', Path.DirectorySeparatorChar) + ".json");
            if (File.Exists(path))
            {
                string json = File.ReadAllText(path);
                foreach (Match m in Regex.Matches(Section(json, "wires"), "\"(\\w+)\"\\s*:\\s*\"(\\w+)\""))
                    spec.wires[m.Groups[1].Value] = m.Groups[2].Value;
                ReadNumbers(Section(json, "blocks"), spec.blocks);
                ReadNumbers(Section(json, "values"), spec.values);
            }
            else
            {
                // Hand-built samples (the pilots) have no spec file: wire by the usual output names.
                if (node.Out("albedo") != null)
                    spec.wires["albedo"] = "BaseColor";
                if (node.Out("smoothness") != null)
                    spec.wires["smoothness"] = "Smoothness";
            }
            if (node.Out("normalTS") != null)
                spec.wires["normalTS"] = "NormalTS";
            return spec;
        }

        static string Section(string json, string name)
        {
            var m = Regex.Match(json, "\"" + name + "\"\\s*:\\s*\\{([^{}]*)\\}");
            return m.Success ? m.Groups[1].Value : "";
        }

        static void ReadNumbers(string body, Dictionary<string, float[]> into)
        {
            foreach (Match m in Regex.Matches(body, "\"(\\w+)\"\\s*:\\s*(\\[[^\\]]*\\]|true|false|[-+0-9.eE]+)"))
            {
                string v = m.Groups[2].Value.Trim('[', ']');
                into[m.Groups[1].Value] = v == "true" ? new[] { 1f } : v == "false" ? new[] { 0f }
                    : v.Split(',').Select(x => float.Parse(x.Trim(), CultureInfo.InvariantCulture)).ToArray();
            }
        }

        // ------------------------------------------------------------------ shader generation

        static string F(float v) => v.ToString("R", CultureInfo.InvariantCulture);

        static string Literal(string type, float[] v)
        {
            int n = type == "float2" ? 2 : type == "float3" ? 3 : type == "float4" ? 4 : 1;
            if (type == "bool")
                return v[0] != 0f ? "true" : "false";
            if (type == "int")
                return ((int)v[0]).ToString(CultureInfo.InvariantCulture);
            if (n == 1)
                return F(v[0]);
            return type + "(" + string.Join(", ", Enumerable.Range(0, n).Select(i => F(v[Math.Min(i, v.Length - 1)]))) + ")";
        }

        static float[] DefaultOf(Param p)
        {
            var d = Regex.Match(p.hints, @"<sg:Default>(.*?)</sg:Default>");
            if (!d.Success)
                return new[] { 0f };
            return d.Groups[1].Value.Split(',').Select(x => float.Parse(x.Trim(), CultureInfo.InvariantCulture)).ToArray();
        }

        /// <summary>HLSL expression for a fragment block: the wired output, else the sample's constant, else a default.</summary>
        static string Source(Node node, Spec spec, string block, int width, float[] fallback, out bool fromStudy)
        {
            string wired = spec.wires.FirstOrDefault(w => w.Value == block).Key;
            var p = wired != null ? node.Out(wired) : null;
            fromStudy = p != null;
            string vec = width == 3 ? "float3" : "float";
            if (p != null)
            {
                if (width == 1)
                    return p.type == "float" ? p.name : p.name + ".x";
                return p.type == "float3" ? p.name : p.type == "float" ? $"float3({p.name}, {p.name}, {p.name})" : $"float3({p.name}.xy, 0.0)";
            }
            float[] c = spec.blocks.TryGetValue(block, out var b) ? b : fallback;
            return Literal(vec, c);
        }

        class Plan
        {
            public string shader;
            public bool albedo, normal, height, mask, maskDrivesSurface;
            public float[] baseColor = { 0.5f, 0.5f, 0.5f };
            public float smoothness = 0.5f, metallic;
            public string extraMask;
            public bool normalFromHeight;
            public float normalStrength = 0.01f;
        }

        static Plan BuildShader(Node node, Spec spec, IDictionary<string, float[]> overrides)
        {
            var plan = new Plan();
            var sb = new StringBuilder();
            var args = new List<string>();
            foreach (var p in node.parameters)
            {
                args.Add(p.name);
                if (p.isOut)
                {
                    sb.AppendLine($"                {p.type} {p.name};");
                    continue;
                }
                if (p.isUV)
                {
                    sb.AppendLine($"                {p.type} {p.name} = i.uv;");
                    continue;
                }
                float[] v = DefaultOf(p);
                if (spec.values.TryGetValue(p.name, out var sv))
                    v = sv;
                if (overrides != null && overrides.TryGetValue(p.name, out var ov))
                    v = ov;
                sb.AppendLine($"                {p.type} {p.name} = {Literal(p.type, v)};");
            }
            sb.AppendLine($"                {node.function}({string.Join(", ", args)});");

            string baseColor = Source(node, spec, "BaseColor", 3, plan.baseColor, out plan.albedo);
            string smooth = Source(node, spec, "Smoothness", 1, new[] { plan.smoothness }, out bool sSmooth);
            string metal = Source(node, spec, "Metallic", 1, new[] { 0f }, out bool sMetal);
            string occ = Source(node, spec, "Occlusion", 1, new[] { 1f }, out bool sOcc);
            if (spec.blocks.TryGetValue("BaseColor", out var bc) && bc.Length >= 3)
                plan.baseColor = bc;
            if (spec.blocks.TryGetValue("Smoothness", out var bs))
                plan.smoothness = bs[0];
            if (spec.blocks.TryGetValue("Metallic", out var bm))
                plan.metallic = bm[0];
            plan.normal = node.Out("normalTS") != null;
            var strength = node.parameters.FirstOrDefault(p => !p.isOut && p.name == "normalStrength");
            plan.normalFromHeight = strength != null && File.ReadAllText(node.file).Contains("GlslStudies_NormalFromScreenHeight");
            if (strength != null)
            {
                plan.normalStrength = DefaultOf(strength)[0];
                if (spec.values.TryGetValue("normalStrength", out var ns))
                    plan.normalStrength = ns[0];
                if (overrides != null && overrides.TryGetValue("normalStrength", out var no))
                    plan.normalStrength = no[0];
            }
            plan.height = node.Out("height") != null;
            plan.maskDrivesSurface = sSmooth || sMetal || sOcc;

            // Blue carries the first study mask that is not already in use (a scalar output other than height).
            var used = new HashSet<string>(spec.wires.Keys) { "height" };
            var extra = node.parameters.FirstOrDefault(p => p.isOut && p.type == "float" && !used.Contains(p.name));
            plan.extraMask = extra?.name;
            plan.mask = plan.maskDrivesSurface || extra != null;

            string normal = plan.normal ? "normalize(normalTS) * 0.5 + 0.5" : "float3(0.5, 0.5, 1.0)";
            string height = plan.height ? "height" : "0.0";
            string include = GlslStudiesPaths.ToAssetPath(node.file);
            plan.shader = $@"// GLSL Studies bake shader for {node.study} (generated in memory, never saved).
Shader ""Hidden/GlslStudies/Bake/{node.key}""
{{
    SubShader
    {{
        Cull Off ZWrite Off ZTest Always
        Pass
        {{
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 4.5
            #include ""{include}""

            float4 _GsTile;   // xy = uv scale, zw = uv offset of the tile being drawn
            float _GsMap;     // 0 albedo, 1 normal, 2 height, 3 mask
            float4x4 unity_ObjectToWorld;
            float4x4 unity_MatrixVP;

            struct appdata {{ float4 vertex : POSITION; float2 uv : TEXCOORD0; }};
            struct v2f {{ float4 pos : SV_POSITION; float2 uv : TEXCOORD0; }};

            v2f vert(appdata v)
            {{
                v2f o;
                o.pos = mul(unity_MatrixVP, mul(unity_ObjectToWorld, float4(v.vertex.xyz, 1.0)));
                o.uv = v.uv * _GsTile.xy + _GsTile.zw;
                return o;
            }}

            float4 frag(v2f i) : SV_Target
            {{
{sb}
                if (_GsMap < 0.5)
                    return float4({baseColor}, 1.0);
                if (_GsMap < 1.5)
                    return float4({normal}, 1.0);
                if (_GsMap < 2.5)
                    return float4({height}, 0.0, 0.0, 1.0);
                return float4({metal}, {occ}, {(extra != null ? extra.name : "0.0")}, {smooth});
            }}
            ENDHLSL
        }}
    }}
}}
";
            return plan;
        }

        // ------------------------------------------------------------------ bake

        /// <summary>Bakes one study. <paramref name="study"/> is "collection/stem" or any unique part of it.</summary>
        public static Result Bake(string study, int size = 2048, string outputFolder = null, IDictionary<string, float[]> overrides = null)
        {
            var watch = System.Diagnostics.Stopwatch.StartNew();
            study = ResolveStudy(study);
            size = Mathf.Clamp(Mathf.ClosestPowerOfTwo(size), 64, maxSize);
            var node = ParseNode(study);
            var spec = LoadSpec(node);
            var plan = BuildShader(node, spec, overrides);

            bool wasAsync = ShaderUtil.allowAsyncCompilation;
            ShaderUtil.allowAsyncCompilation = false;
            Shader shader = null;
            Material mat = null;
            var result = new Result { study = study };
            try
            {
                shader = ShaderUtil.CreateShaderAsset(plan.shader, false);
                mat = new Material(shader) { hideFlags = HideFlags.HideAndDontSave };
                string folder = (outputFolder ?? defaultOutput).TrimEnd('/') + "/" + study.Split('/')[0] + "/" + node.displayName;
                Directory.CreateDirectory(folder);
                string stem = folder + "/" + node.displayName;

                if (plan.albedo)
                    result.albedo = WriteColor(Render(mat, 0, size, shader), size, stem + "_Albedo.png", toSRGB: true, alpha: false);
                Color[] heights = plan.height ? Render(mat, 2, size, shader) : null;
                if (plan.height)
                    result.height = WriteHeight(heights, size, stem + "_Height.png", out result.heightMin, out result.heightMax);
                if (plan.normal)
                {
                    // An image-form node derives its normal from 2 x 2 pixel-quad derivatives, which bake blocky.
                    // The baked height gives a cleaner one.
                    var normals = plan.normalFromHeight && heights != null
                        ? NormalsFromHeight(heights, size, plan.normalStrength)
                        : Render(mat, 1, size, shader);
                    result.normal = WriteColor(normals, size, stem + "_Normal.png", toSRGB: false, alpha: false);
                }
                if (plan.mask)
                    result.mask = WriteColor(Render(mat, 3, size, shader), size, stem + "_Mask.png", toSRGB: false, alpha: true);

                AssetDatabase.Refresh();
                Configure(result.albedo, TextureImporterType.Default, sRGB: true);
                Configure(result.normal, TextureImporterType.NormalMap, sRGB: false);
                Configure(result.height, TextureImporterType.Default, sRGB: false);
                Configure(result.mask, TextureImporterType.Default, sRGB: false);
                result.material = CreateMaterial(stem + " Baked.mat", plan, result);
                File.WriteAllText(stem + " Bake.json", BakeNote(node, plan, result, size) + "\n");
                AssetDatabase.Refresh();
            }
            finally
            {
                ShaderUtil.allowAsyncCompilation = wasAsync;
                if (mat != null)
                    UnityEngine.Object.DestroyImmediate(mat);
                if (shader != null)
                    UnityEngine.Object.DestroyImmediate(shader);
            }
            result.seconds = watch.Elapsed.TotalSeconds;
            return result;
        }

        /// <summary>Renders one map tile by tile and returns its pixels (row 0 = v 0).</summary>
        static Color[] Render(Material mat, int map, int size, Shader shader)
        {
            int tile = Mathf.Min(k_Tile, size), count = size / tile;
            var rt = RenderTexture.GetTemporary(tile, tile, 0, RenderTextureFormat.ARGBFloat, RenderTextureReadWrite.Linear);
            var tex = new Texture2D(size, size, TextureFormat.RGBAFloat, false, true);
            var prev = RenderTexture.active;
            try
            {
                mat.SetFloat("_GsMap", map);
                for (int ty = 0; ty < count; ty++)
                {
                    for (int tx = 0; tx < count; tx++)
                    {
                        mat.SetVector("_GsTile", new Vector4(1f / count, 1f / count, tx / (float)count, ty / (float)count));
                        Graphics.Blit(null, rt, mat, 0);
                        if (tx == 0 && ty == 0)
                        {
                            var errs = ShaderUtil.GetShaderMessages(shader)
                                .Where(m => m.severity == UnityEditor.Rendering.ShaderCompilerMessageSeverity.Error)
                                .Select(m => $"{m.message} ({m.file}:{m.line})").Distinct().ToList();
                            if (errs.Count > 0)
                                throw new Exception("bake shader failed to compile:\n" + string.Join("\n", errs.Take(5)));
                        }
                        RenderTexture.active = rt;
                        tex.ReadPixels(new Rect(0, 0, tile, tile), tx * tile, ty * tile, false);   // also waits for the GPU
                    }
                }
                return tex.GetPixels();
            }
            finally
            {
                RenderTexture.active = prev;
                RenderTexture.ReleaseTemporary(rt);
                UnityEngine.Object.DestroyImmediate(tex);
            }
        }

        /// <summary>
        /// Sobel normal of a baked height. The slope is taken per pixel of a 1024-pixel frame, so the result
        /// does not get steeper with the bake size, and scaled by the node's Normal Strength.
        /// </summary>
        static Color[] NormalsFromHeight(Color[] h, int size, float strength)
        {
            var n = new Color[h.Length];
            int r = Mathf.Max(1, size / 1024);   // sample spacing grows with the bake size
            float k = strength * size / (8f * r);   // Sobel sum -> height per UV unit, times strength
            float At(int x, int y) => h[Mathf.Clamp(y, 0, size - 1) * size + Mathf.Clamp(x, 0, size - 1)].r;
            for (int y = 0; y < size; y++)
            {
                for (int x = 0; x < size; x++)
                {
                    float gx = At(x + r, y - r) + 2f * At(x + r, y) + At(x + r, y + r) - At(x - r, y - r) - 2f * At(x - r, y) - At(x - r, y + r);
                    float gy = At(x - r, y + r) + 2f * At(x, y + r) + At(x + r, y + r) - At(x - r, y - r) - 2f * At(x, y - r) - At(x + r, y - r);
                    var v = new Vector3(-gx * k, -gy * k, 1f).normalized;
                    n[y * size + x] = new Color(v.x * 0.5f + 0.5f, v.y * 0.5f + 0.5f, v.z * 0.5f + 0.5f, 1f);
                }
            }
            return n;
        }

        static string WriteColor(Color[] px, int size, string path, bool toSRGB, bool alpha)
        {
            var bytes = new Color32[px.Length];
            for (int i = 0; i < px.Length; i++)
            {
                Color c = px[i];
                if (toSRGB)
                    c = new Color(Mathf.LinearToGammaSpace(Mathf.Clamp01(c.r)), Mathf.LinearToGammaSpace(Mathf.Clamp01(c.g)),
                                  Mathf.LinearToGammaSpace(Mathf.Clamp01(c.b)), 1f);
                bytes[i] = new Color32(To8(c.r), To8(c.g), To8(c.b), alpha ? To8(c.a) : (byte)255);
            }
            var tex = new Texture2D(size, size, alpha ? TextureFormat.RGBA32 : TextureFormat.RGB24, false, !toSRGB);
            tex.SetPixels32(bytes);
            File.WriteAllBytes(path, tex.EncodeToPNG());
            UnityEngine.Object.DestroyImmediate(tex);
            return path;
        }

        static byte To8(float v) => (byte)Mathf.Clamp(Mathf.RoundToInt((float.IsNaN(v) ? 0f : v) * 255f), 0, 255);

        /// <summary>Height is stored 16-bit, normalised to the range found; the range goes into the bake note.</summary>
        static string WriteHeight(Color[] px, int size, string path, out float min, out float max)
        {
            min = float.MaxValue;
            max = float.MinValue;
            foreach (var c in px)
            {
                if (float.IsNaN(c.r) || float.IsInfinity(c.r))
                    continue;
                min = Mathf.Min(min, c.r);
                max = Mathf.Max(max, c.r);
            }
            if (min > max)
                min = max = 0f;
            float range = Mathf.Max(max - min, 1e-12f);
            var data = new ushort[px.Length];
            for (int i = 0; i < px.Length; i++)
            {
                float h = float.IsNaN(px[i].r) ? min : px[i].r;
                data[i] = (ushort)Mathf.Clamp(Mathf.RoundToInt((h - min) / range * 65535f), 0, 65535);
            }
            var tex = new Texture2D(size, size, TextureFormat.R16, false, true);
            tex.SetPixelData(data, 0);
            File.WriteAllBytes(path, tex.EncodeToPNG());
            UnityEngine.Object.DestroyImmediate(tex);
            return path;
        }

        static void Configure(string path, TextureImporterType type, bool sRGB)
        {
            if (path == null || !(AssetImporter.GetAtPath(path) is TextureImporter imp))
                return;
            imp.textureType = type;
            imp.sRGBTexture = sRGB;
            imp.maxTextureSize = maxSize;
            imp.mipmapEnabled = true;
            imp.SaveAndReimport();
        }

        /// <summary>A stock URP Lit material: at most albedo, normal, metallic-smoothness and occlusion samples.</summary>
        static string CreateMaterial(string path, Plan plan, Result r)
        {
            var lit = Shader.Find("Universal Render Pipeline/Lit");
            if (lit == null)
                throw new Exception("URP Lit shader not found: the bake needs the Universal Render Pipeline package");
            var m = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (m == null)
            {
                m = new Material(lit);
                AssetDatabase.CreateAsset(m, path);
            }
            m.shader = lit;
            Texture2D Tex(string p) => p == null ? null : AssetDatabase.LoadAssetAtPath<Texture2D>(p);

            m.SetTexture("_BaseMap", Tex(r.albedo));
            m.SetColor("_BaseColor", r.albedo != null ? Color.white : new Color(plan.baseColor[0], plan.baseColor[1], plan.baseColor[2], 1f));
            m.SetTexture("_BumpMap", Tex(r.normal));
            SetKeyword(m, "_NORMALMAP", r.normal != null);
            // The mask map is packed the way URP Lit reads it: R metallic, G occlusion, A smoothness (B is a study mask).
            bool surface = plan.maskDrivesSurface && r.mask != null;
            m.SetTexture("_MetallicGlossMap", surface ? Tex(r.mask) : null);
            m.SetTexture("_OcclusionMap", surface ? Tex(r.mask) : null);
            SetKeyword(m, "_METALLICSPECGLOSSMAP", surface);
            SetKeyword(m, "_OCCLUSIONMAP", surface);
            m.SetFloat("_Metallic", plan.metallic);
            m.SetFloat("_Smoothness", surface ? 1f : plan.smoothness);
            m.SetFloat("_OcclusionStrength", 1f);
            EditorUtility.SetDirty(m);
            AssetDatabase.SaveAssetIfDirty(m);
            return path;
        }

        static void SetKeyword(Material m, string keyword, bool on)
        {
            if (on)
                m.EnableKeyword(keyword);
            else
                m.DisableKeyword(keyword);
        }

        static string BakeNote(Node node, Plan plan, Result r, int size)
        {
            string Q(string s) => s == null ? "null" : "\"" + s.Replace("\\", "/") + "\"";
            return "{\n" +
                   $"  \"study\": {Q(node.study)},\n  \"providerKey\": {Q(node.key)},\n  \"size\": {size},\n" +
                   $"  \"albedo\": {Q(r.albedo)},\n  \"normal\": {Q(r.normal)},\n  \"height\": {Q(r.height)},\n  \"mask\": {Q(r.mask)},\n" +
                   $"  \"heightMin\": {F(r.heightMin)},\n  \"heightMax\": {F(r.heightMax)},\n" +
                   $"  \"maskChannels\": \"R metallic, G occlusion, B {plan.extraMask ?? "unused"}, A smoothness\",\n" +
                   $"  \"maskWiredToMaterial\": {(plan.maskDrivesSurface ? "true" : "false")}\n" + "}";
        }

        // ------------------------------------------------------------------ entry points

        /// <summary>Bakes several studies and returns a summary; failures are listed, not thrown.</summary>
        public static string BakeMany(IEnumerable<string> studies, int size, string outputFolder, IDictionary<string, float[]> overrides = null)
        {
            var lines = new List<string>();
            int failed = 0;
            foreach (string s in studies)
            {
                try
                {
                    lines.Add(Bake(s, size, outputFolder, overrides).ToString());
                }
                catch (Exception e)
                {
                    failed++;
                    lines.Add($"{s}: FAILED: {e.Message}");
                }
            }
            return $"baked {lines.Count - failed} of {lines.Count}" + (failed > 0 ? " (PROBLEMS)" : "") + "\n" + string.Join("\n", lines);
        }

        /// <summary>Batch entry (FR-24). See the class summary for the arguments.</summary>
        public static void BakeBatch()
        {
            int code = 0;
            try
            {
                string list = Arg("-gsStudies") ?? throw new ArgumentException("missing -gsStudies <a,b,c | all>");
                var studies = list == "all" ? AllStudies() : list.Split(',').Select(s => s.Trim()).Where(s => s.Length > 0).ToList();
                int size = int.TryParse(Arg("-gsSize"), out int n) ? n : 2048;
                Dictionary<string, float[]> overrides = null;
                if (Arg("-gsSet") is string set)
                {
                    overrides = set.Split(',').Select(kv => kv.Split('=')).Where(kv => kv.Length == 2)
                        .ToDictionary(kv => kv[0].Trim(), kv => new[] { float.Parse(kv[1], CultureInfo.InvariantCulture) });
                }
                string summary = BakeMany(studies, size, Arg("-gsOut"), overrides);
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

        [MenuItem(k_Menu + "Bake Selected Studies (2K)", priority = 40)]
        static void BakeSelectedMenu()
        {
            var studies = SelectedStudies();
            if (studies.Count == 0)
            {
                Debug.LogWarning("[GLSL Studies] Select a node file (.Node.hlsl), a sample graph or a sample material to bake.");
                return;
            }
            Debug.Log("[GLSL Studies] " + BakeMany(studies, 2048, defaultOutput));
        }

        /// <summary>Studies behind the selected node files, sample graphs and sample materials.</summary>
        static List<string> SelectedStudies()
        {
            var keys = new Dictionary<string, string>();   // provider key -> study
            foreach (string s in AllStudies())
            {
                try
                {
                    keys[ParseNode(s).key] = s;
                }
                catch (Exception)
                {
                    // a wrapper without an exported function cannot be baked
                }
            }
            var found = new List<string>();
            foreach (var obj in Selection.objects)
            {
                string path = AssetDatabase.GetAssetPath(obj);
                if (string.IsNullOrEmpty(path))
                    continue;
                if (path.EndsWith(".mat"))
                    path = Path.ChangeExtension(path, ".shadergraph");
                string text = File.Exists(path) ? File.ReadAllText(path) : "";
                foreach (Match m in Regex.Matches(text, @"cgd\.glslstudies\.[a-z0-9_.]+"))
                {
                    if (keys.TryGetValue(m.Value, out string study) && !found.Contains(study))
                        found.Add(study);
                }
            }
            return found;
        }

        static string Arg(string name)
        {
            var args = Environment.GetCommandLineArgs();
            int i = Array.IndexOf(args, name);
            return i >= 0 && i + 1 < args.Length ? args[i + 1] : null;
        }
    }
}
