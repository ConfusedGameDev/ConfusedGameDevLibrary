// GLSL Studies: Shader Graph node for ice/01_ribbed_icicle_growth (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/01_ribbed_icicle_growth.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/01_ribbed_icicle_growth.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.ribbed_icicle_growth</sg:ProviderKey>
///     <sg:DisplayName>Ribbed Icicle Growth</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Ribbed Icicle Growth</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, ribbed, icicle, growth, ice</sg:SearchTerms>
///     <sg:Tooltip>Ribbed Icicle Growth (glsl-studies ice/01_ribbed_icicle_growth). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_iceTint"><sg:DisplayName>Ice Tint Colour</sg:DisplayName><sg:Default>0.638283, 0.890005, 1</sg:Default></paramhints>
/// <paramhints name = "p_ribFrequency"><sg:DisplayName>Rib Frequency</sg:DisplayName><sg:Range>10, 120</sg:Range><sg:Default>53</sg:Default></paramhints>
/// <paramhints name = "p_ribDepth"><sg:DisplayName>Rib Depth</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.045</sg:Default></paramhints>
/// <paramhints name = "p_bubbleSparsity"><sg:DisplayName>Bubble Sparsity</sg:DisplayName><sg:Range>0.5, 1</sg:Range><sg:Default>0.86</sg:Default></paramhints>
/// <paramhints name = "c_rockColor"><sg:DisplayName>Rock Colour</sg:DisplayName><sg:Default>0.178868, 0.162647, 0.0946296</sg:Default></paramhints>
/// <paramhints name = "c_snowColor"><sg:DisplayName>Snow Colour</sg:DisplayName><sg:Default>0.787412, 0.827571, 0.729347</sg:Default></paramhints>
/// <paramhints name = "c_snowShadeColor"><sg:DisplayName>Snow Shade Colour</sg:DisplayName><sg:Default>0.178868, 0.306999, 0.318547</sg:Default></paramhints>
/// <paramhints name = "c_forestColor"><sg:DisplayName>Forest Colour</sg:DisplayName><sg:Default>0.0379723, 0.0558131, 0.0359785</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_RibbedIcicleGrowth(
    float2 uv, float scale, float resolution, float3 c_iceTint, float p_ribFrequency, float p_ribDepth, float p_bubbleSparsity, float3 c_rockColor, float3 c_snowColor, float3 c_snowShadeColor, float3 c_forestColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_ribbed_icicle_growth_gsp_iceTint = GlslStudies_LinearToSRGB(c_iceTint);
    gs_ice_ribbed_icicle_growth_gsp_ribFrequency = p_ribFrequency;
    gs_ice_ribbed_icicle_growth_gsp_ribDepth = p_ribDepth;
    gs_ice_ribbed_icicle_growth_gsp_bubbleSparsity = p_bubbleSparsity;
    gs_ice_ribbed_icicle_growth_gsp_rockColor = GlslStudies_LinearToSRGB(c_rockColor);
    gs_ice_ribbed_icicle_growth_gsp_snowColor = GlslStudies_LinearToSRGB(c_snowColor);
    gs_ice_ribbed_icicle_growth_gsp_snowShadeColor = GlslStudies_LinearToSRGB(c_snowShadeColor);
    gs_ice_ribbed_icicle_growth_gsp_forestColor = GlslStudies_LinearToSRGB(c_forestColor);
    float4 c;
    gs_ice_ribbed_icicle_growth_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
