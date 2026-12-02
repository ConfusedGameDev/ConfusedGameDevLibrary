// GLSL Studies: Shader Graph node for animal/09_beetle_wing_cases_opening_along_a_seam (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/09_beetle_wing_cases_opening_along_a_seam.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/09_beetle_wing_cases_opening_along_a_seam.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.beetle_wing_cases_opening_along_a_seam</sg:ProviderKey>
///     <sg:DisplayName>Beetle Wing Cases Opening along a Seam</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Beetle Wing Cases Opening along a Seam</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, beetle, wing, cases, opening, seam, animal</sg:SearchTerms>
///     <sg:Tooltip>Beetle Wing Cases Opening along a Seam (glsl-studies animal/09_beetle_wing_cases_opening_along_a_seam). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "open"><sg:DisplayName>Open</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_wingCaseColor"><sg:DisplayName>Wing Case Colour</sg:DisplayName><sg:Default>0.491905, 0.0376357, 0.00575395</sg:Default></paramhints>
/// <paramhints name = "c_spotColor"><sg:DisplayName>Spot Colour</sg:DisplayName><sg:Default>0.00367142, 0.00333531, 0.00286378</sg:Default></paramhints>
/// <paramhints name = "p_spotEdgeRoughness"><sg:DisplayName>Spot Edge Roughness</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.034</sg:Default></paramhints>
/// <paramhints name = "c_abdomenColor"><sg:DisplayName>Abdomen Colour</sg:DisplayName><sg:Default>0.0549717, 0.0191507, 0.00609654</sg:Default></paramhints>
/// <paramhints name = "c_thoraxMarkingColor"><sg:DisplayName>Thorax Marking Colour</sg:DisplayName><sg:Default>0.692071, 0.620916, 0.367246</sg:Default></paramhints>
/// <paramhints name = "c_hindWingColor"><sg:DisplayName>Hind Wing Colour</sg:DisplayName><sg:Default>0.214041, 0.19953, 0.0777745</sg:Default></paramhints>
/// <paramhints name = "c_wingVeinColor"><sg:DisplayName>Wing Vein Colour</sg:DisplayName><sg:Default>0.0396819, 0.028053, 0.0108164</sg:Default></paramhints>
/// <paramhints name = "c_leafColor"><sg:DisplayName>Leaf Colour</sg:DisplayName><sg:Default>0.106539, 0.15641, 0.0315682</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_BeetleWingCasesOpeningAlongASeam(
    float2 uv, float scale, float resolution, float time, float open, float3 c_wingCaseColor, float3 c_spotColor, float p_spotEdgeRoughness, float3 c_abdomenColor, float3 c_thoraxMarkingColor, float3 c_hindWingColor, float3 c_wingVeinColor, float3 c_leafColor, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_beetle_wing_cases_opening_along_a_seam_gsp_wingCaseColor = GlslStudies_LinearToSRGB(c_wingCaseColor);
    gs_animal_beetle_wing_cases_opening_along_a_seam_gsp_spotColor = GlslStudies_LinearToSRGB(c_spotColor);
    gs_animal_beetle_wing_cases_opening_along_a_seam_gsp_spotEdgeRoughness = p_spotEdgeRoughness;
    gs_animal_beetle_wing_cases_opening_along_a_seam_gsp_abdomenColor = GlslStudies_LinearToSRGB(c_abdomenColor);
    gs_animal_beetle_wing_cases_opening_along_a_seam_gsp_thoraxMarkingColor = GlslStudies_LinearToSRGB(c_thoraxMarkingColor);
    gs_animal_beetle_wing_cases_opening_along_a_seam_gsp_hindWingColor = GlslStudies_LinearToSRGB(c_hindWingColor);
    gs_animal_beetle_wing_cases_opening_along_a_seam_gsp_wingVeinColor = GlslStudies_LinearToSRGB(c_wingVeinColor);
    gs_animal_beetle_wing_cases_opening_along_a_seam_gsp_leafColor = GlslStudies_LinearToSRGB(c_leafColor);
    gs_animal_beetle_wing_cases_opening_along_a_seam_uOpen = clamp(open, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_animal_beetle_wing_cases_opening_along_a_seam_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
