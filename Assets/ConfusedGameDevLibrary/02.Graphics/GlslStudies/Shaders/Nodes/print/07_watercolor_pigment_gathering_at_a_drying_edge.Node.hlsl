// GLSL Studies: Shader Graph node for print/07_watercolor_pigment_gathering_at_a_drying_edge (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/07_watercolor_pigment_gathering_at_a_drying_edge.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/07_watercolor_pigment_gathering_at_a_drying_edge.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.watercolor_pigment_gathering_at_a_drying_edge</sg:ProviderKey>
///     <sg:DisplayName>Watercolor Pigment Gathering at a Drying Edge</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Watercolor Pigment Gathering at a Drying Edge</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, watercolor, pigment, gathering, drying, edge, print</sg:SearchTerms>
///     <sg:Tooltip>Watercolor Pigment Gathering at a Drying Edge (glsl-studies print/07_watercolor_pigment_gathering_at_a_drying_edge). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.883643, 0.827571, 0.686578</sg:Default></paramhints>
/// <paramhints name = "p_paperRoughness"><sg:DisplayName>Paper Roughness</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1.27</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.021252, 0.0239953, 0.021252</sg:Default></paramhints>
/// <paramhints name = "p_washDensity"><sg:DisplayName>Wash Density</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.46</sg:Default></paramhints>
/// <paramhints name = "p_terraceStrength"><sg:DisplayName>Terrace Strength</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "p_edgeGathering"><sg:DisplayName>Edge Gathering</sg:DisplayName><sg:Range>0, 2.5</sg:Range><sg:Default>1.05</sg:Default></paramhints>
/// <paramhints name = "p_edgeWaviness"><sg:DisplayName>Edge Waviness</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.062</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_WatercolorPigmentGatheringAtADryingEdge(
    float2 uv, float scale, float resolution, float3 c_paperColor, float p_paperRoughness, float3 c_backgroundColor, float p_washDensity, float p_terraceStrength, float p_edgeGathering, float p_edgeWaviness, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_watercolor_pigment_gathering_at_a_drying_edge_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_watercolor_pigment_gathering_at_a_drying_edge_gsp_paperRoughness = p_paperRoughness;
    gs_print_watercolor_pigment_gathering_at_a_drying_edge_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_print_watercolor_pigment_gathering_at_a_drying_edge_gsp_washDensity = p_washDensity;
    gs_print_watercolor_pigment_gathering_at_a_drying_edge_gsp_terraceStrength = p_terraceStrength;
    gs_print_watercolor_pigment_gathering_at_a_drying_edge_gsp_edgeGathering = p_edgeGathering;
    gs_print_watercolor_pigment_gathering_at_a_drying_edge_gsp_edgeWaviness = p_edgeWaviness;
    float4 c;
    gs_print_watercolor_pigment_gathering_at_a_drying_edge_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
