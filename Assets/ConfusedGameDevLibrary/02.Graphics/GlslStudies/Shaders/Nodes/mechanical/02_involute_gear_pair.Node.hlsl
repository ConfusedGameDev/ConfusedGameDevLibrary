// GLSL Studies: Shader Graph node for mechanical/02_involute_gear_pair (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/02_involute_gear_pair.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/02_involute_gear_pair.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.involute_gear_pair</sg:ProviderKey>
///     <sg:DisplayName>Involute Gear Pair</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Involute Gear Pair</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, involute, gear, pair, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Involute Gear Pair (glsl-studies mechanical/02_involute_gear_pair). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_wheelColor"><sg:DisplayName>Wheel Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "p_wheelRoughness"><sg:DisplayName>Wheel Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "c_pinionColor"><sg:DisplayName>Pinion Colour</sg:DisplayName><sg:Default>0.538236, 0.109646, 0.0126878</sg:Default></paramhints>
/// <paramhints name = "p_pinionRoughness"><sg:DisplayName>Pinion Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.24</sg:Default></paramhints>
/// <paramhints name = "p_toothThickness"><sg:DisplayName>Tooth Thickness</sg:DisplayName><sg:Range>1, 1.9</sg:Range><sg:Default>1.535</sg:Default></paramhints>
/// <paramhints name = "p_pocketRadius"><sg:DisplayName>Pocket Radius</sg:DisplayName><sg:Range>0.45, 0.85</sg:Range><sg:Default>0.74</sg:Default></paramhints>
/// <paramhints name = "p_windowSize"><sg:DisplayName>Window Size</sg:DisplayName><sg:Range>0.02, 0.14</sg:Range><sg:Default>0.095</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_InvoluteGearPair(
    float2 uv, float scale, float resolution, float3 c_wheelColor, float p_wheelRoughness, float3 c_pinionColor, float p_pinionRoughness, float p_toothThickness, float p_pocketRadius, float p_windowSize, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_involute_gear_pair_gsp_wheelColor = GlslStudies_LinearToSRGB(c_wheelColor);
    gs_mechanical_involute_gear_pair_gsp_wheelRoughness = p_wheelRoughness;
    gs_mechanical_involute_gear_pair_gsp_pinionColor = GlslStudies_LinearToSRGB(c_pinionColor);
    gs_mechanical_involute_gear_pair_gsp_pinionRoughness = p_pinionRoughness;
    gs_mechanical_involute_gear_pair_gsp_toothThickness = p_toothThickness;
    gs_mechanical_involute_gear_pair_gsp_pocketRadius = p_pocketRadius;
    gs_mechanical_involute_gear_pair_gsp_windowSize = p_windowSize;
    float4 c;
    gs_mechanical_involute_gear_pair_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
