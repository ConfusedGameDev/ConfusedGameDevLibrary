// GLSL Studies: Shader Graph node for wear/14_melting (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/14_melting.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/14_melting.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.melting</sg:ProviderKey>
///     <sg:DisplayName>Melting</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Melting</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, melting, wear</sg:SearchTerms>
///     <sg:Tooltip>Melting (glsl-studies wear/14_melting). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "p_meltAmount"><sg:DisplayName>Melt Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "p_puddleSize"><sg:DisplayName>Puddle Size</sg:DisplayName><sg:Range>0.2, 1.5</sg:Range><sg:Default>0.77</sg:Default></paramhints>
/// <paramhints name = "c_slateColor"><sg:DisplayName>Slate Colour</sg:DisplayName><sg:Default>0.125967, 0.135689, 0.128015</sg:Default></paramhints>
/// <paramhints name = "c_slateShadeColor"><sg:DisplayName>Slate Shade Colour</sg:DisplayName><sg:Default>0.0286221, 0.0379723, 0.0407288</sg:Default></paramhints>
/// <paramhints name = "c_waterTint"><sg:DisplayName>Water Tint Colour</sg:DisplayName><sg:Default>0.638283, 0.807346, 0.868899</sg:Default></paramhints>
/// <paramhints name = "c_frostCoreColor"><sg:DisplayName>Frost Core Colour</sg:DisplayName><sg:Default>0.43388, 0.600443, 0.610629</sg:Default></paramhints>
/// <paramhints name = "p_coreCloudiness"><sg:DisplayName>Core Cloudiness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.21</sg:Default></paramhints>
/// <paramhints name = "c_bubbleColor"><sg:DisplayName>Bubble Colour</sg:DisplayName><sg:Default>0.195994, 0.284647, 0.284647</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_Melting(
    float2 uv, float scale, float resolution, float time, float p_meltAmount, float p_puddleSize, float3 c_slateColor, float3 c_slateShadeColor, float3 c_waterTint, float3 c_frostCoreColor, float p_coreCloudiness, float3 c_bubbleColor, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_melting_gsp_meltAmount = p_meltAmount;
    gs_wear_melting_gsp_puddleSize = p_puddleSize;
    gs_wear_melting_gsp_slateColor = GlslStudies_LinearToSRGB(c_slateColor);
    gs_wear_melting_gsp_slateShadeColor = GlslStudies_LinearToSRGB(c_slateShadeColor);
    gs_wear_melting_gsp_waterTint = GlslStudies_LinearToSRGB(c_waterTint);
    gs_wear_melting_gsp_frostCoreColor = GlslStudies_LinearToSRGB(c_frostCoreColor);
    gs_wear_melting_gsp_coreCloudiness = p_coreCloudiness;
    gs_wear_melting_gsp_bubbleColor = GlslStudies_LinearToSRGB(c_bubbleColor);
    float4 c;
    gs_wear_melting_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
