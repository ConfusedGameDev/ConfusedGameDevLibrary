// GLSL Studies: Shader Graph node for wear/03_fretting_marks_around_a_joint (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/03_fretting_marks_around_a_joint.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/03_fretting_marks_around_a_joint.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.fretting_marks_around_a_joint</sg:ProviderKey>
///     <sg:DisplayName>Fretting Marks around a Joint</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Fretting Marks around a Joint</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, fretting, marks, joint, wear</sg:SearchTerms>
///     <sg:Tooltip>Fretting Marks around a Joint (glsl-studies wear/03_fretting_marks_around_a_joint). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_metalColor"><sg:DisplayName>Metal Colour</sg:DisplayName><sg:Default>0.154872, 0.187317, 0.195994</sg:Default></paramhints>
/// <paramhints name = "c_compactedColor"><sg:DisplayName>Compacted Wear Colour</sg:DisplayName><sg:Default>0.0272118, 0.0182575, 0.0135964</sg:Default></paramhints>
/// <paramhints name = "c_oxideColor"><sg:DisplayName>Oxide Colour</sg:DisplayName><sg:Default>0.0549717, 0.0108164, 0.00421125</sg:Default></paramhints>
/// <paramhints name = "c_oxideHighlightColor"><sg:DisplayName>Oxide Highlight Colour</sg:DisplayName><sg:Default>0.367246, 0.0632682, 0.0109793</sg:Default></paramhints>
/// <paramhints name = "c_washerColor"><sg:DisplayName>Washer Colour</sg:DisplayName><sg:Default>0.195994, 0.223414, 0.233022</sg:Default></paramhints>
/// <paramhints name = "p_frettingPressure"><sg:DisplayName>Fretting Pressure</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "p_oxideThreshold"><sg:DisplayName>Oxide Threshold</sg:DisplayName><sg:Range>0, 0.7</sg:Range><sg:Default>0.19</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_FrettingMarksAroundAJoint(
    float2 uv, float scale, float resolution, float3 c_metalColor, float3 c_compactedColor, float3 c_oxideColor, float3 c_oxideHighlightColor, float3 c_washerColor, float p_frettingPressure, float p_oxideThreshold, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_fretting_marks_around_a_joint_gsp_metalColor = GlslStudies_LinearToSRGB(c_metalColor);
    gs_wear_fretting_marks_around_a_joint_gsp_compactedColor = GlslStudies_LinearToSRGB(c_compactedColor);
    gs_wear_fretting_marks_around_a_joint_gsp_oxideColor = GlslStudies_LinearToSRGB(c_oxideColor);
    gs_wear_fretting_marks_around_a_joint_gsp_oxideHighlightColor = GlslStudies_LinearToSRGB(c_oxideHighlightColor);
    gs_wear_fretting_marks_around_a_joint_gsp_washerColor = GlslStudies_LinearToSRGB(c_washerColor);
    gs_wear_fretting_marks_around_a_joint_gsp_frettingPressure = p_frettingPressure;
    gs_wear_fretting_marks_around_a_joint_gsp_oxideThreshold = p_oxideThreshold;
    float4 c;
    gs_wear_fretting_marks_around_a_joint_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
