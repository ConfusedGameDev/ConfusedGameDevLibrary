// GLSL Studies: Shader Graph node for animal/12_snake_scales (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/12_snake_scales.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/12_snake_scales.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.snake_scales</sg:ProviderKey>
///     <sg:DisplayName>Snake Scales</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Snake Scales</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, snake, scales, animal</sg:SearchTerms>
///     <sg:Tooltip>Snake Scales (glsl-studies animal/12_snake_scales). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_bodyColor"><sg:DisplayName>Body Colour</sg:DisplayName><sg:Default>0.233022, 0.178868, 0.0637238</sg:Default></paramhints>
/// <paramhints name = "c_bodyShadeColor"><sg:DisplayName>Body Shade Colour</sg:DisplayName><sg:Default>0.020774, 0.0250413, 0.0116454</sg:Default></paramhints>
/// <paramhints name = "c_blotchColor"><sg:DisplayName>Blotch Colour</sg:DisplayName><sg:Default>0.0227243, 0.0263855, 0.0180381</sg:Default></paramhints>
/// <paramhints name = "p_blotchAmount"><sg:DisplayName>Blotch Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.89</sg:Default></paramhints>
/// <paramhints name = "c_sideStripeColor"><sg:DisplayName>Side Stripe Colour</sg:DisplayName><sg:Default>0.603827, 0.43388, 0.187317</sg:Default></paramhints>
/// <paramhints name = "c_bellyColor"><sg:DisplayName>Belly Colour</sg:DisplayName><sg:Default>0.587016, 0.459466, 0.247879</sg:Default></paramhints>
/// <paramhints name = "p_scaleDensity"><sg:DisplayName>Scale Density</sg:DisplayName><sg:Range>2, 12</sg:Range><sg:Default>5.1</sg:Default></paramhints>
/// <paramhints name = "p_keelHeight"><sg:DisplayName>Keel Height</sg:DisplayName><sg:Range>0, 0.015</sg:Range><sg:Default>0.0055</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_SnakeScales(
    float2 uv, float scale, float resolution, float3 c_bodyColor, float3 c_bodyShadeColor, float3 c_blotchColor, float p_blotchAmount, float3 c_sideStripeColor, float3 c_bellyColor, float p_scaleDensity, float p_keelHeight, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_snake_scales_gsp_bodyColor = GlslStudies_LinearToSRGB(c_bodyColor);
    gs_animal_snake_scales_gsp_bodyShadeColor = GlslStudies_LinearToSRGB(c_bodyShadeColor);
    gs_animal_snake_scales_gsp_blotchColor = GlslStudies_LinearToSRGB(c_blotchColor);
    gs_animal_snake_scales_gsp_blotchAmount = p_blotchAmount;
    gs_animal_snake_scales_gsp_sideStripeColor = GlslStudies_LinearToSRGB(c_sideStripeColor);
    gs_animal_snake_scales_gsp_bellyColor = GlslStudies_LinearToSRGB(c_bellyColor);
    gs_animal_snake_scales_gsp_scaleDensity = p_scaleDensity;
    gs_animal_snake_scales_gsp_keelHeight = p_keelHeight;
    float4 c;
    gs_animal_snake_scales_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
