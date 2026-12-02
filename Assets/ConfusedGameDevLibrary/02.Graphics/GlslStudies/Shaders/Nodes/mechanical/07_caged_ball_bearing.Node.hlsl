// GLSL Studies: Shader Graph node for mechanical/07_caged_ball_bearing (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/07_caged_ball_bearing.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/07_caged_ball_bearing.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.caged_ball_bearing</sg:ProviderKey>
///     <sg:DisplayName>Caged Ball Bearing</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Caged Ball Bearing</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, caged, ball, bearing, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Caged Ball Bearing (glsl-studies mechanical/07_caged_ball_bearing). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_raceColor"><sg:DisplayName>Race Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "p_raceRoughness"><sg:DisplayName>Race Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "c_ballColor"><sg:DisplayName>Ball Colour</sg:DisplayName><sg:Default>0.43388, 0.491905, 0.538236</sg:Default></paramhints>
/// <paramhints name = "p_ballRoughness"><sg:DisplayName>Ball Roughness</sg:DisplayName><sg:Range>0.01, 0.8</sg:Range><sg:Default>0.065</sg:Default></paramhints>
/// <paramhints name = "c_cageColor"><sg:DisplayName>Cage Colour</sg:DisplayName><sg:Default>0.538236, 0.109646, 0.0126878</sg:Default></paramhints>
/// <paramhints name = "c_cutFaceColor"><sg:DisplayName>Cut Face Colour</sg:DisplayName><sg:Default>0.477, 0.522522, 0.538236</sg:Default></paramhints>
/// <paramhints name = "p_cageWindowLength"><sg:DisplayName>Cage Window Length</sg:DisplayName><sg:Range>0.12, 0.26</sg:Range><sg:Default>0.21</sg:Default></paramhints>
/// <paramhints name = "p_cutawayAngle"><sg:DisplayName>Cutaway Angle</sg:DisplayName><sg:Range>-0.5, 1.5</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_CagedBallBearing(
    float2 uv, float scale, float resolution, float3 c_raceColor, float p_raceRoughness, float3 c_ballColor, float p_ballRoughness, float3 c_cageColor, float3 c_cutFaceColor, float p_cageWindowLength, float p_cutawayAngle, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_caged_ball_bearing_gsp_raceColor = GlslStudies_LinearToSRGB(c_raceColor);
    gs_mechanical_caged_ball_bearing_gsp_raceRoughness = p_raceRoughness;
    gs_mechanical_caged_ball_bearing_gsp_ballColor = GlslStudies_LinearToSRGB(c_ballColor);
    gs_mechanical_caged_ball_bearing_gsp_ballRoughness = p_ballRoughness;
    gs_mechanical_caged_ball_bearing_gsp_cageColor = GlslStudies_LinearToSRGB(c_cageColor);
    gs_mechanical_caged_ball_bearing_gsp_cutFaceColor = GlslStudies_LinearToSRGB(c_cutFaceColor);
    gs_mechanical_caged_ball_bearing_gsp_cageWindowLength = p_cageWindowLength;
    gs_mechanical_caged_ball_bearing_gsp_cutawayAngle = p_cutawayAngle;
    float4 c;
    gs_mechanical_caged_ball_bearing_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
