// GLSL Studies: Shader Graph node for mechanical/09_telescoping_tube_with_collar (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/09_telescoping_tube_with_collar.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/09_telescoping_tube_with_collar.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.telescoping_tube_with_collar</sg:ProviderKey>
///     <sg:DisplayName>Telescoping Tube with Collar</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Telescoping Tube with Collar</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, telescoping, tube, collar, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Telescoping Tube with Collar (glsl-studies mechanical/09_telescoping_tube_with_collar). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_barrelColor"><sg:DisplayName>Barrel Colour</sg:DisplayName><sg:Default>0.00854038, 0.0132286, 0.0171759</sg:Default></paramhints>
/// <paramhints name = "p_barrelRoughness"><sg:DisplayName>Barrel Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.32</sg:Default></paramhints>
/// <paramhints name = "c_alloyColor"><sg:DisplayName>Alloy Colour</sg:DisplayName><sg:Default>0.477, 0.522522, 0.538236</sg:Default></paramhints>
/// <paramhints name = "c_slidingTubeColor"><sg:DisplayName>Sliding Tube Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "c_colletColor"><sg:DisplayName>Collet Colour</sg:DisplayName><sg:Default>0.538236, 0.109646, 0.0126878</sg:Default></paramhints>
/// <paramhints name = "c_sealColor"><sg:DisplayName>Seal Colour</sg:DisplayName><sg:Default>0.00263158, 0.00294118, 0.00317428</sg:Default></paramhints>
/// <paramhints name = "p_knurlDepth"><sg:DisplayName>Knurl Depth</sg:DisplayName><sg:Range>0, 0.04</sg:Range><sg:Default>0.019</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_TelescopingTubeWithCollar(
    float2 uv, float scale, float resolution, float3 c_barrelColor, float p_barrelRoughness, float3 c_alloyColor, float3 c_slidingTubeColor, float3 c_colletColor, float3 c_sealColor, float p_knurlDepth, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_telescoping_tube_with_collar_gsp_barrelColor = GlslStudies_LinearToSRGB(c_barrelColor);
    gs_mechanical_telescoping_tube_with_collar_gsp_barrelRoughness = p_barrelRoughness;
    gs_mechanical_telescoping_tube_with_collar_gsp_alloyColor = GlslStudies_LinearToSRGB(c_alloyColor);
    gs_mechanical_telescoping_tube_with_collar_gsp_slidingTubeColor = GlslStudies_LinearToSRGB(c_slidingTubeColor);
    gs_mechanical_telescoping_tube_with_collar_gsp_colletColor = GlslStudies_LinearToSRGB(c_colletColor);
    gs_mechanical_telescoping_tube_with_collar_gsp_sealColor = GlslStudies_LinearToSRGB(c_sealColor);
    gs_mechanical_telescoping_tube_with_collar_gsp_knurlDepth = p_knurlDepth;
    float4 c;
    gs_mechanical_telescoping_tube_with_collar_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
