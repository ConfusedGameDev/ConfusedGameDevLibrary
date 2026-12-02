// GLSL Studies: Shader Graph node for print/06_misregistered_colour_separations (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/06_misregistered_colour_separations.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/06_misregistered_colour_separations.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.misregistered_colour_separations</sg:ProviderKey>
///     <sg:DisplayName>Misregistered Colour Separations</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Misregistered Colour Separations</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, misregistered, colour, separations, print</sg:SearchTerms>
///     <sg:Tooltip>Misregistered Colour Separations (glsl-studies print/06_misregistered_colour_separations). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "open"><sg:DisplayName>Open</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.868899, 0.807346, 0.603827</sg:Default></paramhints>
/// <paramhints name = "p_paperRoughness"><sg:DisplayName>Paper Roughness</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.48</sg:Default></paramhints>
/// <paramhints name = "c_boardColor"><sg:DisplayName>Board Colour</sg:DisplayName><sg:Default>0.11537, 0.0669664, 0.0369676</sg:Default></paramhints>
/// <paramhints name = "c_boardShadeColor"><sg:DisplayName>Board Shade Colour</sg:DisplayName><sg:Default>0.0447043, 0.0269347, 0.0163381</sg:Default></paramhints>
/// <paramhints name = "p_misregistration"><sg:DisplayName>Misregistration</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "p_screenRuling"><sg:DisplayName>Screen Ruling</sg:DisplayName><sg:Range>40, 250</sg:Range><sg:Default>114</sg:Default></paramhints>
/// <paramhints name = "p_halftoneAmount"><sg:DisplayName>Halftone Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.66</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_MisregisteredColourSeparations(
    float2 uv, float scale, float resolution, float open, float3 c_paperColor, float p_paperRoughness, float3 c_boardColor, float3 c_boardShadeColor, float p_misregistration, float p_screenRuling, float p_halftoneAmount, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_misregistered_colour_separations_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_misregistered_colour_separations_gsp_paperRoughness = p_paperRoughness;
    gs_print_misregistered_colour_separations_gsp_boardColor = GlslStudies_LinearToSRGB(c_boardColor);
    gs_print_misregistered_colour_separations_gsp_boardShadeColor = GlslStudies_LinearToSRGB(c_boardShadeColor);
    gs_print_misregistered_colour_separations_gsp_misregistration = p_misregistration;
    gs_print_misregistered_colour_separations_gsp_screenRuling = p_screenRuling;
    gs_print_misregistered_colour_separations_gsp_halftoneAmount = p_halftoneAmount;
    gs_print_misregistered_colour_separations_uOpen = clamp(open, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_print_misregistered_colour_separations_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
