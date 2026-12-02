// GLSL Studies: Shader Graph node for print/09_graphite_catching_on_paper_tooth (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/09_graphite_catching_on_paper_tooth.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/09_graphite_catching_on_paper_tooth.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.graphite_catching_on_paper_tooth</sg:ProviderKey>
///     <sg:DisplayName>Graphite Catching on Paper Tooth</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Graphite Catching on Paper Tooth</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, graphite, catching, paper, tooth, print</sg:SearchTerms>
///     <sg:Tooltip>Graphite Catching on Paper Tooth (glsl-studies print/09_graphite_catching_on_paper_tooth). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.858457, 0.807346, 0.686578</sg:Default></paramhints>
/// <paramhints name = "p_paperRoughness"><sg:DisplayName>Paper Roughness</sg:DisplayName><sg:Range>0, 2.5</sg:Range><sg:Default>0.86</sg:Default></paramhints>
/// <paramhints name = "c_graphiteColor"><sg:DisplayName>Graphite Colour</sg:DisplayName><sg:Default>0.0139702, 0.0149306, 0.0151271</sg:Default></paramhints>
/// <paramhints name = "c_pencilColor"><sg:DisplayName>Pencil Colour</sg:DisplayName><sg:Default>0.0134117, 0.0450764, 0.0450764</sg:Default></paramhints>
/// <paramhints name = "c_woodColor"><sg:DisplayName>Wood Colour</sg:DisplayName><sg:Default>0.367246, 0.154872, 0.056662</sg:Default></paramhints>
/// <paramhints name = "p_shadingDensity"><sg:DisplayName>Shading Density</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.74</sg:Default></paramhints>
/// <paramhints name = "p_hatchingStrength"><sg:DisplayName>Hatching Strength</sg:DisplayName><sg:Range>0, 6</sg:Range><sg:Default>2.6</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_GraphiteCatchingOnPaperTooth(
    float2 uv, float scale, float resolution, float3 c_paperColor, float p_paperRoughness, float3 c_graphiteColor, float3 c_pencilColor, float3 c_woodColor, float p_shadingDensity, float p_hatchingStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_graphite_catching_on_paper_tooth_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_graphite_catching_on_paper_tooth_gsp_paperRoughness = p_paperRoughness;
    gs_print_graphite_catching_on_paper_tooth_gsp_graphiteColor = GlslStudies_LinearToSRGB(c_graphiteColor);
    gs_print_graphite_catching_on_paper_tooth_gsp_pencilColor = GlslStudies_LinearToSRGB(c_pencilColor);
    gs_print_graphite_catching_on_paper_tooth_gsp_woodColor = GlslStudies_LinearToSRGB(c_woodColor);
    gs_print_graphite_catching_on_paper_tooth_gsp_shadingDensity = p_shadingDensity;
    gs_print_graphite_catching_on_paper_tooth_gsp_hatchingStrength = p_hatchingStrength;
    float4 c;
    gs_print_graphite_catching_on_paper_tooth_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
