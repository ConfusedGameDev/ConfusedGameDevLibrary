// GLSL Studies: Shader Graph node for plants/10_seed_pod_splitting_along_a_seam (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/10_seed_pod_splitting_along_a_seam.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/10_seed_pod_splitting_along_a_seam.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.seed_pod_splitting_along_a_seam</sg:ProviderKey>
///     <sg:DisplayName>Seed Pod Splitting along a Seam</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Seed Pod Splitting along a Seam</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, seed, pod, splitting, seam, plants</sg:SearchTerms>
///     <sg:Tooltip>Seed Pod Splitting along a Seam (glsl-studies plants/10_seed_pod_splitting_along_a_seam). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_podColor"><sg:DisplayName>Pod Colour</sg:DisplayName><sg:Default>0.233022, 0.100482, 0.020774</sg:Default></paramhints>
/// <paramhints name = "c_podInnerColor"><sg:DisplayName>Pod Inner Colour</sg:DisplayName><sg:Default>0.807346, 0.570482, 0.223414</sg:Default></paramhints>
/// <paramhints name = "p_splitOpening"><sg:DisplayName>Split Opening</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.13</sg:Default></paramhints>
/// <paramhints name = "c_seedColor"><sg:DisplayName>Seed Colour</sg:DisplayName><sg:Default>0.692071, 0.380056, 0.154872</sg:Default></paramhints>
/// <paramhints name = "c_speckleColor"><sg:DisplayName>Speckle Colour</sg:DisplayName><sg:Default>0.11928, 0.0108164, 0.0108164</sg:Default></paramhints>
/// <paramhints name = "p_speckleThreshold"><sg:DisplayName>Speckle Threshold</sg:DisplayName><sg:Range>0.2, 0.7</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.106539, 0.112805, 0.0637238</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_SeedPodSplittingAlongASeam(
    float2 uv, float scale, float resolution, float3 c_podColor, float3 c_podInnerColor, float p_splitOpening, float3 c_seedColor, float3 c_speckleColor, float p_speckleThreshold, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_seed_pod_splitting_along_a_seam_gsp_podColor = GlslStudies_LinearToSRGB(c_podColor);
    gs_plants_seed_pod_splitting_along_a_seam_gsp_podInnerColor = GlslStudies_LinearToSRGB(c_podInnerColor);
    gs_plants_seed_pod_splitting_along_a_seam_gsp_splitOpening = p_splitOpening;
    gs_plants_seed_pod_splitting_along_a_seam_gsp_seedColor = GlslStudies_LinearToSRGB(c_seedColor);
    gs_plants_seed_pod_splitting_along_a_seam_gsp_speckleColor = GlslStudies_LinearToSRGB(c_speckleColor);
    gs_plants_seed_pod_splitting_along_a_seam_gsp_speckleThreshold = p_speckleThreshold;
    gs_plants_seed_pod_splitting_along_a_seam_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_seed_pod_splitting_along_a_seam_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
