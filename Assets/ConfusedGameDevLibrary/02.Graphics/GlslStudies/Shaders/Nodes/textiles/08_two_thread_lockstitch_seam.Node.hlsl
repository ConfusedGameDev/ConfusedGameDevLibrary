// GLSL Studies: Shader Graph node for textiles/08_two_thread_lockstitch_seam (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/08_two_thread_lockstitch_seam.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/08_two_thread_lockstitch_seam.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.two_thread_lockstitch_seam</sg:ProviderKey>
///     <sg:DisplayName>Two Thread Lockstitch Seam</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Two Thread Lockstitch Seam</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, two, thread, lockstitch, seam, textiles</sg:SearchTerms>
///     <sg:Tooltip>Two Thread Lockstitch Seam (glsl-studies textiles/08_two_thread_lockstitch_seam). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_needleThreadColor"><sg:DisplayName>Needle Thread Colour</sg:DisplayName><sg:Default>0.538236, 0.0414356, 0.0126878</sg:Default></paramhints>
/// <paramhints name = "c_bobbinThreadColor"><sg:DisplayName>Bobbin Thread Colour</sg:DisplayName><sg:Default>0.827571, 0.620916, 0.284647</sg:Default></paramhints>
/// <paramhints name = "p_needleThreadThickness"><sg:DisplayName>Needle Thread Thickness</sg:DisplayName><sg:Range>0.01, 0.04</sg:Range><sg:Default>0.022</sg:Default></paramhints>
/// <paramhints name = "p_bobbinThreadThickness"><sg:DisplayName>Bobbin Thread Thickness</sg:DisplayName><sg:Range>0.01, 0.04</sg:Range><sg:Default>0.023</sg:Default></paramhints>
/// <paramhints name = "c_topClothColor"><sg:DisplayName>Top Cloth Colour</sg:DisplayName><sg:Default>0.147319, 0.204902, 0.154872</sg:Default></paramhints>
/// <paramhints name = "c_cutWeftColor"><sg:DisplayName>Cut Weft Colour</sg:DisplayName><sg:Default>0.462361, 0.447988, 0.284647</sg:Default></paramhints>
/// <paramhints name = "c_cutWarpColor"><sg:DisplayName>Cut Warp Colour</sg:DisplayName><sg:Default>0.0300741, 0.0683849, 0.0683849</sg:Default></paramhints>
/// <paramhints name = "p_seamPull"><sg:DisplayName>Seam Pull</sg:DisplayName><sg:Range>0, 0.08</sg:Range><sg:Default>0.035</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_TwoThreadLockstitchSeam(
    float2 uv, float scale, float resolution, float3 c_needleThreadColor, float3 c_bobbinThreadColor, float p_needleThreadThickness, float p_bobbinThreadThickness, float3 c_topClothColor, float3 c_cutWeftColor, float3 c_cutWarpColor, float p_seamPull, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_two_thread_lockstitch_seam_gsp_needleThreadColor = GlslStudies_LinearToSRGB(c_needleThreadColor);
    gs_textiles_two_thread_lockstitch_seam_gsp_bobbinThreadColor = GlslStudies_LinearToSRGB(c_bobbinThreadColor);
    gs_textiles_two_thread_lockstitch_seam_gsp_needleThreadThickness = p_needleThreadThickness;
    gs_textiles_two_thread_lockstitch_seam_gsp_bobbinThreadThickness = p_bobbinThreadThickness;
    gs_textiles_two_thread_lockstitch_seam_gsp_topClothColor = GlslStudies_LinearToSRGB(c_topClothColor);
    gs_textiles_two_thread_lockstitch_seam_gsp_cutWeftColor = GlslStudies_LinearToSRGB(c_cutWeftColor);
    gs_textiles_two_thread_lockstitch_seam_gsp_cutWarpColor = GlslStudies_LinearToSRGB(c_cutWarpColor);
    gs_textiles_two_thread_lockstitch_seam_gsp_seamPull = p_seamPull;
    float4 c;
    gs_textiles_two_thread_lockstitch_seam_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
