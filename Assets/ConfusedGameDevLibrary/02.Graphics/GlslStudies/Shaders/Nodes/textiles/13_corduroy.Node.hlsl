// GLSL Studies: Shader Graph node for textiles/13_corduroy (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/13_corduroy.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/13_corduroy.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.corduroy</sg:ProviderKey>
///     <sg:DisplayName>Corduroy</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Corduroy</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, corduroy, textiles</sg:SearchTerms>
///     <sg:Tooltip>Corduroy (glsl-studies textiles/13_corduroy). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_waleColor"><sg:DisplayName>Wale Colour</sg:DisplayName><sg:Default>0.499458, 0.273838, 0.09753</sg:Default></paramhints>
/// <paramhints name = "c_waleShadeColor"><sg:DisplayName>Wale Shade Colour</sg:DisplayName><sg:Default>0.263273, 0.125967, 0.0417916</sg:Default></paramhints>
/// <paramhints name = "c_groundColor"><sg:DisplayName>Furrow Colour</sg:DisplayName><sg:Default>0.0683849, 0.0450764, 0.019837</sg:Default></paramhints>
/// <paramhints name = "c_stitchColor"><sg:DisplayName>Stitch Colour</sg:DisplayName><sg:Default>0.729347, 0.43388, 0.154872</sg:Default></paramhints>
/// <paramhints name = "p_waleDensity"><sg:DisplayName>Wale Density</sg:DisplayName><sg:Range>3, 14</sg:Range><sg:Default>6.75</sg:Default></paramhints>
/// <paramhints name = "p_waleWidth"><sg:DisplayName>Wale Width</sg:DisplayName><sg:Range>0.2, 0.5</sg:Range><sg:Default>0.412</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_Corduroy(
    float2 uv, float scale, float resolution, float3 c_waleColor, float3 c_waleShadeColor, float3 c_groundColor, float3 c_stitchColor, float p_waleDensity, float p_waleWidth, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_corduroy_gsp_waleColor = GlslStudies_LinearToSRGB(c_waleColor);
    gs_textiles_corduroy_gsp_waleShadeColor = GlslStudies_LinearToSRGB(c_waleShadeColor);
    gs_textiles_corduroy_gsp_groundColor = GlslStudies_LinearToSRGB(c_groundColor);
    gs_textiles_corduroy_gsp_stitchColor = GlslStudies_LinearToSRGB(c_stitchColor);
    gs_textiles_corduroy_gsp_waleDensity = p_waleDensity;
    gs_textiles_corduroy_gsp_waleWidth = p_waleWidth;
    float4 c;
    gs_textiles_corduroy_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
