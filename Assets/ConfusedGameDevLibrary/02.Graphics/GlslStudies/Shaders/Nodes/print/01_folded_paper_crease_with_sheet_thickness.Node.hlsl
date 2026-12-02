// GLSL Studies: Shader Graph node for print/01_folded_paper_crease_with_sheet_thickness (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/01_folded_paper_crease_with_sheet_thickness.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/01_folded_paper_crease_with_sheet_thickness.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.folded_paper_crease_with_sheet_thickness</sg:ProviderKey>
///     <sg:DisplayName>Folded Paper Crease with Sheet Thickness</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Folded Paper Crease with Sheet Thickness</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, folded, paper, crease, sheet, thickness, print</sg:SearchTerms>
///     <sg:Tooltip>Folded Paper Crease with Sheet Thickness (glsl-studies print/01_folded_paper_crease_with_sheet_thickness). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "open"><sg:DisplayName>Open</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.620916, 0.499458, 0.29347</sg:Default></paramhints>
/// <paramhints name = "c_coatingColor"><sg:DisplayName>Coating Colour</sg:DisplayName><sg:Default>0.00586687, 0.0196066, 0.0488973</sg:Default></paramhints>
/// <paramhints name = "c_edgeColor"><sg:DisplayName>Cut Edge Colour</sg:DisplayName><sg:Default>0.620916, 0.491905, 0.263273</sg:Default></paramhints>
/// <paramhints name = "c_coreColor"><sg:DisplayName>Core Colour</sg:DisplayName><sg:Default>0.178868, 0.122597, 0.061465</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0346841, 0.0283367, 0.021252</sg:Default></paramhints>
/// <paramhints name = "p_crazeStrength"><sg:DisplayName>Crease Crazing</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.42</sg:Default></paramhints>
/// <paramhints name = "p_sheetThickness"><sg:DisplayName>Sheet Thickness</sg:DisplayName><sg:Range>0.004, 0.03</sg:Range><sg:Default>0.0105</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_FoldedPaperCreaseWithSheetThickness(
    float2 uv, float scale, float resolution, float time, float open, float3 c_paperColor, float3 c_coatingColor, float3 c_edgeColor, float3 c_coreColor, float3 c_backgroundColor, float p_crazeStrength, float p_sheetThickness, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_folded_paper_crease_with_sheet_thickness_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_folded_paper_crease_with_sheet_thickness_gsp_coatingColor = GlslStudies_LinearToSRGB(c_coatingColor);
    gs_print_folded_paper_crease_with_sheet_thickness_gsp_edgeColor = GlslStudies_LinearToSRGB(c_edgeColor);
    gs_print_folded_paper_crease_with_sheet_thickness_gsp_coreColor = GlslStudies_LinearToSRGB(c_coreColor);
    gs_print_folded_paper_crease_with_sheet_thickness_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_print_folded_paper_crease_with_sheet_thickness_gsp_crazeStrength = p_crazeStrength;
    gs_print_folded_paper_crease_with_sheet_thickness_gsp_sheetThickness = p_sheetThickness;
    gs_print_folded_paper_crease_with_sheet_thickness_uOpen = clamp(open, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_print_folded_paper_crease_with_sheet_thickness_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
