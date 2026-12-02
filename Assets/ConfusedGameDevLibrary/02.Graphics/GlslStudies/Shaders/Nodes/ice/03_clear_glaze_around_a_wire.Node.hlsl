// GLSL Studies: Shader Graph node for ice/03_clear_glaze_around_a_wire (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/03_clear_glaze_around_a_wire.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/03_clear_glaze_around_a_wire.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.clear_glaze_around_a_wire</sg:ProviderKey>
///     <sg:DisplayName>Clear Glaze around a Wire</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Clear Glaze around a Wire</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, clear, glaze, wire, ice</sg:SearchTerms>
///     <sg:Tooltip>Clear Glaze around a Wire (glsl-studies ice/03_clear_glaze_around_a_wire). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_iceTint"><sg:DisplayName>Ice Tint Colour</sg:DisplayName><sg:Default>0.911408, 1, 1</sg:Default></paramhints>
/// <paramhints name = "c_wireColor"><sg:DisplayName>Wire Colour</sg:DisplayName><sg:Default>0.233022, 0.242867, 0.204902</sg:Default></paramhints>
/// <paramhints name = "c_wireShadeColor"><sg:DisplayName>Wire Shade Colour</sg:DisplayName><sg:Default>0.0108164, 0.0143499, 0.0151271</sg:Default></paramhints>
/// <paramhints name = "p_strandTwist"><sg:DisplayName>Strand Twist</sg:DisplayName><sg:Range>0, 40</sg:Range><sg:Default>15.3</sg:Default></paramhints>
/// <paramhints name = "p_glazeThickness"><sg:DisplayName>Glaze Thickness</sg:DisplayName><sg:Range>0.05, 0.3</sg:Range><sg:Default>0.115</sg:Default></paramhints>
/// <paramhints name = "p_dripLength"><sg:DisplayName>Drip Length</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.27</sg:Default></paramhints>
/// <paramhints name = "p_glazeDepth"><sg:DisplayName>Glaze Depth</sg:DisplayName><sg:Range>0.03, 0.3</sg:Range><sg:Default>0.134</sg:Default></paramhints>
/// <paramhints name = "p_bubbleSparsity"><sg:DisplayName>Bubble Sparsity</sg:DisplayName><sg:Range>0.6, 1</sg:Range><sg:Default>0.93</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_ClearGlazeAroundAWire(
    float2 uv, float scale, float resolution, float3 c_iceTint, float3 c_wireColor, float3 c_wireShadeColor, float p_strandTwist, float p_glazeThickness, float p_dripLength, float p_glazeDepth, float p_bubbleSparsity, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_clear_glaze_around_a_wire_gsp_iceTint = GlslStudies_LinearToSRGB(c_iceTint);
    gs_ice_clear_glaze_around_a_wire_gsp_wireColor = GlslStudies_LinearToSRGB(c_wireColor);
    gs_ice_clear_glaze_around_a_wire_gsp_wireShadeColor = GlslStudies_LinearToSRGB(c_wireShadeColor);
    gs_ice_clear_glaze_around_a_wire_gsp_strandTwist = p_strandTwist;
    gs_ice_clear_glaze_around_a_wire_gsp_glazeThickness = p_glazeThickness;
    gs_ice_clear_glaze_around_a_wire_gsp_dripLength = p_dripLength;
    gs_ice_clear_glaze_around_a_wire_gsp_glazeDepth = p_glazeDepth;
    gs_ice_clear_glaze_around_a_wire_gsp_bubbleSparsity = p_bubbleSparsity;
    float4 c;
    gs_ice_clear_glaze_around_a_wire_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
