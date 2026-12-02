// GLSL Studies: Shader Graph node for print/04_letterpress_impression_with_ink_squeeze (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/04_letterpress_impression_with_ink_squeeze.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/04_letterpress_impression_with_ink_squeeze.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.letterpress_impression_with_ink_squeeze</sg:ProviderKey>
///     <sg:DisplayName>Letterpress Impression with Ink Squeeze</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Letterpress Impression with Ink Squeeze</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, letterpress, impression, ink, squeeze, print</sg:SearchTerms>
///     <sg:Tooltip>Letterpress Impression with Ink Squeeze (glsl-studies print/04_letterpress_impression_with_ink_squeeze). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.807346, 0.654153, 0.413208</sg:Default></paramhints>
/// <paramhints name = "c_paperShadeColor"><sg:DisplayName>Paper Shade Colour</sg:DisplayName><sg:Default>0.445146, 0.320886, 0.173088</sg:Default></paramhints>
/// <paramhints name = "c_inkEdgeColor"><sg:DisplayName>Ink Squeeze Colour</sg:DisplayName><sg:Default>0.00694126, 0.000851393, 0.00100619</sg:Default></paramhints>
/// <paramhints name = "p_inkSqueeze"><sg:DisplayName>Ink Squeeze</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.81</sg:Default></paramhints>
/// <paramhints name = "p_inkDensity"><sg:DisplayName>Ink Density</sg:DisplayName><sg:Range>0.1, 1.5</sg:Range><sg:Default>0.57</sg:Default></paramhints>
/// <paramhints name = "p_inkSkips"><sg:DisplayName>Ink Skips</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.91</sg:Default></paramhints>
/// <paramhints name = "p_impressionDepth"><sg:DisplayName>Impression Depth</sg:DisplayName><sg:Range>0, 0.04</sg:Range><sg:Default>0.014</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_LetterpressImpressionWithInkSqueeze(
    float2 uv, float scale, float resolution, float3 c_paperColor, float3 c_paperShadeColor, float3 c_inkEdgeColor, float p_inkSqueeze, float p_inkDensity, float p_inkSkips, float p_impressionDepth, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_letterpress_impression_with_ink_squeeze_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_letterpress_impression_with_ink_squeeze_gsp_paperShadeColor = GlslStudies_LinearToSRGB(c_paperShadeColor);
    gs_print_letterpress_impression_with_ink_squeeze_gsp_inkEdgeColor = GlslStudies_LinearToSRGB(c_inkEdgeColor);
    gs_print_letterpress_impression_with_ink_squeeze_gsp_inkSqueeze = p_inkSqueeze;
    gs_print_letterpress_impression_with_ink_squeeze_gsp_inkDensity = p_inkDensity;
    gs_print_letterpress_impression_with_ink_squeeze_gsp_inkSkips = p_inkSkips;
    gs_print_letterpress_impression_with_ink_squeeze_gsp_impressionDepth = p_impressionDepth;
    float4 c;
    gs_print_letterpress_impression_with_ink_squeeze_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
