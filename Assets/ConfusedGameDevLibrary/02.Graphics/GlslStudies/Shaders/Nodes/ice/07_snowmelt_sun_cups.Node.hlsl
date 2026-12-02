// GLSL Studies: Shader Graph node for ice/07_snowmelt_sun_cups (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/07_snowmelt_sun_cups.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/07_snowmelt_sun_cups.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.snowmelt_sun_cups</sg:ProviderKey>
///     <sg:DisplayName>Snowmelt Sun Cups</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Snowmelt Sun Cups</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, snowmelt, sun, cups, ice</sg:SearchTerms>
///     <sg:Tooltip>Snowmelt Sun Cups (glsl-studies ice/07_snowmelt_sun_cups). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_snowColor"><sg:DisplayName>Snow Colour</sg:DisplayName><sg:Default>0.330344, 0.477, 0.587016</sg:Default></paramhints>
/// <paramhints name = "c_snowShadeColor"><sg:DisplayName>Snow Shade Colour</sg:DisplayName><sg:Default>0.187317, 0.330344, 0.491905</sg:Default></paramhints>
/// <paramhints name = "p_cupDensity"><sg:DisplayName>Cup Density</sg:DisplayName><sg:Range>1, 6</sg:Range><sg:Default>2.8</sg:Default></paramhints>
/// <paramhints name = "p_cupDepth"><sg:DisplayName>Cup Depth</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.183</sg:Default></paramhints>
/// <paramhints name = "p_rimSoftness"><sg:DisplayName>Rim Softness</sg:DisplayName><sg:Range>0, 0.08</sg:Range><sg:Default>0.0275</sg:Default></paramhints>
/// <paramhints name = "p_dirtStrength"><sg:DisplayName>Dirt Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.33</sg:Default></paramhints>
/// <paramhints name = "p_grainContrast"><sg:DisplayName>Grain Contrast</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.051</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_SnowmeltSunCups(
    float2 uv, float scale, float resolution, float3 c_snowColor, float3 c_snowShadeColor, float p_cupDensity, float p_cupDepth, float p_rimSoftness, float p_dirtStrength, float p_grainContrast, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_snowmelt_sun_cups_gsp_snowColor = GlslStudies_LinearToSRGB(c_snowColor);
    gs_ice_snowmelt_sun_cups_gsp_snowShadeColor = GlslStudies_LinearToSRGB(c_snowShadeColor);
    gs_ice_snowmelt_sun_cups_gsp_cupDensity = p_cupDensity;
    gs_ice_snowmelt_sun_cups_gsp_cupDepth = p_cupDepth;
    gs_ice_snowmelt_sun_cups_gsp_rimSoftness = p_rimSoftness;
    gs_ice_snowmelt_sun_cups_gsp_dirtStrength = p_dirtStrength;
    gs_ice_snowmelt_sun_cups_gsp_grainContrast = p_grainContrast;
    float4 c;
    gs_ice_snowmelt_sun_cups_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
