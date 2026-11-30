using System;
using System.Diagnostics;
using System.IO;
using System.Text;
using UnityEditor;
using UnityEngine;
using Debug = UnityEngine.Debug;

namespace ConfusedGameDev.GlslStudies.Editor
{
    /// <summary>
    /// Menu commands that run the Python transpiler (FR-25). The transpiler needs Python 3 on PATH;
    /// set another interpreter with Tools/ConfusedGameDev/GLSL Studies/Set Python Path.
    /// </summary>
    internal static class GlslStudiesSync
    {
        const string k_Menu = "Tools/ConfusedGameDev/GLSL Studies/";
        const string k_PythonPref = "ConfusedGameDev.GlslStudies.Python";

        static string python => EditorPrefs.GetString(k_PythonPref, Application.platform == RuntimePlatform.WindowsEditor ? "python" : "python3");

        [MenuItem(k_Menu + "Sync From Upstream", priority = 1)]
        static void Sync()
        {
            int code = RunPython(GlslStudiesPaths.transpilerScript, "", "Transpiling GLSL studies", out string output);
            AssetDatabase.Refresh();
            if (code == 0)
                Debug.Log("[GLSL Studies] Sync finished.\n" + output);
            else
                Debug.LogError($"[GLSL Studies] Sync failed (exit {code}).\n" + output);
            string report = GlslStudiesPaths.ToAssetPath(GlslStudiesPaths.syncReport);
            var asset = report != null ? AssetDatabase.LoadAssetAtPath<TextAsset>(report) : null;
            if (asset != null)
                AssetDatabase.OpenAsset(asset);
        }

        [MenuItem(k_Menu + "Survey Upstream Coverage", priority = 2)]
        static void Survey()
        {
            int code = RunPython(GlslStudiesPaths.transpilerScript, "--survey", "Surveying upstream studies", out string output);
            if (code == 0)
                Debug.Log("[GLSL Studies] Transpiler coverage of every upstream lib study:\n" + output);
            else
                Debug.LogError($"[GLSL Studies] Survey failed (exit {code}).\n" + output);
        }

        [MenuItem(k_Menu + "Set Python Path...", priority = 50)]
        static void SetPython()
        {
            string path = EditorUtility.OpenFilePanel("Python 3 interpreter", "", "");
            if (!string.IsNullOrEmpty(path))
                EditorPrefs.SetString(k_PythonPref, path);
        }

        internal static int RunPython(string script, string args, string title, out string output)
        {
            var psi = new ProcessStartInfo
            {
                FileName = python,
                Arguments = $"\"{script}\" {args}",
                WorkingDirectory = Path.GetDirectoryName(script),
                UseShellExecute = false,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                CreateNoWindow = true,
                StandardOutputEncoding = Encoding.UTF8,
                StandardErrorEncoding = Encoding.UTF8,
            };
            var sb = new StringBuilder();
            try
            {
                EditorUtility.DisplayProgressBar("GLSL Studies", title, 0.5f);
                using var p = Process.Start(psi);
                p.OutputDataReceived += (_, e) => { if (e.Data != null) lock (sb) sb.AppendLine(e.Data); };
                p.ErrorDataReceived += (_, e) => { if (e.Data != null) lock (sb) sb.AppendLine(e.Data); };
                p.BeginOutputReadLine();
                p.BeginErrorReadLine();
                p.WaitForExit();
                output = sb.ToString();
                return p.ExitCode;
            }
            catch (Exception e)
            {
                output = $"Could not run '{python}': {e.Message}. Install Python 3 or set its path in {k_Menu}Set Python Path.";
                return -1;
            }
            finally
            {
                EditorUtility.ClearProgressBar();
            }
        }
    }
}
