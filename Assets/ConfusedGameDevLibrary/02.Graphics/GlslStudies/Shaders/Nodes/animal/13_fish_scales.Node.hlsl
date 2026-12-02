// GLSL Studies: Shader Graph node for animal/13_fish_scales (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/13_fish_scales.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/13_fish_scales.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.fish_scales</sg:ProviderKey>
///     <sg:DisplayName>Fish Scales</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Fish Scales</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, fish, scales, animal</sg:SearchTerms>
///     <sg:Tooltip>Fish Scales (glsl-studies animal/13_fish_scales). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_backColor"><sg:DisplayName>Back Colour</sg:DisplayName><sg:Default>0.0134117, 0.0447043, 0.032485</sg:Default></paramhints>
/// <paramhints name = "c_bellyColor"><sg:DisplayName>Belly Colour</sg:DisplayName><sg:Default>0.420033, 0.462361, 0.380056</sg:Default></paramhints>
/// <paramhints name = "c_lateralStripeColor"><sg:DisplayName>Lateral Stripe Colour</sg:DisplayName><sg:Default>0.010336, 0.019837, 0.0178202</sg:Default></paramhints>
/// <paramhints name = "c_iridescenceCoolColor"><sg:DisplayName>Iridescence Cool Colour</sg:DisplayName><sg:Default>0.139985, 0.638283, 0.710566</sg:Default></paramhints>
/// <paramhints name = "c_iridescenceWarmColor"><sg:DisplayName>Iridescence Warm Colour</sg:DisplayName><sg:Default>0.955105, 0.462361, 0.125967</sg:Default></paramhints>
/// <paramhints name = "p_scaleRows"><sg:DisplayName>Scale Rows</sg:DisplayName><sg:Range>2, 12</sg:Range><sg:Default>5.25</sg:Default></paramhints>
/// <paramhints name = "c_finColor"><sg:DisplayName>Fin Colour</sg:DisplayName><sg:Default>0.0835351, 0.0683849, 0.0356523</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0889815, 0.139985, 0.0987044</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_FishScales(
    float2 uv, float scale, float resolution, float time, float3 c_backColor, float3 c_bellyColor, float3 c_lateralStripeColor, float3 c_iridescenceCoolColor, float3 c_iridescenceWarmColor, float p_scaleRows, float3 c_finColor, float3 c_backgroundColor, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_fish_scales_gsp_backColor = GlslStudies_LinearToSRGB(c_backColor);
    gs_animal_fish_scales_gsp_bellyColor = GlslStudies_LinearToSRGB(c_bellyColor);
    gs_animal_fish_scales_gsp_lateralStripeColor = GlslStudies_LinearToSRGB(c_lateralStripeColor);
    gs_animal_fish_scales_gsp_iridescenceCoolColor = GlslStudies_LinearToSRGB(c_iridescenceCoolColor);
    gs_animal_fish_scales_gsp_iridescenceWarmColor = GlslStudies_LinearToSRGB(c_iridescenceWarmColor);
    gs_animal_fish_scales_gsp_scaleRows = p_scaleRows;
    gs_animal_fish_scales_gsp_finColor = GlslStudies_LinearToSRGB(c_finColor);
    gs_animal_fish_scales_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_animal_fish_scales_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
