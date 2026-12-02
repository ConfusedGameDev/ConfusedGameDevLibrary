// GLSL Studies: Shader Graph node for mechanical/01_mating_screw_threads (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies mechanical/lib/01_mating_screw_threads.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/mechanical/01_mating_screw_threads.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.mechanical.mating_screw_threads</sg:ProviderKey>
///     <sg:DisplayName>Mating Screw Threads</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Mechanical</sg:SearchCategory>
///     <sg:SearchName>Mating Screw Threads</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, mating, screw, threads, mechanical</sg:SearchTerms>
///     <sg:Tooltip>Mating Screw Threads (glsl-studies mechanical/01_mating_screw_threads). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_screwColor"><sg:DisplayName>Screw Colour</sg:DisplayName><sg:Default>0.273838, 0.330344, 0.380056</sg:Default></paramhints>
/// <paramhints name = "p_screwRoughness"><sg:DisplayName>Screw Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "c_nutColor"><sg:DisplayName>Nut Colour</sg:DisplayName><sg:Default>0.538236, 0.109646, 0.0126878</sg:Default></paramhints>
/// <paramhints name = "p_nutRoughness"><sg:DisplayName>Nut Roughness</sg:DisplayName><sg:Range>0.02, 0.9</sg:Range><sg:Default>0.24</sg:Default></paramhints>
/// <paramhints name = "c_cutFaceColor"><sg:DisplayName>Cut Face Colour</sg:DisplayName><sg:Default>0.638283, 0.380056, 0.132868</sg:Default></paramhints>
/// <paramhints name = "c_journalColor"><sg:DisplayName>Journal Colour</sg:DisplayName><sg:Default>0.00854038, 0.0132286, 0.0171759</sg:Default></paramhints>
/// <paramhints name = "p_threadPitch"><sg:DisplayName>Thread Pitch</sg:DisplayName><sg:Range>0.12, 0.4</sg:Range><sg:Default>0.256</sg:Default></paramhints>
/// <paramhints name = "p_threadWidth"><sg:DisplayName>Thread Width</sg:DisplayName><sg:Range>0.015, 0.09</sg:Range><sg:Default>0.049</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Mechanical_MatingScrewThreads(
    float2 uv, float scale, float resolution, float3 c_screwColor, float p_screwRoughness, float3 c_nutColor, float p_nutRoughness, float3 c_cutFaceColor, float3 c_journalColor, float p_threadPitch, float p_threadWidth, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_mechanical_mating_screw_threads_gsp_screwColor = GlslStudies_LinearToSRGB(c_screwColor);
    gs_mechanical_mating_screw_threads_gsp_screwRoughness = p_screwRoughness;
    gs_mechanical_mating_screw_threads_gsp_nutColor = GlslStudies_LinearToSRGB(c_nutColor);
    gs_mechanical_mating_screw_threads_gsp_nutRoughness = p_nutRoughness;
    gs_mechanical_mating_screw_threads_gsp_cutFaceColor = GlslStudies_LinearToSRGB(c_cutFaceColor);
    gs_mechanical_mating_screw_threads_gsp_journalColor = GlslStudies_LinearToSRGB(c_journalColor);
    gs_mechanical_mating_screw_threads_gsp_threadPitch = p_threadPitch;
    gs_mechanical_mating_screw_threads_gsp_threadWidth = p_threadWidth;
    float4 c;
    gs_mechanical_mating_screw_threads_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
