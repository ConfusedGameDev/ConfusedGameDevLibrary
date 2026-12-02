// GLSL Studies: Shader Graph node for mechanical/10_cam_and_follower (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/10_cam_and_follower.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/10_cam_and_follower.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.cam_and_follower</sg:ProviderKey>
///     <sg:DisplayName>Cam and Follower</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Cam and Follower</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, cam, follower, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Cam and Follower (glsl-studies mechanical/10_cam_and_follower). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_camColor"><sg:DisplayName>Cam Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "p_camRoughness"><sg:DisplayName>Cam Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "c_polishedColor"><sg:DisplayName>Roller And Track Colour</sg:DisplayName><sg:Default>0.43388, 0.491905, 0.538236</sg:Default></paramhints>
/// <paramhints name = "c_baseColor"><sg:DisplayName>Base Colour</sg:DisplayName><sg:Default>0.00341758, 0.018701, 0.0173891</sg:Default></paramhints>
/// <paramhints name = "p_baseRoughness"><sg:DisplayName>Base Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "c_hubColor"><sg:DisplayName>Hub Colour</sg:DisplayName><sg:Default>0.00854038, 0.0132286, 0.0171759</sg:Default></paramhints>
/// <paramhints name = "p_holeSize"><sg:DisplayName>Lightening Hole Size</sg:DisplayName><sg:Range>0.02, 0.2</sg:Range><sg:Default>0.112</sg:Default></paramhints>
/// <paramhints name = "p_springPitch"><sg:DisplayName>Spring Pitch</sg:DisplayName><sg:Range>0.04, 0.12</sg:Range><sg:Default>0.068</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_CamAndFollower(
    float2 uv, float scale, float resolution, float3 c_camColor, float p_camRoughness, float3 c_polishedColor, float3 c_baseColor, float p_baseRoughness, float3 c_hubColor, float p_holeSize, float p_springPitch, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_cam_and_follower_gsp_camColor = GlslStudies_LinearToSRGB(c_camColor);
    gs_mechanical_cam_and_follower_gsp_camRoughness = p_camRoughness;
    gs_mechanical_cam_and_follower_gsp_polishedColor = GlslStudies_LinearToSRGB(c_polishedColor);
    gs_mechanical_cam_and_follower_gsp_baseColor = GlslStudies_LinearToSRGB(c_baseColor);
    gs_mechanical_cam_and_follower_gsp_baseRoughness = p_baseRoughness;
    gs_mechanical_cam_and_follower_gsp_hubColor = GlslStudies_LinearToSRGB(c_hubColor);
    gs_mechanical_cam_and_follower_gsp_holeSize = p_holeSize;
    gs_mechanical_cam_and_follower_gsp_springPitch = p_springPitch;
    float4 c;
    gs_mechanical_cam_and_follower_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
