// GLSL Studies: Shader Graph node for wear/05_copper_verdigris_runoff (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/05_copper_verdigris_runoff.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/05_copper_verdigris_runoff.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.copper_verdigris_runoff</sg:ProviderKey>
///     <sg:DisplayName>Copper Verdigris Runoff</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Copper Verdigris Runoff</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, copper, verdigris, runoff, wear</sg:SearchTerms>
///     <sg:Tooltip>Copper Verdigris Runoff (glsl-studies wear/05_copper_verdigris_runoff). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_copperColor"><sg:DisplayName>Copper Colour</sg:DisplayName><sg:Default>0.420033, 0.103485, 0.0425091</sg:Default></paramhints>
/// <paramhints name = "c_verdigrisColor"><sg:DisplayName>Verdigris Colour</sg:DisplayName><sg:Default>0.00854038, 0.0782883, 0.0508761</sg:Default></paramhints>
/// <paramhints name = "c_verdigrisLightColor"><sg:DisplayName>Verdigris Light Colour</sg:DisplayName><sg:Default>0.233022, 0.491905, 0.2957</sg:Default></paramhints>
/// <paramhints name = "p_runoffSpread"><sg:DisplayName>Runoff Spread</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "p_streakThreshold"><sg:DisplayName>Streak Threshold</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.38</sg:Default></paramhints>
/// <paramhints name = "p_oxidationThreshold"><sg:DisplayName>General Oxidation Threshold</sg:DisplayName><sg:Range>0.2, 0.84</sg:Range><sg:Default>0.68</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_CopperVerdigrisRunoff(
    float2 uv, float scale, float resolution, float3 c_copperColor, float3 c_verdigrisColor, float3 c_verdigrisLightColor, float p_runoffSpread, float p_streakThreshold, float p_oxidationThreshold, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_copper_verdigris_runoff_gsp_copperColor = GlslStudies_LinearToSRGB(c_copperColor);
    gs_wear_copper_verdigris_runoff_gsp_verdigrisColor = GlslStudies_LinearToSRGB(c_verdigrisColor);
    gs_wear_copper_verdigris_runoff_gsp_verdigrisLightColor = GlslStudies_LinearToSRGB(c_verdigrisLightColor);
    gs_wear_copper_verdigris_runoff_gsp_runoffSpread = p_runoffSpread;
    gs_wear_copper_verdigris_runoff_gsp_streakThreshold = p_streakThreshold;
    gs_wear_copper_verdigris_runoff_gsp_oxidationThreshold = p_oxidationThreshold;
    float4 c;
    gs_wear_copper_verdigris_runoff_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
