// GLSL Studies: Shader Graph node for plants/14_rose_petals (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/14_rose_petals.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/14_rose_petals.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.rose_petals</sg:ProviderKey>
///     <sg:DisplayName>Rose Petals</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Rose Petals</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, rose, petals, plants</sg:SearchTerms>
///     <sg:Tooltip>Rose Petals (glsl-studies plants/14_rose_petals). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_petalColor"><sg:DisplayName>Petal Colour</sg:DisplayName><sg:Default>0.955105, 0.147319, 0.162647</sg:Default></paramhints>
/// <paramhints name = "c_petalShadeColor"><sg:DisplayName>Petal Shade Colour</sg:DisplayName><sg:Default>0.154872, 0.00232198, 0.00771666</sg:Default></paramhints>
/// <paramhints name = "c_rolledEdgeColor"><sg:DisplayName>Rolled Edge Colour</sg:DisplayName><sg:Default>0.0300741, 0.0134117, 0.00926431</sg:Default></paramhints>
/// <paramhints name = "p_veinStrength"><sg:DisplayName>Vein Strength</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.17</sg:Default></paramhints>
/// <paramhints name = "p_petalShrink"><sg:DisplayName>Petal Shrink</sg:DisplayName><sg:Range>0.02, 0.15</sg:Range><sg:Default>0.077</sg:Default></paramhints>
/// <paramhints name = "p_marginWaviness"><sg:DisplayName>Margin Waviness</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.059</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0524922, 0.0570892, 0.025574</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_RosePetals(
    float2 uv, float scale, float resolution, float3 c_petalColor, float3 c_petalShadeColor, float3 c_rolledEdgeColor, float p_veinStrength, float p_petalShrink, float p_marginWaviness, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_rose_petals_gsp_petalColor = GlslStudies_LinearToSRGB(c_petalColor);
    gs_plants_rose_petals_gsp_petalShadeColor = GlslStudies_LinearToSRGB(c_petalShadeColor);
    gs_plants_rose_petals_gsp_rolledEdgeColor = GlslStudies_LinearToSRGB(c_rolledEdgeColor);
    gs_plants_rose_petals_gsp_veinStrength = p_veinStrength;
    gs_plants_rose_petals_gsp_petalShrink = p_petalShrink;
    gs_plants_rose_petals_gsp_marginWaviness = p_marginWaviness;
    gs_plants_rose_petals_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_rose_petals_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
