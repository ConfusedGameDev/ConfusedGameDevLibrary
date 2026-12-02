// GLSL Studies: Shader Graph node for wear/09_rain_cleaned_tracks_through_dust (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/09_rain_cleaned_tracks_through_dust.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/09_rain_cleaned_tracks_through_dust.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.rain_cleaned_tracks_through_dust</sg:ProviderKey>
///     <sg:DisplayName>Rain Cleaned Tracks through Dust</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Rain Cleaned Tracks through Dust</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, rain, cleaned, tracks, dust, wear</sg:SearchTerms>
///     <sg:Tooltip>Rain Cleaned Tracks through Dust (glsl-studies wear/09_rain_cleaned_tracks_through_dust). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_dustColor"><sg:DisplayName>Dust Colour</sg:DisplayName><sg:Default>0.507079, 0.393123, 0.223414</sg:Default></paramhints>
/// <paramhints name = "c_dustShadeColor"><sg:DisplayName>Dust Shade Colour</sg:DisplayName><sg:Default>0.11928, 0.0835351, 0.0469642</sg:Default></paramhints>
/// <paramhints name = "p_dustTranslucency"><sg:DisplayName>Dust Translucency</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.14</sg:Default></paramhints>
/// <paramhints name = "p_trackWidth"><sg:DisplayName>Track Width</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "p_trackMeander"><sg:DisplayName>Track Meander</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.055</sg:Default></paramhints>
/// <paramhints name = "p_sedimentStrength"><sg:DisplayName>Sediment Edge Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.91</sg:Default></paramhints>
/// <paramhints name = "p_beadRarity"><sg:DisplayName>Bead Rarity</sg:DisplayName><sg:Range>0, 0.84</sg:Range><sg:Default>0.64</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_RainCleanedTracksThroughDust(
    float2 uv, float scale, float resolution, float3 c_dustColor, float3 c_dustShadeColor, float p_dustTranslucency, float p_trackWidth, float p_trackMeander, float p_sedimentStrength, float p_beadRarity, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_rain_cleaned_tracks_through_dust_gsp_dustColor = GlslStudies_LinearToSRGB(c_dustColor);
    gs_wear_rain_cleaned_tracks_through_dust_gsp_dustShadeColor = GlslStudies_LinearToSRGB(c_dustShadeColor);
    gs_wear_rain_cleaned_tracks_through_dust_gsp_dustTranslucency = p_dustTranslucency;
    gs_wear_rain_cleaned_tracks_through_dust_gsp_trackWidth = p_trackWidth;
    gs_wear_rain_cleaned_tracks_through_dust_gsp_trackMeander = p_trackMeander;
    gs_wear_rain_cleaned_tracks_through_dust_gsp_sedimentStrength = p_sedimentStrength;
    gs_wear_rain_cleaned_tracks_through_dust_gsp_beadRarity = p_beadRarity;
    float4 c;
    gs_wear_rain_cleaned_tracks_through_dust_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
