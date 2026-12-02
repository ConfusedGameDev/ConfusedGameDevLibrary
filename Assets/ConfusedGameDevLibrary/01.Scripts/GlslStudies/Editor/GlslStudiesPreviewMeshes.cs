using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace ConfusedGameDev.GlslStudies.Editor
{
    /// <summary>
    /// Generates the preview meshes the showcase scenes display studies on (PRD FR-27). Every mesh has two
    /// submeshes: 0 is the surface that carries the study material, 1 is the neutral base (pedestal, sides, caps).
    /// UVs keep an even texel density on submesh 0 and tangents are computed, so height-derived normals read.
    /// The meshes are original geometry built here; nothing is imported.
    /// </summary>
    public static class GlslStudiesPreviewMeshes
    {
        public const string ObjectName = "GS Preview Object";
        public const string SlabName = "GS Preview Slab";
        public const string CylinderName = "GS Preview Cylinder";
        public const string DiscName = "GS Preview Disc";

        public static string Folder => GlslStudiesPaths.ToAssetPath(Path.Combine(GlslStudiesPaths.graphicsRoot, "PreviewMeshes"));

        /// <summary>The preview mesh for a display type (object, slab, cylinder, disc, cube); null if unknown.</summary>
        public static Mesh Load(string display)
        {
            switch (display)
            {
                case "cube": return Resources.GetBuiltinResource<Mesh>("Cube.fbx");
                case "slab": return AssetDatabase.LoadAssetAtPath<Mesh>($"{Folder}/{SlabName}.asset");
                case "cylinder": return AssetDatabase.LoadAssetAtPath<Mesh>($"{Folder}/{CylinderName}.asset");
                case "disc": return AssetDatabase.LoadAssetAtPath<Mesh>($"{Folder}/{DiscName}.asset");
                case "object": return AssetDatabase.LoadAssetAtPath<Mesh>($"{Folder}/{ObjectName}.asset");
                default: return null;
            }
        }

        [MenuItem("Tools/ConfusedGameDev/GLSL Studies/Generate Preview Meshes", priority = 60)]
        public static void Generate()
        {
            string folder = Folder;
            if (!AssetDatabase.IsValidFolder(folder))
                AssetDatabase.CreateFolder(Path.GetDirectoryName(folder).Replace('\\', '/'), Path.GetFileName(folder));
            Save(BuildObject(), $"{folder}/{ObjectName}.asset");
            Save(BuildSlab(), $"{folder}/{SlabName}.asset");
            Save(BuildCylinder(), $"{folder}/{CylinderName}.asset");
            Save(BuildDisc(), $"{folder}/{DiscName}.asset");
            AssetDatabase.SaveAssets();
            Debug.Log($"[GLSL Studies] preview meshes written to {folder}");
        }

        static void Save(Mesh mesh, string path)
        {
            var existing = AssetDatabase.LoadAssetAtPath<Mesh>(path);
            if (existing == null)
            {
                AssetDatabase.CreateAsset(mesh, path);
                return;
            }
            // Overwrite in place so the GUID (and every scene that references the mesh) is kept.
            existing.Clear();
            EditorUtility.CopySerialized(mesh, existing);
            existing.name = Path.GetFileNameWithoutExtension(path);
            EditorUtility.SetDirty(existing);
            UnityEngine.Object.DestroyImmediate(mesh);
        }

        // ------------------------------------------------------------------ preview render

        static Material s_Neutral;

        /// <summary>A plain grey URP Lit material for submesh 1 (pedestals, sides, caps).</summary>
        public static Material Neutral()
        {
            if (s_Neutral == null)
            {
                s_Neutral = new Material(Shader.Find("Universal Render Pipeline/Lit")) { name = "GS Preview Neutral" };
                s_Neutral.SetColor("_BaseColor", new Color(0.32f, 0.32f, 0.34f));
                s_Neutral.SetFloat("_Smoothness", 0.35f);
                s_Neutral.hideFlags = HideFlags.DontSave;
            }
            return s_Neutral;
        }

        /// <summary>Camera placement that frames each display type from a three-quarter view.</summary>
        public static void Frame(string display, Transform cam, out Vector3 target)
        {
            target = display == "cylinder" ? new Vector3(0f, 0.4f, 0f) : display == "object" ? new Vector3(0f, 0.3f, 0f)
                   : display == "cube" ? Vector3.zero : new Vector3(0f, 0.05f, 0f);
            float dist = display == "cylinder" ? 2.6f : display == "cube" ? 2.6f : 2.5f;
            var dir = display == "slab" || display == "disc" ? new Vector3(0.45f, 0.75f, -1f) : new Vector3(0.6f, 0.45f, -1f);
            cam.position = target + dir.normalized * dist;
            cam.LookAt(target);
        }

        /// <summary>Renders <paramref name="mesh"/> with <paramref name="mat"/> on submesh 0 to a PNG (preview scene, the open scene is untouched).</summary>
        public static void RenderPng(Mesh mesh, string display, Material mat, string pngPath, int size = 320)
        {
            var scene = UnityEditor.SceneManagement.EditorSceneManager.NewPreviewScene();
            bool wasAsync = ShaderUtil.allowAsyncCompilation;
            ShaderUtil.allowAsyncCompilation = false;   // a first draw with an uncompiled variant renders blank
            try
            {
                GameObject Add(GameObject go) { UnityEditor.SceneManagement.EditorSceneManager.MoveGameObjectToScene(go, scene); return go; }
                var light = Add(new GameObject("Key")).AddComponent<Light>();
                light.type = LightType.Directional;
                light.intensity = 1.3f;
                light.transform.rotation = Quaternion.Euler(45f, -35f, 0f);
                var fill = Add(new GameObject("Fill")).AddComponent<Light>();
                fill.type = LightType.Directional;
                fill.intensity = 0.35f;
                fill.transform.rotation = Quaternion.Euler(20f, 150f, 0f);

                var go = Add(new GameObject("Preview"));
                go.AddComponent<MeshFilter>().sharedMesh = mesh;
                go.AddComponent<MeshRenderer>().sharedMaterials = mesh.subMeshCount > 1 ? new[] { mat, Neutral() } : new[] { mat };

                var cam = Add(new GameObject("Camera")).AddComponent<Camera>();
                cam.scene = scene;
                cam.fieldOfView = 30f;
                cam.nearClipPlane = 0.02f;
                cam.clearFlags = CameraClearFlags.SolidColor;
                cam.backgroundColor = new Color(0.10f, 0.11f, 0.13f);
                Frame(display, cam.transform, out _);

                var rt = new RenderTexture(size, size, 24, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB) { antiAliasing = 4 };
                var request = new UnityEngine.Rendering.RenderPipeline.StandardRequest { destination = rt };
                if (UnityEngine.Rendering.RenderPipeline.SupportsRenderRequest(cam, request))
                    UnityEngine.Rendering.RenderPipeline.SubmitRenderRequest(cam, request);
                else
                {
                    cam.targetTexture = rt;
                    cam.Render();
                    cam.targetTexture = null;
                }
                var tex = new Texture2D(size, size, TextureFormat.RGBA32, false);
                var prev = RenderTexture.active;
                RenderTexture.active = rt;
                tex.ReadPixels(new Rect(0, 0, size, size), 0, 0);
                RenderTexture.active = prev;
                Directory.CreateDirectory(Path.GetDirectoryName(pngPath));
                File.WriteAllBytes(pngPath, tex.EncodeToPNG());
                UnityEngine.Object.DestroyImmediate(tex);
                rt.Release();
                UnityEngine.Object.DestroyImmediate(rt);
            }
            finally
            {
                UnityEditor.SceneManagement.EditorSceneManager.ClosePreviewScene(scene);
                ShaderUtil.allowAsyncCompilation = wasAsync;
            }
        }

        /// <summary>A URP Lit material with a UV checker, to check UV layout and seams.</summary>
        public static Material Checker()
        {
            const int n = 512, cells = 8;
            var tex = new Texture2D(n, n, TextureFormat.RGBA32, true) { name = "GS UV Checker", wrapMode = TextureWrapMode.Repeat };
            var px = new Color32[n * n];
            for (int y = 0; y < n; y++)
            {
                for (int x = 0; x < n; x++)
                {
                    int cx = x * cells / n, cy = y * cells / n;
                    bool odd = ((cx + cy) & 1) == 1;
                    // Red grows with U and green with V, so orientation and flips are visible.
                    byte r = (byte)(60 + 180 * cx / (cells - 1)), g = (byte)(60 + 180 * cy / (cells - 1));
                    px[y * n + x] = odd ? new Color32(r, g, 70, 255) : new Color32((byte)(r / 3), (byte)(g / 3), 30, 255);
                }
            }
            tex.SetPixels32(px);
            tex.Apply();
            var mat = new Material(Shader.Find("Universal Render Pipeline/Lit")) { name = "GS UV Checker" };
            mat.SetTexture("_BaseMap", tex);
            mat.SetFloat("_Smoothness", 0.2f);
            return mat;
        }

        /// <summary>Batch entry: -executeMethod ...GlslStudiesPreviewMeshes.GenerateAndCheckBatch -gsOut DIR. Generates the meshes, then renders each with a UV checker and with the Terrace sample material.</summary>
        public static void GenerateAndCheckBatch()
        {
            int code = 0;
            try
            {
                var args = System.Environment.GetCommandLineArgs();
                int i = System.Array.IndexOf(args, "-gsOut");
                string outDir = i >= 0 && i + 1 < args.Length ? args[i + 1] : Path.Combine(Path.GetTempPath(), "GlslStudiesPreviewMeshes");
                if (string.IsNullOrEmpty(Shader.globalRenderPipeline))
                    Shader.globalRenderPipeline = "UniversalPipeline,LightweightPipeline";
                Generate();
                var checker = Checker();
                var terrace = AssetDatabase.LoadAssetAtPath<Material>(
                    GlslStudiesPaths.ToAssetPath(Path.Combine(GlslStudiesPaths.graphsRoot, "sculpt", "Terrace Sample.mat")));
                // The first preview render after startup comes out unlit and untextured; draw one to discard.
                RenderPng(Load("object"), "object", checker, Path.Combine(Path.GetTempPath(), "gs_preview_warmup.png"), 64);
                foreach (string d in new[] { "object", "slab", "cylinder", "disc" })
                {
                    RenderPng(Load(d), d, checker, Path.Combine(outDir, d + "_checker.png"));
                    if (terrace != null)
                        RenderPng(Load(d), d, terrace, Path.Combine(outDir, d + "_terrace.png"));
                }
                Debug.Log("[GLSL Studies] preview mesh check -> " + outDir);
            }
            catch (System.Exception e)
            {
                Debug.LogException(e);
                code = 1;
            }
            if (Application.isBatchMode)
                EditorApplication.Exit(code);
        }

        // ------------------------------------------------------------------ builder

        class Builder
        {
            readonly List<Vector3> m_Pos = new List<Vector3>();
            readonly List<Vector3> m_Nrm = new List<Vector3>();
            readonly List<Vector2> m_Uv = new List<Vector2>();
            readonly List<int>[] m_Tris = { new List<int>(), new List<int>() };

            public int Vertex(Vector3 p, Vector3 n, Vector2 uv)
            {
                m_Pos.Add(p);
                m_Nrm.Add(n.normalized);
                m_Uv.Add(uv);
                return m_Pos.Count - 1;
            }

            /// <summary>Adds a triangle, flipping its winding if needed so it faces along <paramref name="outward"/>.</summary>
            public void Tri(int sub, int a, int b, int c, Vector3 outward)
            {
                // Unity treats clockwise triangles as front faces; for those Cross(b - a, c - a) points at the viewer.
                if (Vector3.Dot(Vector3.Cross(m_Pos[b] - m_Pos[a], m_Pos[c] - m_Pos[a]), outward) < 0f)
                    (b, c) = (c, b);
                m_Tris[sub].Add(a);
                m_Tris[sub].Add(b);
                m_Tris[sub].Add(c);
            }

            public void Quad(int sub, int a, int b, int c, int d, Vector3 outward)
            {
                Tri(sub, a, b, c, outward);
                Tri(sub, a, c, d, outward);
            }

            /// <summary>Quad whose outward direction is the average of its vertex normals.</summary>
            public void Quad(int sub, int a, int b, int c, int d)
                => Quad(sub, a, b, c, d, m_Nrm[a] + m_Nrm[b] + m_Nrm[c] + m_Nrm[d]);

            public Mesh Build(string name)
            {
                var mesh = new Mesh { name = name };
                if (m_Pos.Count > 65000)
                    mesh.indexFormat = UnityEngine.Rendering.IndexFormat.UInt32;
                mesh.SetVertices(m_Pos);
                mesh.SetNormals(m_Nrm);
                mesh.SetUVs(0, m_Uv);
                mesh.subMeshCount = 2;
                mesh.SetTriangles(m_Tris[0], 0);
                mesh.SetTriangles(m_Tris[1], 1);
                mesh.RecalculateTangents();
                mesh.RecalculateBounds();
                return mesh;
            }
        }

        /// <summary>A ring of vertices: circle of <paramref name="radius"/> at height <paramref name="y"/>.</summary>
        static int[] Ring(Builder b, int segs, float radius, float y, System.Func<float, Vector3> normal, System.Func<float, Vector3, Vector2> uv)
        {
            var ids = new int[segs + 1];   // the seam vertex is duplicated so u can wrap 0..1
            for (int i = 0; i <= segs; i++)
            {
                float a = i / (float)segs * Mathf.PI * 2f;
                var p = new Vector3(Mathf.Cos(a) * radius, y, Mathf.Sin(a) * radius);
                ids[i] = b.Vertex(p, normal(a), uv(i / (float)segs, p));
            }
            return ids;
        }

        static void Strip(Builder b, int sub, int[] lo, int[] hi)
        {
            for (int i = 0; i < lo.Length - 1; i++)
                b.Quad(sub, lo[i], lo[i + 1], hi[i + 1], hi[i]);
        }

        static void Cap(Builder b, int sub, int segs, float radius, float y, bool up, System.Func<Vector3, Vector2> uv)
        {
            var n = up ? Vector3.up : Vector3.down;
            int centre = b.Vertex(new Vector3(0f, y, 0f), n, uv(new Vector3(0f, y, 0f)));
            var ring = Ring(b, segs, radius, y, _ => n, (_, p) => uv(p));
            for (int i = 0; i < segs; i++)
                b.Tri(sub, centre, ring[i], ring[i + 1], n);
        }

        static Vector2 Planar(Vector3 p, float size) => new Vector2(p.x / size + 0.5f, p.z / size + 0.5f);

        // ------------------------------------------------------------------ meshes

        /// <summary>
        /// A ball on a round pedestal. The ball is a latitude-longitude sphere with U running twice around (0..2)
        /// and V once from bottom to top (0..1), which keeps texels square at the equator. Its one seam is at the
        /// back (+Z, away from the default camera); any closed surface needs one for a non-tiling study. The
        /// pedestal top around the ball also carries the study (planar UV), so a flat reading sits next to it.
        /// </summary>
        static Mesh BuildObject()
        {
            var b = new Builder();
            const float pedR = 0.46f, pedH = 0.10f, bevel = 0.02f, ballR = 0.33f;
            const int segs = 96, lon = 128, lat = 64;
            float ballY = pedH + ballR - 0.015f;   // sunk slightly into the pedestal so there is no gap
            var centre = new Vector3(0f, ballY, 0f);

            var ids = new int[lon + 1, lat + 1];
            for (int j = 0; j <= lat; j++)
            {
                float phi = Mathf.PI * (j / (float)lat - 0.5f);      // -90 (bottom) .. +90 degrees (top)
                for (int i = 0; i <= lon; i++)
                {
                    // Start and end at +Z (the back). Going round, the front (-Z) runs from -X to +X, so U grows
                    // left to right as seen by the camera.
                    float a = Mathf.PI * 0.5f + i / (float)lon * Mathf.PI * 2f;
                    var dir = new Vector3(Mathf.Cos(a) * Mathf.Cos(phi), Mathf.Sin(phi), Mathf.Sin(a) * Mathf.Cos(phi));
                    ids[i, j] = b.Vertex(centre + dir * ballR, dir, new Vector2(2f * i / lon, j / (float)lat));
                }
            }
            for (int j = 0; j < lat; j++)
                for (int i = 0; i < lon; i++)
                    b.Quad(0, ids[i, j], ids[i + 1, j], ids[i + 1, j + 1], ids[i, j + 1]);

            // Pedestal: top disc (study, planar UV over the pedestal diameter), bevel and sides (neutral), bottom.
            float size = pedR * 2f;
            Cap(b, 0, segs, pedR - bevel, pedH, true, p => Planar(p, size));
            var topEdge = Ring(b, segs, pedR - bevel, pedH, a => new Vector3(Mathf.Cos(a), 1f, Mathf.Sin(a)), (s, p) => new Vector2(s, 1f));
            var bevelLow = Ring(b, segs, pedR, pedH - bevel, a => new Vector3(Mathf.Cos(a), 1f, Mathf.Sin(a)), (s, p) => new Vector2(s, 0.8f));
            Strip(b, 1, bevelLow, topEdge);
            var sideTop = Ring(b, segs, pedR, pedH - bevel, a => new Vector3(Mathf.Cos(a), 0f, Mathf.Sin(a)), (s, p) => new Vector2(s, 0.8f));
            var sideLow = Ring(b, segs, pedR, 0f, a => new Vector3(Mathf.Cos(a), 0f, Mathf.Sin(a)), (s, p) => new Vector2(s, 0f));
            Strip(b, 1, sideLow, sideTop);
            Cap(b, 1, segs, pedR, 0f, false, p => Planar(p, size));
            return b.Build(ObjectName);
        }

        /// <summary>A 1 x 1 slab with a chamfered top edge. Top and chamfer carry the study with one planar UV.</summary>
        static Mesh BuildSlab()
        {
            var b = new Builder();
            const float half = 0.5f, h = 0.12f, ch = 0.02f;
            Vector2 Uv(Vector3 p) => new Vector2(p.x + 0.5f, p.z + 0.5f);
            var top = new[] { new Vector3(-half + ch, h, -half + ch), new Vector3(half - ch, h, -half + ch),
                              new Vector3(half - ch, h, half - ch), new Vector3(-half + ch, h, half - ch) };
            var rim = new[] { new Vector3(-half, h - ch, -half), new Vector3(half, h - ch, -half),
                              new Vector3(half, h - ch, half), new Vector3(-half, h - ch, half) };
            var bot = new[] { new Vector3(-half, 0f, -half), new Vector3(half, 0f, -half),
                              new Vector3(half, 0f, half), new Vector3(-half, 0f, half) };
            int t0 = b.Vertex(top[0], Vector3.up, Uv(top[0])), t1 = b.Vertex(top[1], Vector3.up, Uv(top[1]));
            int t2 = b.Vertex(top[2], Vector3.up, Uv(top[2])), t3 = b.Vertex(top[3], Vector3.up, Uv(top[3]));
            b.Quad(0, t0, t1, t2, t3, Vector3.up);
            for (int i = 0; i < 4; i++)
            {
                int k = (i + 1) % 4;
                Vector3 side = Vector3.Cross(Vector3.up, rim[k] - rim[i]).normalized;
                side = Vector3.Dot(side, (rim[i] + rim[k]) * 0.5f) < 0f ? -side : side;
                Vector3 chN = (side + Vector3.up).normalized;
                b.Quad(0, b.Vertex(top[i], chN, Uv(top[i])), b.Vertex(top[k], chN, Uv(top[k])),
                       b.Vertex(rim[k], chN, Uv(rim[k])), b.Vertex(rim[i], chN, Uv(rim[i])), chN);
                float len = (rim[k] - rim[i]).magnitude;
                b.Quad(1, b.Vertex(rim[i], side, new Vector2(0f, h)), b.Vertex(rim[k], side, new Vector2(len, h)),
                       b.Vertex(bot[k], side, new Vector2(len, 0f)), b.Vertex(bot[i], side, new Vector2(0f, 0f)), side);
            }
            b.Quad(1, b.Vertex(bot[0], Vector3.down, Uv(bot[0])), b.Vertex(bot[1], Vector3.down, Uv(bot[1])),
                   b.Vertex(bot[2], Vector3.down, Uv(bot[2])), b.Vertex(bot[3], Vector3.down, Uv(bot[3])), Vector3.down);
            return b.Build(SlabName);
        }

        /// <summary>
        /// A standing cylinder for studies unwrapped onto a wall: U runs once around (0..1, seam at the back, +Z), V up
        /// the side at the same texel density. Caps are neutral.
        /// </summary>
        static Mesh BuildCylinder()
        {
            var b = new Builder();
            const float r = 0.25f, h = 0.8f;
            const int segs = 128, rows = 16;
            float circumference = 2f * Mathf.PI * r;
            int[] prev = null;
            for (int j = 0; j <= rows; j++)
            {
                float y = h * j / rows;
                // Seam at the back (+Z, away from the default camera); U grows left to right across the front.
                var ring = new int[segs + 1];
                for (int i = 0; i <= segs; i++)
                {
                    float a = i / (float)segs * Mathf.PI * 2f + Mathf.PI * 0.5f;
                    var n = new Vector3(Mathf.Cos(a), 0f, Mathf.Sin(a));
                    ring[i] = b.Vertex(n * r + Vector3.up * y, n, new Vector2(i / (float)segs, y / circumference));
                }
                if (prev != null)
                    Strip(b, 0, prev, ring);
                prev = ring;
            }
            Cap(b, 1, segs, r, h, true, p => Planar(p, 2f * r));
            Cap(b, 1, segs, r, 0f, false, p => Planar(p, 2f * r));
            return b.Build(CylinderName);
        }

        /// <summary>A round plate for centred subjects: UV (0.5, 0.5) at the centre, radius 0.5 in UV.</summary>
        static Mesh BuildDisc()
        {
            var b = new Builder();
            const float r = 0.5f, h = 0.04f;
            const int segs = 128;
            Cap(b, 0, segs, r, h, true, p => Planar(p, 2f * r));
            var rimTop = Ring(b, segs, r, h, a => new Vector3(Mathf.Cos(a), 0f, Mathf.Sin(a)), (s, p) => new Vector2(s, 1f));
            var rimLow = Ring(b, segs, r, 0f, a => new Vector3(Mathf.Cos(a), 0f, Mathf.Sin(a)), (s, p) => new Vector2(s, 0f));
            Strip(b, 1, rimLow, rimTop);
            Cap(b, 1, segs, r, 0f, false, p => Planar(p, 2f * r));
            return b.Build(DiscName);
        }
    }
}
