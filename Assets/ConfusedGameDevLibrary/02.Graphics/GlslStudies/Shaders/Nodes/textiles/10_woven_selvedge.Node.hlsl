// GLSL Studies: Shader Graph node for textiles/10_woven_selvedge (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/10_woven_selvedge.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/10_woven_selvedge.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.woven_selvedge</sg:ProviderKey>
///     <sg:DisplayName>Woven Selvedge</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Woven Selvedge</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, woven, selvedge, textiles</sg:SearchTerms>
///     <sg:Tooltip>Woven Selvedge (glsl-studies textiles/10_woven_selvedge). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_indigoColor"><sg:DisplayName>Indigo Colour</sg:DisplayName><sg:Default>0.0169641, 0.0425091, 0.065102</sg:Default></paramhints>
/// <paramhints name = "c_indigoLightColor"><sg:DisplayName>Indigo Light Colour</sg:DisplayName><sg:Default>0.0683849, 0.132868, 0.154872</sg:Default></paramhints>
/// <paramhints name = "c_selvedgeWarpColor"><sg:DisplayName>Selvedge Warp Colour</sg:DisplayName><sg:Default>0.655931, 0.587016, 0.367246</sg:Default></paramhints>
/// <paramhints name = "c_accentStripeColor"><sg:DisplayName>Accent Stripe Colour</sg:DisplayName><sg:Default>0.393123, 0.0343648, 0.0205374</sg:Default></paramhints>
/// <paramhints name = "c_weftColor"><sg:DisplayName>Weft Colour</sg:DisplayName><sg:Default>0.132868, 0.195994, 0.195994</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.170645, 0.116016, 0.073239</sg:Default></paramhints>
/// <paramhints name = "p_warpWidth"><sg:DisplayName>Warp Width</sg:DisplayName><sg:Range>0.2, 0.5</sg:Range><sg:Default>0.43</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_WovenSelvedge(
    float2 uv, float scale, float resolution, float3 c_indigoColor, float3 c_indigoLightColor, float3 c_selvedgeWarpColor, float3 c_accentStripeColor, float3 c_weftColor, float3 c_backgroundColor, float p_warpWidth, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_woven_selvedge_gsp_indigoColor = GlslStudies_LinearToSRGB(c_indigoColor);
    gs_textiles_woven_selvedge_gsp_indigoLightColor = GlslStudies_LinearToSRGB(c_indigoLightColor);
    gs_textiles_woven_selvedge_gsp_selvedgeWarpColor = GlslStudies_LinearToSRGB(c_selvedgeWarpColor);
    gs_textiles_woven_selvedge_gsp_accentStripeColor = GlslStudies_LinearToSRGB(c_accentStripeColor);
    gs_textiles_woven_selvedge_gsp_weftColor = GlslStudies_LinearToSRGB(c_weftColor);
    gs_textiles_woven_selvedge_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_textiles_woven_selvedge_gsp_warpWidth = p_warpWidth;
    float4 c;
    gs_textiles_woven_selvedge_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
