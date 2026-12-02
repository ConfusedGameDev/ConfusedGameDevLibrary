// GLSL Studies: Shader Graph node for wear/10_soot_spreading_above_a_vent (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/10_soot_spreading_above_a_vent.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/10_soot_spreading_above_a_vent.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.soot_spreading_above_a_vent</sg:ProviderKey>
///     <sg:DisplayName>Soot Spreading above a Vent</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Soot Spreading above a Vent</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, soot, spreading, vent, wear</sg:SearchTerms>
///     <sg:Tooltip>Soot Spreading above a Vent (glsl-studies wear/10_soot_spreading_above_a_vent). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_wallColor"><sg:DisplayName>Wall Colour</sg:DisplayName><sg:Default>0.748414, 0.692071, 0.507079</sg:Default></paramhints>
/// <paramhints name = "c_wallShadeColor"><sg:DisplayName>Wall Shade Colour</sg:DisplayName><sg:Default>0.507079, 0.45658, 0.330344</sg:Default></paramhints>
/// <paramhints name = "c_sootColor"><sg:DisplayName>Soot Colour</sg:DisplayName><sg:Default>0.010336, 0.00941323, 0.0075841</sg:Default></paramhints>
/// <paramhints name = "c_ventColor"><sg:DisplayName>Vent Colour</sg:DisplayName><sg:Default>0.0889815, 0.0940557, 0.0772627</sg:Default></paramhints>
/// <paramhints name = "p_sootDensity"><sg:DisplayName>Soot Density</sg:DisplayName><sg:Range>0.2, 8</sg:Range><sg:Default>2.65</sg:Default></paramhints>
/// <paramhints name = "p_sootHeightFade"><sg:DisplayName>Soot Fade With Height</sg:DisplayName><sg:Range>0.05, 3</sg:Range><sg:Default>0.94</sg:Default></paramhints>
/// <paramhints name = "p_plumeDrift"><sg:DisplayName>Plume Drift</sg:DisplayName><sg:Range>-0.5, 0.5</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "p_plumeSpread"><sg:DisplayName>Plume Spread</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.103</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_SootSpreadingAboveAVent(
    float2 uv, float scale, float resolution, float time, float3 c_wallColor, float3 c_wallShadeColor, float3 c_sootColor, float3 c_ventColor, float p_sootDensity, float p_sootHeightFade, float p_plumeDrift, float p_plumeSpread, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_soot_spreading_above_a_vent_gsp_wallColor = GlslStudies_LinearToSRGB(c_wallColor);
    gs_wear_soot_spreading_above_a_vent_gsp_wallShadeColor = GlslStudies_LinearToSRGB(c_wallShadeColor);
    gs_wear_soot_spreading_above_a_vent_gsp_sootColor = GlslStudies_LinearToSRGB(c_sootColor);
    gs_wear_soot_spreading_above_a_vent_gsp_ventColor = GlslStudies_LinearToSRGB(c_ventColor);
    gs_wear_soot_spreading_above_a_vent_gsp_sootDensity = p_sootDensity;
    gs_wear_soot_spreading_above_a_vent_gsp_sootHeightFade = p_sootHeightFade;
    gs_wear_soot_spreading_above_a_vent_gsp_plumeDrift = p_plumeDrift;
    gs_wear_soot_spreading_above_a_vent_gsp_plumeSpread = p_plumeSpread;
    float4 c;
    gs_wear_soot_spreading_above_a_vent_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
