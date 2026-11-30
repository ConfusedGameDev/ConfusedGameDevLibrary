namespace ConfusedGameDev.GlslStudies
{
    /// <summary>
    /// Identifies the GLSL Studies tool collection. The studies themselves are shader code
    /// (Shader Graph nodes under 02.Graphics/GlslStudies); runtime C# arrives with the scene tiers.
    /// </summary>
    public static class GlslStudiesInfo
    {
        /// <summary>Upstream library the shaders are transpiled from.</summary>
        public const string upstreamRepository = "https://github.com/gokayfem/glsl-studies";

        /// <summary>Prefix of every Shader Graph provider key shipped by this collection.</summary>
        public const string providerKeyPrefix = "cgd.glslstudies.";

        /// <summary>Shader Graph search category that holds the study nodes.</summary>
        public const string nodeCategory = "GLSL Studies";
    }
}
