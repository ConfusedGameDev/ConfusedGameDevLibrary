// GLSL Studies: Shader Graph node for wear/01_directional_scuff_scratches (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/01_directional_scuff_scratches.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/01_directional_scuff_scratches.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.directional_scuff_scratches</sg:ProviderKey>
///     <sg:DisplayName>Directional Scuff Scratches</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Directional Scuff Scratches</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, directional, scuff, scratches, wear</sg:SearchTerms>
///     <sg:Tooltip>Directional Scuff Scratches (glsl-studies wear/01_directional_scuff_scratches). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_steelColor"><sg:DisplayName>Steel Colour</sg:DisplayName><sg:Default>0.0782883, 0.114725, 0.143625</sg:Default></paramhints>
/// <paramhints name = "c_burrColor"><sg:DisplayName>Burr Colour</sg:DisplayName><sg:Default>0.204902, 0.195994, 0.147319</sg:Default></paramhints>
/// <paramhints name = "p_grooveDarkening"><sg:DisplayName>Groove Darkening</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.46</sg:Default></paramhints>
/// <paramhints name = "p_scrapeBrightening"><sg:DisplayName>Scrape Brightening</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.065</sg:Default></paramhints>
/// <paramhints name = "p_scratchWidth"><sg:DisplayName>Scratch Width</sg:DisplayName><sg:Range>0, 0.012</sg:Range><sg:Default>0.0038</sg:Default></paramhints>
/// <paramhints name = "p_scratchLength"><sg:DisplayName>Scratch Length</sg:DisplayName><sg:Range>0, 2.5</sg:Range><sg:Default>1.32</sg:Default></paramhints>
/// <paramhints name = "p_swipeWidth"><sg:DisplayName>Swipe Band Width</sg:DisplayName><sg:Range>0.04, 0.6</sg:Range><sg:Default>0.17</sg:Default></paramhints>
/// <paramhints name = "p_scratchContinuity"><sg:DisplayName>Scratch Continuity</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.65</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_DirectionalScuffScratches(
    float2 uv, float scale, float resolution, float3 c_steelColor, float3 c_burrColor, float p_grooveDarkening, float p_scrapeBrightening, float p_scratchWidth, float p_scratchLength, float p_swipeWidth, float p_scratchContinuity, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_directional_scuff_scratches_gsp_steelColor = GlslStudies_LinearToSRGB(c_steelColor);
    gs_wear_directional_scuff_scratches_gsp_burrColor = GlslStudies_LinearToSRGB(c_burrColor);
    gs_wear_directional_scuff_scratches_gsp_grooveDarkening = p_grooveDarkening;
    gs_wear_directional_scuff_scratches_gsp_scrapeBrightening = p_scrapeBrightening;
    gs_wear_directional_scuff_scratches_gsp_scratchWidth = p_scratchWidth;
    gs_wear_directional_scuff_scratches_gsp_scratchLength = p_scratchLength;
    gs_wear_directional_scuff_scratches_gsp_swipeWidth = p_swipeWidth;
    gs_wear_directional_scuff_scratches_gsp_scratchContinuity = p_scratchContinuity;
    float4 c;
    gs_wear_directional_scuff_scratches_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
