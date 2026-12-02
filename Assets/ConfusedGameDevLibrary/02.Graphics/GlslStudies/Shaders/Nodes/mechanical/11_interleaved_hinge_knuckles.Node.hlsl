// GLSL Studies: Shader Graph node for mechanical/11_interleaved_hinge_knuckles (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/11_interleaved_hinge_knuckles.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/11_interleaved_hinge_knuckles.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.interleaved_hinge_knuckles</sg:ProviderKey>
///     <sg:DisplayName>Interleaved Hinge Knuckles</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Interleaved Hinge Knuckles</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, interleaved, hinge, knuckles, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Interleaved Hinge Knuckles (glsl-studies mechanical/11_interleaved_hinge_knuckles). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_woodColor"><sg:DisplayName>Wood Colour</sg:DisplayName><sg:Default>0.306999, 0.0929139, 0.0210122</sg:Default></paramhints>
/// <paramhints name = "c_lateWoodColor"><sg:DisplayName>Late Wood Colour</sg:DisplayName><sg:Default>0.0469642, 0.0113095, 0.00411827</sg:Default></paramhints>
/// <paramhints name = "p_ringDensity"><sg:DisplayName>Growth Ring Density</sg:DisplayName><sg:Range>5, 30</sg:Range><sg:Default>15.3</sg:Default></paramhints>
/// <paramhints name = "c_brassColor"><sg:DisplayName>Brass Leaf Colour</sg:DisplayName><sg:Default>0.827571, 0.491905, 0.1364</sg:Default></paramhints>
/// <paramhints name = "c_bronzeColor"><sg:DisplayName>Bronze Leaf Colour</sg:DisplayName><sg:Default>0.330344, 0.25295, 0.106539</sg:Default></paramhints>
/// <paramhints name = "p_dirtAmount"><sg:DisplayName>Dirt Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.23</sg:Default></paramhints>
/// <paramhints name = "c_pinColor"><sg:DisplayName>Pin Colour</sg:DisplayName><sg:Default>0.354692, 0.386558, 0.367246</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0432336, 0.0579493, 0.0623628</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_InterleavedHingeKnuckles(
    float2 uv, float scale, float resolution, float3 c_woodColor, float3 c_lateWoodColor, float p_ringDensity, float3 c_brassColor, float3 c_bronzeColor, float p_dirtAmount, float3 c_pinColor, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_interleaved_hinge_knuckles_gsp_woodColor = GlslStudies_LinearToSRGB(c_woodColor);
    gs_mechanical_interleaved_hinge_knuckles_gsp_lateWoodColor = GlslStudies_LinearToSRGB(c_lateWoodColor);
    gs_mechanical_interleaved_hinge_knuckles_gsp_ringDensity = p_ringDensity;
    gs_mechanical_interleaved_hinge_knuckles_gsp_brassColor = GlslStudies_LinearToSRGB(c_brassColor);
    gs_mechanical_interleaved_hinge_knuckles_gsp_bronzeColor = GlslStudies_LinearToSRGB(c_bronzeColor);
    gs_mechanical_interleaved_hinge_knuckles_gsp_dirtAmount = p_dirtAmount;
    gs_mechanical_interleaved_hinge_knuckles_gsp_pinColor = GlslStudies_LinearToSRGB(c_pinColor);
    gs_mechanical_interleaved_hinge_knuckles_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_mechanical_interleaved_hinge_knuckles_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
