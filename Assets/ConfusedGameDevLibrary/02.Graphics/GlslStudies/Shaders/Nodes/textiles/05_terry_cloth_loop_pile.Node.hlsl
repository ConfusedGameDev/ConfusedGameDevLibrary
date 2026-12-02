// GLSL Studies: Shader Graph node for textiles/05_terry_cloth_loop_pile (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/05_terry_cloth_loop_pile.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/05_terry_cloth_loop_pile.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.terry_cloth_loop_pile</sg:ProviderKey>
///     <sg:DisplayName>Terry Cloth Loop Pile</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Terry Cloth Loop Pile</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, terry, cloth, loop, pile, textiles</sg:SearchTerms>
///     <sg:Tooltip>Terry Cloth Loop Pile (glsl-studies textiles/05_terry_cloth_loop_pile). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_loopColor"><sg:DisplayName>Loop Colour</sg:DisplayName><sg:Default>0.638283, 0.710566, 0.477</sg:Default></paramhints>
/// <paramhints name = "c_loopShadeColor"><sg:DisplayName>Loop Shade Colour</sg:DisplayName><sg:Default>0.204902, 0.406448, 0.318547</sg:Default></paramhints>
/// <paramhints name = "c_stripeColor"><sg:DisplayName>Stripe Colour</sg:DisplayName><sg:Default>0.0592535, 0.154872, 0.147319</sg:Default></paramhints>
/// <paramhints name = "c_groundColor"><sg:DisplayName>Ground Weave Colour</sg:DisplayName><sg:Default>0.162647, 0.242867, 0.195994</sg:Default></paramhints>
/// <paramhints name = "p_loopThickness"><sg:DisplayName>Loop Thickness</sg:DisplayName><sg:Range>0.07, 0.2</sg:Range><sg:Default>0.132</sg:Default></paramhints>
/// <paramhints name = "p_loopHeight"><sg:DisplayName>Loop Height</sg:DisplayName><sg:Range>0.25, 0.9</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "p_loopDisorder"><sg:DisplayName>Loop Disorder</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.51</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_TerryClothLoopPile(
    float2 uv, float scale, float resolution, float3 c_loopColor, float3 c_loopShadeColor, float3 c_stripeColor, float3 c_groundColor, float p_loopThickness, float p_loopHeight, float p_loopDisorder, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_terry_cloth_loop_pile_gsp_loopColor = GlslStudies_LinearToSRGB(c_loopColor);
    gs_textiles_terry_cloth_loop_pile_gsp_loopShadeColor = GlslStudies_LinearToSRGB(c_loopShadeColor);
    gs_textiles_terry_cloth_loop_pile_gsp_stripeColor = GlslStudies_LinearToSRGB(c_stripeColor);
    gs_textiles_terry_cloth_loop_pile_gsp_groundColor = GlslStudies_LinearToSRGB(c_groundColor);
    gs_textiles_terry_cloth_loop_pile_gsp_loopThickness = p_loopThickness;
    gs_textiles_terry_cloth_loop_pile_gsp_loopHeight = p_loopHeight;
    gs_textiles_terry_cloth_loop_pile_gsp_loopDisorder = p_loopDisorder;
    float4 c;
    gs_textiles_terry_cloth_loop_pile_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
