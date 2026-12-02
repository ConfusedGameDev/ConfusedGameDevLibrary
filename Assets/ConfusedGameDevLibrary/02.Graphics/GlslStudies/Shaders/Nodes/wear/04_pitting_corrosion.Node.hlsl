// GLSL Studies: Shader Graph node for wear/04_pitting_corrosion (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/04_pitting_corrosion.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/04_pitting_corrosion.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.pitting_corrosion</sg:ProviderKey>
///     <sg:DisplayName>Pitting Corrosion</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Pitting Corrosion</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, pitting, corrosion, wear</sg:SearchTerms>
///     <sg:Tooltip>Pitting Corrosion (glsl-studies wear/04_pitting_corrosion). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_enamelColor"><sg:DisplayName>Enamel Colour</sg:DisplayName><sg:Default>0.0065714, 0.0414356, 0.0376357</sg:Default></paramhints>
/// <paramhints name = "c_enamelLightColor"><sg:DisplayName>Enamel Light Colour</sg:DisplayName><sg:Default>0.0432336, 0.132868, 0.100482</sg:Default></paramhints>
/// <paramhints name = "c_steelColor"><sg:DisplayName>Steel Colour</sg:DisplayName><sg:Default>0.342392, 0.330344, 0.273838</sg:Default></paramhints>
/// <paramhints name = "c_rustColor"><sg:DisplayName>Rust Colour</sg:DisplayName><sg:Default>0.0835351, 0.0258429, 0.00956354</sg:Default></paramhints>
/// <paramhints name = "p_rustAmount"><sg:DisplayName>Rust Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.78</sg:Default></paramhints>
/// <paramhints name = "p_pitSize"><sg:DisplayName>Pit Size</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.31</sg:Default></paramhints>
/// <paramhints name = "p_pitDarkness"><sg:DisplayName>Pit Darkness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "p_enamelEdgeHeight"><sg:DisplayName>Enamel Edge Height</sg:DisplayName><sg:Range>-1, 1.5</sg:Range><sg:Default>0.46</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_PittingCorrosion(
    float2 uv, float scale, float resolution, float3 c_enamelColor, float3 c_enamelLightColor, float3 c_steelColor, float3 c_rustColor, float p_rustAmount, float p_pitSize, float p_pitDarkness, float p_enamelEdgeHeight, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_pitting_corrosion_gsp_enamelColor = GlslStudies_LinearToSRGB(c_enamelColor);
    gs_wear_pitting_corrosion_gsp_enamelLightColor = GlslStudies_LinearToSRGB(c_enamelLightColor);
    gs_wear_pitting_corrosion_gsp_steelColor = GlslStudies_LinearToSRGB(c_steelColor);
    gs_wear_pitting_corrosion_gsp_rustColor = GlslStudies_LinearToSRGB(c_rustColor);
    gs_wear_pitting_corrosion_gsp_rustAmount = p_rustAmount;
    gs_wear_pitting_corrosion_gsp_pitSize = p_pitSize;
    gs_wear_pitting_corrosion_gsp_pitDarkness = p_pitDarkness;
    gs_wear_pitting_corrosion_gsp_enamelEdgeHeight = p_enamelEdgeHeight;
    float4 c;
    gs_wear_pitting_corrosion_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
