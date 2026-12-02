// GLSL Studies: Shader Graph node for wear/07_hard_water_rings (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/07_hard_water_rings.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/07_hard_water_rings.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.hard_water_rings</sg:ProviderKey>
///     <sg:DisplayName>Hard Water Rings</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Hard Water Rings</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, hard, water, rings, wear</sg:SearchTerms>
///     <sg:Tooltip>Hard Water Rings (glsl-studies wear/07_hard_water_rings). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_surfaceColor"><sg:DisplayName>Surface Colour</sg:DisplayName><sg:Default>0.00333531, 0.0125104, 0.0232278</sg:Default></paramhints>
/// <paramhints name = "c_depositColor"><sg:DisplayName>Deposit Colour</sg:DisplayName><sg:Default>0.890005, 0.827571, 0.587016</sg:Default></paramhints>
/// <paramhints name = "c_depositShadeColor"><sg:DisplayName>Deposit Shade Colour</sg:DisplayName><sg:Default>0.447988, 0.462361, 0.403763</sg:Default></paramhints>
/// <paramhints name = "p_ringWidth"><sg:DisplayName>Ring Width</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.058</sg:Default></paramhints>
/// <paramhints name = "p_terraceStrength"><sg:DisplayName>Inner Ring Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "p_centreVeil"><sg:DisplayName>Centre Veil</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.056</sg:Default></paramhints>
/// <paramhints name = "p_satelliteSize"><sg:DisplayName>Satellite Drop Size</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.139</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_HardWaterRings(
    float2 uv, float scale, float resolution, float3 c_surfaceColor, float3 c_depositColor, float3 c_depositShadeColor, float p_ringWidth, float p_terraceStrength, float p_centreVeil, float p_satelliteSize, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_hard_water_rings_gsp_surfaceColor = GlslStudies_LinearToSRGB(c_surfaceColor);
    gs_wear_hard_water_rings_gsp_depositColor = GlslStudies_LinearToSRGB(c_depositColor);
    gs_wear_hard_water_rings_gsp_depositShadeColor = GlslStudies_LinearToSRGB(c_depositShadeColor);
    gs_wear_hard_water_rings_gsp_ringWidth = p_ringWidth;
    gs_wear_hard_water_rings_gsp_terraceStrength = p_terraceStrength;
    gs_wear_hard_water_rings_gsp_centreVeil = p_centreVeil;
    gs_wear_hard_water_rings_gsp_satelliteSize = p_satelliteSize;
    float4 c;
    gs_wear_hard_water_rings_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
