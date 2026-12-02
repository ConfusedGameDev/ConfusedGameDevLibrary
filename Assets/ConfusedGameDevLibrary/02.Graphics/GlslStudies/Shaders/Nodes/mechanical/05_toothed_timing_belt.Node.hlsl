// GLSL Studies: Shader Graph node for mechanical/05_toothed_timing_belt (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/05_toothed_timing_belt.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/05_toothed_timing_belt.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.toothed_timing_belt</sg:ProviderKey>
///     <sg:DisplayName>Toothed Timing Belt</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Toothed Timing Belt</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, toothed, timing, belt, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Toothed Timing Belt (glsl-studies mechanical/05_toothed_timing_belt). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_beltColor"><sg:DisplayName>Belt Colour</sg:DisplayName><sg:Default>0.00263158, 0.00294118, 0.00317428</sg:Default></paramhints>
/// <paramhints name = "p_beltRoughness"><sg:DisplayName>Belt Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.64</sg:Default></paramhints>
/// <paramhints name = "c_cordColor"><sg:DisplayName>Cord Colour</sg:DisplayName><sg:Default>0.638283, 0.380056, 0.132868</sg:Default></paramhints>
/// <paramhints name = "c_drivePulleyColor"><sg:DisplayName>Drive Pulley Colour</sg:DisplayName><sg:Default>0.477, 0.522522, 0.538236</sg:Default></paramhints>
/// <paramhints name = "c_idlerPulleyColor"><sg:DisplayName>Idler Pulley Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "p_beltToothHeight"><sg:DisplayName>Belt Tooth Height</sg:DisplayName><sg:Range>0, 0.07</sg:Range><sg:Default>0.045</sg:Default></paramhints>
/// <paramhints name = "p_beltThickness"><sg:DisplayName>Belt Thickness</sg:DisplayName><sg:Range>0.03, 0.12</sg:Range><sg:Default>0.074</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_ToothedTimingBelt(
    float2 uv, float scale, float resolution, float3 c_beltColor, float p_beltRoughness, float3 c_cordColor, float3 c_drivePulleyColor, float3 c_idlerPulleyColor, float p_beltToothHeight, float p_beltThickness, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_toothed_timing_belt_gsp_beltColor = GlslStudies_LinearToSRGB(c_beltColor);
    gs_mechanical_toothed_timing_belt_gsp_beltRoughness = p_beltRoughness;
    gs_mechanical_toothed_timing_belt_gsp_cordColor = GlslStudies_LinearToSRGB(c_cordColor);
    gs_mechanical_toothed_timing_belt_gsp_drivePulleyColor = GlslStudies_LinearToSRGB(c_drivePulleyColor);
    gs_mechanical_toothed_timing_belt_gsp_idlerPulleyColor = GlslStudies_LinearToSRGB(c_idlerPulleyColor);
    gs_mechanical_toothed_timing_belt_gsp_beltToothHeight = p_beltToothHeight;
    gs_mechanical_toothed_timing_belt_gsp_beltThickness = p_beltThickness;
    float4 c;
    gs_mechanical_toothed_timing_belt_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
