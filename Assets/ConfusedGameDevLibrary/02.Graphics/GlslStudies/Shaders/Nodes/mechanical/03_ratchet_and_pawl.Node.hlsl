// GLSL Studies: Shader Graph node for mechanical/03_ratchet_and_pawl (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/03_ratchet_and_pawl.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/03_ratchet_and_pawl.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.ratchet_and_pawl</sg:ProviderKey>
///     <sg:DisplayName>Ratchet and Pawl</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Ratchet and Pawl</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, ratchet, pawl, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Ratchet and Pawl (glsl-studies mechanical/03_ratchet_and_pawl). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_wheelColor"><sg:DisplayName>Wheel Colour</sg:DisplayName><sg:Default>0.538236, 0.109646, 0.0126878</sg:Default></paramhints>
/// <paramhints name = "p_wheelRoughness"><sg:DisplayName>Wheel Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.24</sg:Default></paramhints>
/// <paramhints name = "c_plateColor"><sg:DisplayName>Plate Colour</sg:DisplayName><sg:Default>0.00341758, 0.018701, 0.0173891</sg:Default></paramhints>
/// <paramhints name = "c_pawlColor"><sg:DisplayName>Pawl Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "c_hubColor"><sg:DisplayName>Hub Colour</sg:DisplayName><sg:Default>0.00854038, 0.0132286, 0.0171759</sg:Default></paramhints>
/// <paramhints name = "p_toothHeight"><sg:DisplayName>Tooth Height</sg:DisplayName><sg:Range>0.95, 1.09</sg:Range><sg:Default>1.084</sg:Default></paramhints>
/// <paramhints name = "p_windowSize"><sg:DisplayName>Window Size</sg:DisplayName><sg:Range>0.03, 0.24</sg:Range><sg:Default>0.173</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_RatchetAndPawl(
    float2 uv, float scale, float resolution, float3 c_wheelColor, float p_wheelRoughness, float3 c_plateColor, float3 c_pawlColor, float3 c_hubColor, float p_toothHeight, float p_windowSize, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_ratchet_and_pawl_gsp_wheelColor = GlslStudies_LinearToSRGB(c_wheelColor);
    gs_mechanical_ratchet_and_pawl_gsp_wheelRoughness = p_wheelRoughness;
    gs_mechanical_ratchet_and_pawl_gsp_plateColor = GlslStudies_LinearToSRGB(c_plateColor);
    gs_mechanical_ratchet_and_pawl_gsp_pawlColor = GlslStudies_LinearToSRGB(c_pawlColor);
    gs_mechanical_ratchet_and_pawl_gsp_hubColor = GlslStudies_LinearToSRGB(c_hubColor);
    gs_mechanical_ratchet_and_pawl_gsp_toothHeight = p_toothHeight;
    gs_mechanical_ratchet_and_pawl_gsp_windowSize = p_windowSize;
    float4 c;
    gs_mechanical_ratchet_and_pawl_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
