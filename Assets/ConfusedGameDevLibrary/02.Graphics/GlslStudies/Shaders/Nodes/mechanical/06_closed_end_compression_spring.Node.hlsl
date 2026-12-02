// GLSL Studies: Shader Graph node for mechanical/06_closed_end_compression_spring (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/06_closed_end_compression_spring.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/06_closed_end_compression_spring.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.closed_end_compression_spring</sg:ProviderKey>
///     <sg:DisplayName>Closed End Compression Spring</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Closed End Compression Spring</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, closed, end, compression, spring, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Closed End Compression Spring (glsl-studies mechanical/06_closed_end_compression_spring). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_coilColor"><sg:DisplayName>Coil Colour</sg:DisplayName><sg:Default>0.00854038, 0.0132286, 0.0171759</sg:Default></paramhints>
/// <paramhints name = "p_coilRoughness"><sg:DisplayName>Coil Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.32</sg:Default></paramhints>
/// <paramhints name = "c_groundEndColor"><sg:DisplayName>Ground End Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "p_groundEndRoughness"><sg:DisplayName>Ground End Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "p_metalness"><sg:DisplayName>Metalness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.94</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_ClosedEndCompressionSpring(
    float2 uv, float scale, float resolution, float3 c_coilColor, float p_coilRoughness, float3 c_groundEndColor, float p_groundEndRoughness, float p_metalness, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_closed_end_compression_spring_gsp_coilColor = GlslStudies_LinearToSRGB(c_coilColor);
    gs_mechanical_closed_end_compression_spring_gsp_coilRoughness = p_coilRoughness;
    gs_mechanical_closed_end_compression_spring_gsp_groundEndColor = GlslStudies_LinearToSRGB(c_groundEndColor);
    gs_mechanical_closed_end_compression_spring_gsp_groundEndRoughness = p_groundEndRoughness;
    gs_mechanical_closed_end_compression_spring_gsp_metalness = p_metalness;
    float4 c;
    gs_mechanical_closed_end_compression_spring_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
