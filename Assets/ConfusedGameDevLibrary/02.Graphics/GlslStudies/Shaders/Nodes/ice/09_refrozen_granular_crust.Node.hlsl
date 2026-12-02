// GLSL Studies: Shader Graph node for ice/09_refrozen_granular_crust (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/09_refrozen_granular_crust.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/09_refrozen_granular_crust.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.refrozen_granular_crust</sg:ProviderKey>
///     <sg:DisplayName>Refrozen Granular Crust</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Refrozen Granular Crust</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, refrozen, granular, crust, ice</sg:SearchTerms>
///     <sg:Tooltip>Refrozen Granular Crust (glsl-studies ice/09_refrozen_granular_crust). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_snowColor"><sg:DisplayName>Snow Colour</sg:DisplayName><sg:Default>0.911408, 0.933107, 0.868899</sg:Default></paramhints>
/// <paramhints name = "c_snowShadeColor"><sg:DisplayName>Snow Shade Colour</sg:DisplayName><sg:Default>0.522522, 0.692071, 0.807346</sg:Default></paramhints>
/// <paramhints name = "c_crustColor"><sg:DisplayName>Crust Colour</sg:DisplayName><sg:Default>0.868899, 0.933107, 0.933107</sg:Default></paramhints>
/// <paramhints name = "c_crustShadeColor"><sg:DisplayName>Crust Shade Colour</sg:DisplayName><sg:Default>0.25295, 0.462361, 0.538236</sg:Default></paramhints>
/// <paramhints name = "c_seamColor"><sg:DisplayName>Ice Seam Colour</sg:DisplayName><sg:Default>0.0396819, 0.178868, 0.263273</sg:Default></paramhints>
/// <paramhints name = "p_grainDensity"><sg:DisplayName>Grain Density</sg:DisplayName><sg:Range>4, 30</sg:Range><sg:Default>13.5</sg:Default></paramhints>
/// <paramhints name = "p_grainRelief"><sg:DisplayName>Grain Relief</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.015</sg:Default></paramhints>
/// <paramhints name = "p_crustThickness"><sg:DisplayName>Crust Thickness</sg:DisplayName><sg:Range>0.02, 0.25</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_RefrozenGranularCrust(
    float2 uv, float scale, float resolution, float3 c_snowColor, float3 c_snowShadeColor, float3 c_crustColor, float3 c_crustShadeColor, float3 c_seamColor, float p_grainDensity, float p_grainRelief, float p_crustThickness, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_refrozen_granular_crust_gsp_snowColor = GlslStudies_LinearToSRGB(c_snowColor);
    gs_ice_refrozen_granular_crust_gsp_snowShadeColor = GlslStudies_LinearToSRGB(c_snowShadeColor);
    gs_ice_refrozen_granular_crust_gsp_crustColor = GlslStudies_LinearToSRGB(c_crustColor);
    gs_ice_refrozen_granular_crust_gsp_crustShadeColor = GlslStudies_LinearToSRGB(c_crustShadeColor);
    gs_ice_refrozen_granular_crust_gsp_seamColor = GlslStudies_LinearToSRGB(c_seamColor);
    gs_ice_refrozen_granular_crust_gsp_grainDensity = p_grainDensity;
    gs_ice_refrozen_granular_crust_gsp_grainRelief = p_grainRelief;
    gs_ice_refrozen_granular_crust_gsp_crustThickness = p_crustThickness;
    float4 c;
    gs_ice_refrozen_granular_crust_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
