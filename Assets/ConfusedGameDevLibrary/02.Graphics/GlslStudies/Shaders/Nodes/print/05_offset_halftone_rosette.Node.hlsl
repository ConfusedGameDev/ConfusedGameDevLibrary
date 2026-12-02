// GLSL Studies: Shader Graph node for print/05_offset_halftone_rosette (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/05_offset_halftone_rosette.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/05_offset_halftone_rosette.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.offset_halftone_rosette</sg:ProviderKey>
///     <sg:DisplayName>Offset Halftone Rosette</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Offset Halftone Rosette</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, offset, halftone, rosette, print</sg:SearchTerms>
///     <sg:Tooltip>Offset Halftone Rosette (glsl-studies print/05_offset_halftone_rosette). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "open"><sg:DisplayName>Open</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.807346, 0.670251, 0.43388</sg:Default></paramhints>
/// <paramhints name = "p_screenRuling"><sg:DisplayName>Screen Ruling</sg:DisplayName><sg:Range>10, 80</sg:Range><sg:Default>34</sg:Default></paramhints>
/// <paramhints name = "p_inkDensity"><sg:DisplayName>Ink Density</sg:DisplayName><sg:Range>0.2, 2</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "p_dotRoughness"><sg:DisplayName>Dot Edge Roughness</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.085</sg:Default></paramhints>
/// <paramhints name = "p_inkGloss"><sg:DisplayName>Ink Gloss</sg:DisplayName><sg:Range>0, 0.08</sg:Range><sg:Default>0.012</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_OffsetHalftoneRosette(
    float2 uv, float scale, float resolution, float open, float3 c_paperColor, float p_screenRuling, float p_inkDensity, float p_dotRoughness, float p_inkGloss, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_offset_halftone_rosette_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_offset_halftone_rosette_gsp_screenRuling = p_screenRuling;
    gs_print_offset_halftone_rosette_gsp_inkDensity = p_inkDensity;
    gs_print_offset_halftone_rosette_gsp_dotRoughness = p_dotRoughness;
    gs_print_offset_halftone_rosette_gsp_inkGloss = p_inkGloss;
    gs_print_offset_halftone_rosette_uOpen = clamp(open, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_print_offset_halftone_rosette_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
