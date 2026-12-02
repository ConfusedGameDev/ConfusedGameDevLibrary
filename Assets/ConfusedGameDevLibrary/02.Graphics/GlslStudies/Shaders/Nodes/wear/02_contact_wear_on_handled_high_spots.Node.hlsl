// GLSL Studies: Shader Graph node for wear/02_contact_wear_on_handled_high_spots (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/02_contact_wear_on_handled_high_spots.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/02_contact_wear_on_handled_high_spots.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.contact_wear_on_handled_high_spots</sg:ProviderKey>
///     <sg:DisplayName>Contact Wear on Handled High Spots</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Contact Wear on Handled High Spots</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, contact, wear, handled, high, spots</sg:SearchTerms>
///     <sg:Tooltip>Contact Wear on Handled High Spots (glsl-studies wear/02_contact_wear_on_handled_high_spots). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_polishedBrassColor"><sg:DisplayName>Polished Brass Colour</sg:DisplayName><sg:Default>0.767769, 0.342392, 0.0782883</sg:Default></paramhints>
/// <paramhints name = "c_tarnishColor"><sg:DisplayName>Tarnish Colour</sg:DisplayName><sg:Default>0.0219809, 0.00911677, 0.00350102</sg:Default></paramhints>
/// <paramhints name = "c_patinaColor"><sg:DisplayName>Patina Colour</sg:DisplayName><sg:Default>0.0508761, 0.0637238, 0.0272118</sg:Default></paramhints>
/// <paramhints name = "p_patinaThreshold"><sg:DisplayName>Patina Threshold</sg:DisplayName><sg:Range>0, 0.65</sg:Range><sg:Default>0.43</sg:Default></paramhints>
/// <paramhints name = "p_polishThreshold"><sg:DisplayName>Polish Threshold</sg:DisplayName><sg:Range>0, 0.88</sg:Range><sg:Default>0.37</sg:Default></paramhints>
/// <paramhints name = "p_polishBreakup"><sg:DisplayName>Polish Breakup</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.53</sg:Default></paramhints>
/// <paramhints name = "c_woodColor"><sg:DisplayName>Wood Colour</sg:DisplayName><sg:Default>0.100482, 0.0258429, 0.00839971</sg:Default></paramhints>
/// <paramhints name = "c_woodShadeColor"><sg:DisplayName>Wood Shade Colour</sg:DisplayName><sg:Default>0.0153252, 0.00531504, 0.00301858</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_ContactWearOnHandledHighSpots(
    float2 uv, float scale, float resolution, float3 c_polishedBrassColor, float3 c_tarnishColor, float3 c_patinaColor, float p_patinaThreshold, float p_polishThreshold, float p_polishBreakup, float3 c_woodColor, float3 c_woodShadeColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_contact_wear_on_handled_high_spots_gsp_polishedBrassColor = GlslStudies_LinearToSRGB(c_polishedBrassColor);
    gs_wear_contact_wear_on_handled_high_spots_gsp_tarnishColor = GlslStudies_LinearToSRGB(c_tarnishColor);
    gs_wear_contact_wear_on_handled_high_spots_gsp_patinaColor = GlslStudies_LinearToSRGB(c_patinaColor);
    gs_wear_contact_wear_on_handled_high_spots_gsp_patinaThreshold = p_patinaThreshold;
    gs_wear_contact_wear_on_handled_high_spots_gsp_polishThreshold = p_polishThreshold;
    gs_wear_contact_wear_on_handled_high_spots_gsp_polishBreakup = p_polishBreakup;
    gs_wear_contact_wear_on_handled_high_spots_gsp_woodColor = GlslStudies_LinearToSRGB(c_woodColor);
    gs_wear_contact_wear_on_handled_high_spots_gsp_woodShadeColor = GlslStudies_LinearToSRGB(c_woodShadeColor);
    float4 c;
    gs_wear_contact_wear_on_handled_high_spots_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
