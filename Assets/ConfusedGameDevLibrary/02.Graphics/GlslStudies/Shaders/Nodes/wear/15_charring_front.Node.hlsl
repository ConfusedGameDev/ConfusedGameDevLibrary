// GLSL Studies: Shader Graph node for wear/15_charring_front (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/15_charring_front.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/15_charring_front.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.charring_front</sg:ProviderKey>
///     <sg:DisplayName>Charring Front</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Charring Front</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, charring, front, wear</sg:SearchTerms>
///     <sg:Tooltip>Charring Front (glsl-studies wear/15_charring_front). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_woodColor"><sg:DisplayName>Wood Colour</sg:DisplayName><sg:Default>0.603827, 0.272771, 0.0835351</sg:Default></paramhints>
/// <paramhints name = "c_woodShadeColor"><sg:DisplayName>Wood Shade Colour</sg:DisplayName><sg:Default>0.214041, 0.0579493, 0.0165453</sg:Default></paramhints>
/// <paramhints name = "c_charColor"><sg:DisplayName>Char Colour</sg:DisplayName><sg:Default>0.00897061, 0.00812243, 0.0075841</sg:Default></paramhints>
/// <paramhints name = "c_ashColor"><sg:DisplayName>Ash Colour</sg:DisplayName><sg:Default>0.0835351, 0.0752351, 0.0605747</sg:Default></paramhints>
/// <paramhints name = "c_emberColor"><sg:DisplayName>Ember Colour</sg:DisplayName><sg:Default>1, 0.0537236, 0.00294118</sg:Default></paramhints>
/// <paramhints name = "p_charSpread"><sg:DisplayName>Char Spread</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.19</sg:Default></paramhints>
/// <paramhints name = "p_emberBandSharpness"><sg:DisplayName>Ember Band Sharpness</sg:DisplayName><sg:Range>1, 30</sg:Range><sg:Default>6.8</sg:Default></paramhints>
/// <paramhints name = "p_grainDensity"><sg:DisplayName>Grain Ring Density</sg:DisplayName><sg:Range>20, 300</sg:Range><sg:Default>119</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_CharringFront(
    float2 uv, float scale, float resolution, float time, float3 c_woodColor, float3 c_woodShadeColor, float3 c_charColor, float3 c_ashColor, float3 c_emberColor, float p_charSpread, float p_emberBandSharpness, float p_grainDensity, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_charring_front_gsp_woodColor = GlslStudies_LinearToSRGB(c_woodColor);
    gs_wear_charring_front_gsp_woodShadeColor = GlslStudies_LinearToSRGB(c_woodShadeColor);
    gs_wear_charring_front_gsp_charColor = GlslStudies_LinearToSRGB(c_charColor);
    gs_wear_charring_front_gsp_ashColor = GlslStudies_LinearToSRGB(c_ashColor);
    gs_wear_charring_front_gsp_emberColor = GlslStudies_LinearToSRGB(c_emberColor);
    gs_wear_charring_front_gsp_charSpread = p_charSpread;
    gs_wear_charring_front_gsp_emberBandSharpness = p_emberBandSharpness;
    gs_wear_charring_front_gsp_grainDensity = p_grainDensity;
    float4 c;
    gs_wear_charring_front_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
