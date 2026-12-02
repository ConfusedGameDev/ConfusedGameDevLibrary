// GLSL Studies: Shader Graph node for ice/02_windward_rime_accretion (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/02_windward_rime_accretion.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/02_windward_rime_accretion.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.windward_rime_accretion</sg:ProviderKey>
///     <sg:DisplayName>Windward Rime Accretion</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Windward Rime Accretion</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, windward, rime, accretion, ice</sg:SearchTerms>
///     <sg:Tooltip>Windward Rime Accretion (glsl-studies ice/02_windward_rime_accretion). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_rimeColor"><sg:DisplayName>Rime Colour</sg:DisplayName><sg:Default>0.911408, 0.933107, 0.807346</sg:Default></paramhints>
/// <paramhints name = "c_rimeShadeColor"><sg:DisplayName>Rime Shade Colour</sg:DisplayName><sg:Default>0.073239, 0.147319, 0.170645</sg:Default></paramhints>
/// <paramhints name = "c_barkColor"><sg:DisplayName>Bark Colour</sg:DisplayName><sg:Default>0.195994, 0.09753, 0.0432336</sg:Default></paramhints>
/// <paramhints name = "c_barkShadeColor"><sg:DisplayName>Bark Shade Colour</sg:DisplayName><sg:Default>0.0128666, 0.00812243, 0.00553196</sg:Default></paramhints>
/// <paramhints name = "p_featherLength"><sg:DisplayName>Feather Length</sg:DisplayName><sg:Range>1, 16</sg:Range><sg:Default>8.8</sg:Default></paramhints>
/// <paramhints name = "p_lobeWidth"><sg:DisplayName>Lobe Width</sg:DisplayName><sg:Range>0.1, 1.2</sg:Range><sg:Default>0.52</sg:Default></paramhints>
/// <paramhints name = "p_edgeRoughness"><sg:DisplayName>Edge Roughness</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.46</sg:Default></paramhints>
/// <paramhints name = "c_fogColor"><sg:DisplayName>Fog Colour</sg:DisplayName><sg:Default>0.242867, 0.330344, 0.354692</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_WindwardRimeAccretion(
    float2 uv, float scale, float resolution, float3 c_rimeColor, float3 c_rimeShadeColor, float3 c_barkColor, float3 c_barkShadeColor, float p_featherLength, float p_lobeWidth, float p_edgeRoughness, float3 c_fogColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_windward_rime_accretion_gsp_rimeColor = GlslStudies_LinearToSRGB(c_rimeColor);
    gs_ice_windward_rime_accretion_gsp_rimeShadeColor = GlslStudies_LinearToSRGB(c_rimeShadeColor);
    gs_ice_windward_rime_accretion_gsp_barkColor = GlslStudies_LinearToSRGB(c_barkColor);
    gs_ice_windward_rime_accretion_gsp_barkShadeColor = GlslStudies_LinearToSRGB(c_barkShadeColor);
    gs_ice_windward_rime_accretion_gsp_featherLength = p_featherLength;
    gs_ice_windward_rime_accretion_gsp_lobeWidth = p_lobeWidth;
    gs_ice_windward_rime_accretion_gsp_edgeRoughness = p_edgeRoughness;
    gs_ice_windward_rime_accretion_gsp_fogColor = GlslStudies_LinearToSRGB(c_fogColor);
    float4 c;
    gs_ice_windward_rime_accretion_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
