using System.IO;
using System.Runtime.CompilerServices;
using UnityEngine;

namespace ConfusedGameDev.GlslStudies.Editor
{
    /// <summary>Locates the collection's folders whether it lives in Assets/ or in an installed package.</summary>
    internal static class GlslStudiesPaths
    {
        static string ThisFile([CallerFilePath] string path = "") => path;

        /// <summary>Absolute path of 01.Scripts/GlslStudies.</summary>
        public static string scriptsRoot => Path.GetFullPath(Path.Combine(Path.GetDirectoryName(ThisFile()), ".."));

        public static string toolsDir => Path.Combine(scriptsRoot, "Tools~");
        public static string transpilerScript => Path.Combine(toolsDir, "transpiler", "sync.py");
        public static string parityScript => Path.Combine(toolsDir, "parity", "parity.py");
        public static string packageRoot => Path.GetFullPath(Path.Combine(scriptsRoot, "..", ".."));
        public static string graphicsRoot => Path.Combine(packageRoot, "02.Graphics", "GlslStudies");
        public static string syncReport => Path.Combine(graphicsRoot, "Shaders", "Generated", "SyncReport.md");
        public static string graphsRoot => Path.Combine(graphicsRoot, "Graphs");

        /// <summary>Converts an absolute path to an AssetDatabase path (Assets/... or Packages/...).</summary>
        public static string ToAssetPath(string fullPath)
        {
            string full = Path.GetFullPath(fullPath).Replace('\\', '/');
            string assets = Path.GetFullPath(Application.dataPath).Replace('\\', '/');
            if (full.StartsWith(assets))
                return "Assets" + full.Substring(assets.Length);
            var info = UnityEditor.PackageManager.PackageInfo.FindForAssembly(typeof(GlslStudiesPaths).Assembly);
            if (info != null)
            {
                string resolved = Path.GetFullPath(info.resolvedPath).Replace('\\', '/');
                if (full.StartsWith(resolved))
                    return "Packages/" + info.name + full.Substring(resolved.Length);
            }
            return null;
        }
    }
}
