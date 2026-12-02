// GLSL Studies: Shader Graph node for wear/08_greasy_fingerprint_ridges (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/08_greasy_fingerprint_ridges.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/08_greasy_fingerprint_ridges.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.greasy_fingerprint_ridges</sg:ProviderKey>
///     <sg:DisplayName>Greasy Fingerprint Ridges</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Greasy Fingerprint Ridges</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, greasy, fingerprint, ridges, wear</sg:SearchTerms>
///     <sg:Tooltip>Greasy Fingerprint Ridges (glsl-studies wear/08_greasy_fingerprint_ridges). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_glassColor"><sg:DisplayName>Glass Colour</sg:DisplayName><sg:Default>0.00301858, 0.00609654, 0.00986833</sg:Default></paramhints>
/// <paramhints name = "c_oilColor"><sg:DisplayName>Oil Colour</sg:DisplayName><sg:Default>0.100482, 0.154872, 0.178868</sg:Default></paramhints>
/// <paramhints name = "c_oilHighlightColor"><sg:DisplayName>Oil Highlight Colour</sg:DisplayName><sg:Default>0.603827, 0.491905, 0.263273</sg:Default></paramhints>
/// <paramhints name = "p_ridgeWidth"><sg:DisplayName>Ridge Width</sg:DisplayName><sg:Range>-0.9, 0.4</sg:Range><sg:Default>-0.24</sg:Default></paramhints>
/// <paramhints name = "p_oilCoverageThreshold"><sg:DisplayName>Oil Coverage Threshold</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "p_poreBreaks"><sg:DisplayName>Pore Breaks</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.82</sg:Default></paramhints>
/// <paramhints name = "p_smearAmount"><sg:DisplayName>Smear Amount</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "p_secondPrintStrength"><sg:DisplayName>Second Print Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.43</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_GreasyFingerprintRidges(
    float2 uv, float scale, float resolution, float3 c_glassColor, float3 c_oilColor, float3 c_oilHighlightColor, float p_ridgeWidth, float p_oilCoverageThreshold, float p_poreBreaks, float p_smearAmount, float p_secondPrintStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_greasy_fingerprint_ridges_gsp_glassColor = GlslStudies_LinearToSRGB(c_glassColor);
    gs_wear_greasy_fingerprint_ridges_gsp_oilColor = GlslStudies_LinearToSRGB(c_oilColor);
    gs_wear_greasy_fingerprint_ridges_gsp_oilHighlightColor = GlslStudies_LinearToSRGB(c_oilHighlightColor);
    gs_wear_greasy_fingerprint_ridges_gsp_ridgeWidth = p_ridgeWidth;
    gs_wear_greasy_fingerprint_ridges_gsp_oilCoverageThreshold = p_oilCoverageThreshold;
    gs_wear_greasy_fingerprint_ridges_gsp_poreBreaks = p_poreBreaks;
    gs_wear_greasy_fingerprint_ridges_gsp_smearAmount = p_smearAmount;
    gs_wear_greasy_fingerprint_ridges_gsp_secondPrintStrength = p_secondPrintStrength;
    float4 c;
    gs_wear_greasy_fingerprint_ridges_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
