// GLSL Studies: Shader Graph node for animal/04_ridged_butterfly_wing_scales (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/04_ridged_butterfly_wing_scales.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/04_ridged_butterfly_wing_scales.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.ridged_butterfly_wing_scales</sg:ProviderKey>
///     <sg:DisplayName>Ridged Butterfly Wing Scales</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Ridged Butterfly Wing Scales</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, ridged, butterfly, wing, scales, animal</sg:SearchTerms>
///     <sg:Tooltip>Ridged Butterfly Wing Scales (glsl-studies animal/04_ridged_butterfly_wing_scales). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_iridescentColor"><sg:DisplayName>Iridescent Colour</sg:DisplayName><sg:Default>0.00854038, 0.284647, 0.570482</sg:Default></paramhints>
/// <paramhints name = "c_iridescentShadeColor"><sg:DisplayName>Iridescent Shade Colour</sg:DisplayName><sg:Default>0.0219809, 0.0108164, 0.178868</sg:Default></paramhints>
/// <paramhints name = "c_scaleTipColor"><sg:DisplayName>Scale Tip Colour</sg:DisplayName><sg:Default>0.0889815, 0.0683849, 0.0549717</sg:Default></paramhints>
/// <paramhints name = "p_scaleTipAmount"><sg:DisplayName>Scale Tip Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.34</sg:Default></paramhints>
/// <paramhints name = "c_brownScaleColor"><sg:DisplayName>Brown Scale Colour</sg:DisplayName><sg:Default>0.0414356, 0.0247773, 0.0155248</sg:Default></paramhints>
/// <paramhints name = "p_brownScaleAmount"><sg:DisplayName>Brown Scale Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "p_ridgeCount"><sg:DisplayName>Ridge Count</sg:DisplayName><sg:Range>3, 20</sg:Range><sg:Default>9</sg:Default></paramhints>
/// <paramhints name = "c_membraneColor"><sg:DisplayName>Membrane Colour</sg:DisplayName><sg:Default>0.024515, 0.0132286, 0.00719441</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_RidgedButterflyWingScales(
    float2 uv, float scale, float resolution, float time, float3 c_iridescentColor, float3 c_iridescentShadeColor, float3 c_scaleTipColor, float p_scaleTipAmount, float3 c_brownScaleColor, float p_brownScaleAmount, float p_ridgeCount, float3 c_membraneColor, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_ridged_butterfly_wing_scales_gsp_iridescentColor = GlslStudies_LinearToSRGB(c_iridescentColor);
    gs_animal_ridged_butterfly_wing_scales_gsp_iridescentShadeColor = GlslStudies_LinearToSRGB(c_iridescentShadeColor);
    gs_animal_ridged_butterfly_wing_scales_gsp_scaleTipColor = GlslStudies_LinearToSRGB(c_scaleTipColor);
    gs_animal_ridged_butterfly_wing_scales_gsp_scaleTipAmount = p_scaleTipAmount;
    gs_animal_ridged_butterfly_wing_scales_gsp_brownScaleColor = GlslStudies_LinearToSRGB(c_brownScaleColor);
    gs_animal_ridged_butterfly_wing_scales_gsp_brownScaleAmount = p_brownScaleAmount;
    gs_animal_ridged_butterfly_wing_scales_gsp_ridgeCount = p_ridgeCount;
    gs_animal_ridged_butterfly_wing_scales_gsp_membraneColor = GlslStudies_LinearToSRGB(c_membraneColor);
    float4 c;
    gs_animal_ridged_butterfly_wing_scales_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
