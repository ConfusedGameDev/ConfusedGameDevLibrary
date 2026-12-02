// GLSL Studies: Shader Graph node for plants/04_tendril_coiling_around_a_support (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/04_tendril_coiling_around_a_support.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/04_tendril_coiling_around_a_support.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.tendril_coiling_around_a_support</sg:ProviderKey>
///     <sg:DisplayName>Tendril Coiling around a Support</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Tendril Coiling around a Support</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, tendril, coiling, support, plants</sg:SearchTerms>
///     <sg:Tooltip>Tendril Coiling around a Support (glsl-studies plants/04_tendril_coiling_around_a_support). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_tendrilColor"><sg:DisplayName>Tendril Colour</sg:DisplayName><sg:Default>0.393123, 0.491905, 0.073239</sg:Default></paramhints>
/// <paramhints name = "c_vineColor"><sg:DisplayName>Vine Colour</sg:DisplayName><sg:Default>0.132868, 0.223414, 0.0315682</sg:Default></paramhints>
/// <paramhints name = "c_supportColor"><sg:DisplayName>Support Colour</sg:DisplayName><sg:Default>0.406448, 0.204902, 0.0660303</sg:Default></paramhints>
/// <paramhints name = "c_leafColor"><sg:DisplayName>Leaf Colour</sg:DisplayName><sg:Default>0.112805, 0.223414, 0.0289091</sg:Default></paramhints>
/// <paramhints name = "p_coilTurns"><sg:DisplayName>Coil Turns</sg:DisplayName><sg:Range>0.5, 6</sg:Range><sg:Default>2.75</sg:Default></paramhints>
/// <paramhints name = "p_springLoops"><sg:DisplayName>Spring Loops</sg:DisplayName><sg:Range>0, 8</sg:Range><sg:Default>3.2</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.318547, 0.406448, 0.113443</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_TendrilCoilingAroundASupport(
    float2 uv, float scale, float resolution, float3 c_tendrilColor, float3 c_vineColor, float3 c_supportColor, float3 c_leafColor, float p_coilTurns, float p_springLoops, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_tendril_coiling_around_a_support_gsp_tendrilColor = GlslStudies_LinearToSRGB(c_tendrilColor);
    gs_plants_tendril_coiling_around_a_support_gsp_vineColor = GlslStudies_LinearToSRGB(c_vineColor);
    gs_plants_tendril_coiling_around_a_support_gsp_supportColor = GlslStudies_LinearToSRGB(c_supportColor);
    gs_plants_tendril_coiling_around_a_support_gsp_leafColor = GlslStudies_LinearToSRGB(c_leafColor);
    gs_plants_tendril_coiling_around_a_support_gsp_coilTurns = p_coilTurns;
    gs_plants_tendril_coiling_around_a_support_gsp_springLoops = p_springLoops;
    gs_plants_tendril_coiling_around_a_support_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_tendril_coiling_around_a_support_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
