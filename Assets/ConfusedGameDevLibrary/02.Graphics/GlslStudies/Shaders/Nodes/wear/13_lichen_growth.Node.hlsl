// GLSL Studies: Shader Graph node for wear/13_lichen_growth (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/13_lichen_growth.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/13_lichen_growth.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.lichen_growth</sg:ProviderKey>
///     <sg:DisplayName>Lichen Growth</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Lichen Growth</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, lichen, growth, wear</sg:SearchTerms>
///     <sg:Tooltip>Lichen Growth (glsl-studies wear/13_lichen_growth). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_rockColor"><sg:DisplayName>Rock Colour</sg:DisplayName><sg:Default>0.170645, 0.143625, 0.106539</sg:Default></paramhints>
/// <paramhints name = "c_rockShadeColor"><sg:DisplayName>Rock Shade Colour</sg:DisplayName><sg:Default>0.0407288, 0.047732, 0.0435986</sg:Default></paramhints>
/// <paramhints name = "c_lichenColor"><sg:DisplayName>Lichen Colour</sg:DisplayName><sg:Default>0.25295, 0.291249, 0.0727448</sg:Default></paramhints>
/// <paramhints name = "c_lichenLightColor"><sg:DisplayName>Lichen Light Colour</sg:DisplayName><sg:Default>0.603827, 0.595387, 0.142892</sg:Default></paramhints>
/// <paramhints name = "c_fruitColor"><sg:DisplayName>Fruiting Body Colour</sg:DisplayName><sg:Default>0.0121601, 0.0126878, 0.00882583</sg:Default></paramhints>
/// <paramhints name = "p_areoleDensity"><sg:DisplayName>Areole Density</sg:DisplayName><sg:Range>5, 60</sg:Range><sg:Default>23</sg:Default></paramhints>
/// <paramhints name = "p_crackWidth"><sg:DisplayName>Crack Width</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.034</sg:Default></paramhints>
/// <paramhints name = "p_colonySpread"><sg:DisplayName>Colony Spread</sg:DisplayName><sg:Range>-0.2, 0.5</sg:Range><sg:Default>0.037</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_LichenGrowth(
    float2 uv, float scale, float resolution, float time, float3 c_rockColor, float3 c_rockShadeColor, float3 c_lichenColor, float3 c_lichenLightColor, float3 c_fruitColor, float p_areoleDensity, float p_crackWidth, float p_colonySpread, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_lichen_growth_gsp_rockColor = GlslStudies_LinearToSRGB(c_rockColor);
    gs_wear_lichen_growth_gsp_rockShadeColor = GlslStudies_LinearToSRGB(c_rockShadeColor);
    gs_wear_lichen_growth_gsp_lichenColor = GlslStudies_LinearToSRGB(c_lichenColor);
    gs_wear_lichen_growth_gsp_lichenLightColor = GlslStudies_LinearToSRGB(c_lichenLightColor);
    gs_wear_lichen_growth_gsp_fruitColor = GlslStudies_LinearToSRGB(c_fruitColor);
    gs_wear_lichen_growth_gsp_areoleDensity = p_areoleDensity;
    gs_wear_lichen_growth_gsp_crackWidth = p_crackWidth;
    gs_wear_lichen_growth_gsp_colonySpread = p_colonySpread;
    float4 c;
    gs_wear_lichen_growth_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
