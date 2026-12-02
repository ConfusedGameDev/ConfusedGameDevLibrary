// GLSL Studies: Shader Graph node for mechanical/08_universal_joint (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/08_universal_joint.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/08_universal_joint.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.universal_joint</sg:ProviderKey>
///     <sg:DisplayName>Universal Joint</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Universal Joint</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, universal, joint, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Universal Joint (glsl-studies mechanical/08_universal_joint). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_yokeColor"><sg:DisplayName>Yoke Colour</sg:DisplayName><sg:Default>0.00854038, 0.0132286, 0.0171759</sg:Default></paramhints>
/// <paramhints name = "p_yokeRoughness"><sg:DisplayName>Yoke Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.32</sg:Default></paramhints>
/// <paramhints name = "c_machinedColor"><sg:DisplayName>Machined Colour</sg:DisplayName><sg:Default>0.477, 0.522522, 0.538236</sg:Default></paramhints>
/// <paramhints name = "c_shaftColor"><sg:DisplayName>Shaft Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "c_sealColor"><sg:DisplayName>Seal Colour</sg:DisplayName><sg:Default>0.00263158, 0.00294118, 0.00317428</sg:Default></paramhints>
/// <paramhints name = "c_fittingColor"><sg:DisplayName>Fitting Colour</sg:DisplayName><sg:Default>0.538236, 0.109646, 0.0126878</sg:Default></paramhints>
/// <paramhints name = "p_jointAngle"><sg:DisplayName>Joint Angle</sg:DisplayName><sg:Range>0, 0.58</sg:Range><sg:Default>0.54</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_UniversalJoint(
    float2 uv, float scale, float resolution, float3 c_yokeColor, float p_yokeRoughness, float3 c_machinedColor, float3 c_shaftColor, float3 c_sealColor, float3 c_fittingColor, float p_jointAngle, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_universal_joint_gsp_yokeColor = GlslStudies_LinearToSRGB(c_yokeColor);
    gs_mechanical_universal_joint_gsp_yokeRoughness = p_yokeRoughness;
    gs_mechanical_universal_joint_gsp_machinedColor = GlslStudies_LinearToSRGB(c_machinedColor);
    gs_mechanical_universal_joint_gsp_shaftColor = GlslStudies_LinearToSRGB(c_shaftColor);
    gs_mechanical_universal_joint_gsp_sealColor = GlslStudies_LinearToSRGB(c_sealColor);
    gs_mechanical_universal_joint_gsp_fittingColor = GlslStudies_LinearToSRGB(c_fittingColor);
    gs_mechanical_universal_joint_gsp_jointAngle = p_jointAngle;
    float4 c;
    gs_mechanical_universal_joint_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
