// GLSL Studies: Shader Graph node for animal/10_suction_cup_with_a_deformable_sealing_rim (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/10_suction_cup_with_a_deformable_sealing_rim.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/10_suction_cup_with_a_deformable_sealing_rim.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.suction_cup_with_a_deformable_sealing_rim</sg:ProviderKey>
///     <sg:DisplayName>Suction Cup with a Deformable Sealing Rim</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Suction Cup with a Deformable Sealing Rim</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, suction, cup, deformable, sealing, rim, animal</sg:SearchTerms>
///     <sg:Tooltip>Suction Cup with a Deformable Sealing Rim (glsl-studies animal/10_suction_cup_with_a_deformable_sealing_rim). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "open"><sg:DisplayName>Open</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_armColor"><sg:DisplayName>Arm Colour</sg:DisplayName><sg:Default>0.655931, 0.223414, 0.113443</sg:Default></paramhints>
/// <paramhints name = "c_armShadeColor"><sg:DisplayName>Arm Shade Colour</sg:DisplayName><sg:Default>0.223414, 0.0309655, 0.0189251</sg:Default></paramhints>
/// <paramhints name = "c_spotColor"><sg:DisplayName>Spot Colour</sg:DisplayName><sg:Default>0.106539, 0.0106548, 0.00719441</sg:Default></paramhints>
/// <paramhints name = "p_spotStrength"><sg:DisplayName>Spot Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "p_spotDensity"><sg:DisplayName>Spot Density</sg:DisplayName><sg:Range>20, 150</sg:Range><sg:Default>70</sg:Default></paramhints>
/// <paramhints name = "c_liningColor"><sg:DisplayName>Cup Lining Colour</sg:DisplayName><sg:Default>0.655931, 0.284647, 0.178868</sg:Default></paramhints>
/// <paramhints name = "c_rimColor"><sg:DisplayName>Rim Colour</sg:DisplayName><sg:Default>0.748414, 0.546195, 0.387865</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0173891, 0.0592535, 0.0537236</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_SuctionCupWithADeformableSealingRim(
    float2 uv, float scale, float resolution, float time, float open, float3 c_armColor, float3 c_armShadeColor, float3 c_spotColor, float p_spotStrength, float p_spotDensity, float3 c_liningColor, float3 c_rimColor, float3 c_backgroundColor, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_suction_cup_with_a_deformable_sealing_rim_gsp_armColor = GlslStudies_LinearToSRGB(c_armColor);
    gs_animal_suction_cup_with_a_deformable_sealing_rim_gsp_armShadeColor = GlslStudies_LinearToSRGB(c_armShadeColor);
    gs_animal_suction_cup_with_a_deformable_sealing_rim_gsp_spotColor = GlslStudies_LinearToSRGB(c_spotColor);
    gs_animal_suction_cup_with_a_deformable_sealing_rim_gsp_spotStrength = p_spotStrength;
    gs_animal_suction_cup_with_a_deformable_sealing_rim_gsp_spotDensity = p_spotDensity;
    gs_animal_suction_cup_with_a_deformable_sealing_rim_gsp_liningColor = GlslStudies_LinearToSRGB(c_liningColor);
    gs_animal_suction_cup_with_a_deformable_sealing_rim_gsp_rimColor = GlslStudies_LinearToSRGB(c_rimColor);
    gs_animal_suction_cup_with_a_deformable_sealing_rim_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_animal_suction_cup_with_a_deformable_sealing_rim_uOpen = clamp(open, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_animal_suction_cup_with_a_deformable_sealing_rim_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
