// GLSL Studies: Shader Graph node for textiles/12_velvet (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/12_velvet.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/12_velvet.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.velvet</sg:ProviderKey>
///     <sg:DisplayName>Velvet</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Velvet</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, velvet, textiles</sg:SearchTerms>
///     <sg:Tooltip>Velvet (glsl-studies textiles/12_velvet). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_velvetColor"><sg:DisplayName>Velvet Colour</sg:DisplayName><sg:Default>0.0529008, 0.0040265, 0.0113095</sg:Default></paramhints>
/// <paramhints name = "c_sheenColor"><sg:DisplayName>Sheen Colour</sg:DisplayName><sg:Default>0.284647, 0.0294883, 0.0562366</sg:Default></paramhints>
/// <paramhints name = "c_foldHighlightColor"><sg:DisplayName>Fold Highlight Colour</sg:DisplayName><sg:Default>0.0272118, 0.00669338, 0.0116454</sg:Default></paramhints>
/// <paramhints name = "p_brushMarkStrength"><sg:DisplayName>Brush Mark Strength</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>2.05</sg:Default></paramhints>
/// <paramhints name = "p_fibreLength"><sg:DisplayName>Fibre Length</sg:DisplayName><sg:Range>0.2, 1</sg:Range><sg:Default>0.62</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_Velvet(
    float2 uv, float scale, float resolution, float3 c_velvetColor, float3 c_sheenColor, float3 c_foldHighlightColor, float p_brushMarkStrength, float p_fibreLength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_velvet_gsp_velvetColor = GlslStudies_LinearToSRGB(c_velvetColor);
    gs_textiles_velvet_gsp_sheenColor = GlslStudies_LinearToSRGB(c_sheenColor);
    gs_textiles_velvet_gsp_foldHighlightColor = GlslStudies_LinearToSRGB(c_foldHighlightColor);
    gs_textiles_velvet_gsp_brushMarkStrength = p_brushMarkStrength;
    gs_textiles_velvet_gsp_fibreLength = p_fibreLength;
    float4 c;
    gs_textiles_velvet_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
