// GLSL Studies: Shader Graph node for print/02_corrugated_cardboard_cutaway (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/02_corrugated_cardboard_cutaway.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/02_corrugated_cardboard_cutaway.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.corrugated_cardboard_cutaway</sg:ProviderKey>
///     <sg:DisplayName>Corrugated Cardboard Cutaway</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Corrugated Cardboard Cutaway</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, corrugated, cardboard, cutaway, print</sg:SearchTerms>
///     <sg:Tooltip>Corrugated Cardboard Cutaway (glsl-studies print/02_corrugated_cardboard_cutaway). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_boardColor"><sg:DisplayName>Board Colour</sg:DisplayName><sg:Default>0.393123, 0.162647, 0.0508761</sg:Default></paramhints>
/// <paramhints name = "c_boardShadeColor"><sg:DisplayName>Board Shade Colour</sg:DisplayName><sg:Default>0.0946296, 0.0346841, 0.0109793</sg:Default></paramhints>
/// <paramhints name = "c_cutEdgeColor"><sg:DisplayName>Cut Edge Colour</sg:DisplayName><sg:Default>0.587016, 0.2957, 0.0946296</sg:Default></paramhints>
/// <paramhints name = "c_tornFibreColor"><sg:DisplayName>Torn Fibre Colour</sg:DisplayName><sg:Default>0.587016, 0.330344, 0.132868</sg:Default></paramhints>
/// <paramhints name = "p_tearExposure"><sg:DisplayName>Tear Exposure</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.81</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0109793, 0.0163381, 0.0178202</sg:Default></paramhints>
/// <paramhints name = "p_fluteFrequency"><sg:DisplayName>Flute Frequency</sg:DisplayName><sg:Range>6, 30</sg:Range><sg:Default>15.4</sg:Default></paramhints>
/// <paramhints name = "p_glueStrength"><sg:DisplayName>Glue Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.38</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_CorrugatedCardboardCutaway(
    float2 uv, float scale, float resolution, float3 c_boardColor, float3 c_boardShadeColor, float3 c_cutEdgeColor, float3 c_tornFibreColor, float p_tearExposure, float3 c_backgroundColor, float p_fluteFrequency, float p_glueStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_corrugated_cardboard_cutaway_gsp_boardColor = GlslStudies_LinearToSRGB(c_boardColor);
    gs_print_corrugated_cardboard_cutaway_gsp_boardShadeColor = GlslStudies_LinearToSRGB(c_boardShadeColor);
    gs_print_corrugated_cardboard_cutaway_gsp_cutEdgeColor = GlslStudies_LinearToSRGB(c_cutEdgeColor);
    gs_print_corrugated_cardboard_cutaway_gsp_tornFibreColor = GlslStudies_LinearToSRGB(c_tornFibreColor);
    gs_print_corrugated_cardboard_cutaway_gsp_tearExposure = p_tearExposure;
    gs_print_corrugated_cardboard_cutaway_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_print_corrugated_cardboard_cutaway_gsp_fluteFrequency = p_fluteFrequency;
    gs_print_corrugated_cardboard_cutaway_gsp_glueStrength = p_glueStrength;
    float4 c;
    gs_print_corrugated_cardboard_cutaway_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
