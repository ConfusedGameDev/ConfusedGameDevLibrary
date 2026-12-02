// GLSL Studies: Shader Graph node for mechanical/04_roller_chain_links (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/04_roller_chain_links.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/04_roller_chain_links.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.roller_chain_links</sg:ProviderKey>
///     <sg:DisplayName>Roller Chain Links</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Roller Chain Links</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, roller, chain, links, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Roller Chain Links (glsl-studies mechanical/04_roller_chain_links). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_outerPlateColor"><sg:DisplayName>Outer Plate Colour</sg:DisplayName><sg:Default>0.00854038, 0.0132286, 0.0171759</sg:Default></paramhints>
/// <paramhints name = "c_innerPlateColor"><sg:DisplayName>Inner Plate Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "p_plateRoughness"><sg:DisplayName>Plate Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "c_rollerColor"><sg:DisplayName>Roller Colour</sg:DisplayName><sg:Default>0.43388, 0.491905, 0.538236</sg:Default></paramhints>
/// <paramhints name = "p_rollerRoughness"><sg:DisplayName>Roller Roughness</sg:DisplayName><sg:Range>0.01, 0.8</sg:Range><sg:Default>0.065</sg:Default></paramhints>
/// <paramhints name = "c_pinColor"><sg:DisplayName>Pin Colour</sg:DisplayName><sg:Default>0.477, 0.522522, 0.538236</sg:Default></paramhints>
/// <paramhints name = "p_plateWaist"><sg:DisplayName>Plate Waist Width</sg:DisplayName><sg:Range>0.35, 1</sg:Range><sg:Default>0.67</sg:Default></paramhints>
/// <paramhints name = "p_rollerRadius"><sg:DisplayName>Roller Radius</sg:DisplayName><sg:Range>0.17, 0.26</sg:Range><sg:Default>0.23</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_RollerChainLinks(
    float2 uv, float scale, float resolution, float3 c_outerPlateColor, float3 c_innerPlateColor, float p_plateRoughness, float3 c_rollerColor, float p_rollerRoughness, float3 c_pinColor, float p_plateWaist, float p_rollerRadius, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_roller_chain_links_gsp_outerPlateColor = GlslStudies_LinearToSRGB(c_outerPlateColor);
    gs_mechanical_roller_chain_links_gsp_innerPlateColor = GlslStudies_LinearToSRGB(c_innerPlateColor);
    gs_mechanical_roller_chain_links_gsp_plateRoughness = p_plateRoughness;
    gs_mechanical_roller_chain_links_gsp_rollerColor = GlslStudies_LinearToSRGB(c_rollerColor);
    gs_mechanical_roller_chain_links_gsp_rollerRoughness = p_rollerRoughness;
    gs_mechanical_roller_chain_links_gsp_pinColor = GlslStudies_LinearToSRGB(c_pinColor);
    gs_mechanical_roller_chain_links_gsp_plateWaist = p_plateWaist;
    gs_mechanical_roller_chain_links_gsp_rollerRadius = p_rollerRadius;
    float4 c;
    gs_mechanical_roller_chain_links_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
