// GLSL Studies: Shader Graph node for ice/11_meltwater_channels_incised_into_ice (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/11_meltwater_channels_incised_into_ice.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/11_meltwater_channels_incised_into_ice.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.meltwater_channels_incised_into_ice</sg:ProviderKey>
///     <sg:DisplayName>Meltwater Channels Incised into Ice</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Meltwater Channels Incised into Ice</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, meltwater, channels, incised, ice</sg:SearchTerms>
///     <sg:Tooltip>Meltwater Channels Incised into Ice (glsl-studies ice/11_meltwater_channels_incised_into_ice). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_iceColor"><sg:DisplayName>Ice Colour</sg:DisplayName><sg:Default>0.868899, 0.933107, 0.933107</sg:Default></paramhints>
/// <paramhints name = "c_iceShadeColor"><sg:DisplayName>Ice Shade Colour</sg:DisplayName><sg:Default>0.223414, 0.477, 0.603827</sg:Default></paramhints>
/// <paramhints name = "c_wallColor"><sg:DisplayName>Channel Wall Colour</sg:DisplayName><sg:Default>0.0508761, 0.263273, 0.380056</sg:Default></paramhints>
/// <paramhints name = "c_shallowWaterColor"><sg:DisplayName>Shallow Water Colour</sg:DisplayName><sg:Default>0.0637238, 0.406448, 0.393123</sg:Default></paramhints>
/// <paramhints name = "c_deepWaterColor"><sg:DisplayName>Deep Water Colour</sg:DisplayName><sg:Default>0.00193498, 0.106539, 0.187317</sg:Default></paramhints>
/// <paramhints name = "p_channelWidth"><sg:DisplayName>Channel Width</sg:DisplayName><sg:Range>0.08, 0.45</sg:Range><sg:Default>0.249</sg:Default></paramhints>
/// <paramhints name = "p_meander"><sg:DisplayName>Meander</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.29</sg:Default></paramhints>
/// <paramhints name = "p_crackStrength"><sg:DisplayName>Crack Strength</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.17</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_MeltwaterChannelsIncisedIntoIce(
    float2 uv, float scale, float resolution, float3 c_iceColor, float3 c_iceShadeColor, float3 c_wallColor, float3 c_shallowWaterColor, float3 c_deepWaterColor, float p_channelWidth, float p_meander, float p_crackStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_meltwater_channels_incised_into_ice_gsp_iceColor = GlslStudies_LinearToSRGB(c_iceColor);
    gs_ice_meltwater_channels_incised_into_ice_gsp_iceShadeColor = GlslStudies_LinearToSRGB(c_iceShadeColor);
    gs_ice_meltwater_channels_incised_into_ice_gsp_wallColor = GlslStudies_LinearToSRGB(c_wallColor);
    gs_ice_meltwater_channels_incised_into_ice_gsp_shallowWaterColor = GlslStudies_LinearToSRGB(c_shallowWaterColor);
    gs_ice_meltwater_channels_incised_into_ice_gsp_deepWaterColor = GlslStudies_LinearToSRGB(c_deepWaterColor);
    gs_ice_meltwater_channels_incised_into_ice_gsp_channelWidth = p_channelWidth;
    gs_ice_meltwater_channels_incised_into_ice_gsp_meander = p_meander;
    gs_ice_meltwater_channels_incised_into_ice_gsp_crackStrength = p_crackStrength;
    float4 c;
    gs_ice_meltwater_channels_incised_into_ice_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
