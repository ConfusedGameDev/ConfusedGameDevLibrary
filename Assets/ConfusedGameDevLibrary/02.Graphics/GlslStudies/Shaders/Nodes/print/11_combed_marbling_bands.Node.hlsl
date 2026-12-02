// GLSL Studies: Shader Graph node for print/11_combed_marbling_bands (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/11_combed_marbling_bands.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/11_combed_marbling_bands.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.combed_marbling_bands</sg:ProviderKey>
///     <sg:DisplayName>Combed Marbling Bands</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Combed Marbling Bands</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, combed, marbling, bands, print</sg:SearchTerms>
///     <sg:Tooltip>Combed Marbling Bands (glsl-studies print/11_combed_marbling_bands). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "open"><sg:DisplayName>Open</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_inkColor"><sg:DisplayName>Ink Colour</sg:DisplayName><sg:Default>0.00333531, 0.0196066, 0.0331048</sg:Default></paramhints>
/// <paramhints name = "c_jadeColor"><sg:DisplayName>Jade Colour</sg:DisplayName><sg:Default>0.0189251, 0.169027, 0.132868</sg:Default></paramhints>
/// <paramhints name = "c_ivoryColor"><sg:DisplayName>Ivory Colour</sg:DisplayName><sg:Default>0.797343, 0.587016, 0.284647</sg:Default></paramhints>
/// <paramhints name = "c_redColor"><sg:DisplayName>Red Colour</sg:DisplayName><sg:Default>0.2957, 0.025574, 0.0114768</sg:Default></paramhints>
/// <paramhints name = "c_clothColor"><sg:DisplayName>Spine Cloth Colour</sg:DisplayName><sg:Default>0.0224749, 0.0294883, 0.0237378</sg:Default></paramhints>
/// <paramhints name = "p_combDensity"><sg:DisplayName>Comb Density</sg:DisplayName><sg:Range>2, 15</sg:Range><sg:Default>6.7</sg:Default></paramhints>
/// <paramhints name = "p_combPull"><sg:DisplayName>Comb Pull</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.39</sg:Default></paramhints>
/// <paramhints name = "p_veinStrength"><sg:DisplayName>Vein Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.66</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_CombedMarblingBands(
    float2 uv, float scale, float resolution, float open, float3 c_inkColor, float3 c_jadeColor, float3 c_ivoryColor, float3 c_redColor, float3 c_clothColor, float p_combDensity, float p_combPull, float p_veinStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_combed_marbling_bands_gsp_inkColor = GlslStudies_LinearToSRGB(c_inkColor);
    gs_print_combed_marbling_bands_gsp_jadeColor = GlslStudies_LinearToSRGB(c_jadeColor);
    gs_print_combed_marbling_bands_gsp_ivoryColor = GlslStudies_LinearToSRGB(c_ivoryColor);
    gs_print_combed_marbling_bands_gsp_redColor = GlslStudies_LinearToSRGB(c_redColor);
    gs_print_combed_marbling_bands_gsp_clothColor = GlslStudies_LinearToSRGB(c_clothColor);
    gs_print_combed_marbling_bands_gsp_combDensity = p_combDensity;
    gs_print_combed_marbling_bands_gsp_combPull = p_combPull;
    gs_print_combed_marbling_bands_gsp_veinStrength = p_veinStrength;
    gs_print_combed_marbling_bands_uOpen = clamp(open, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_print_combed_marbling_bands_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
