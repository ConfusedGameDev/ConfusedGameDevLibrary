// GLSL Studies: Shader Graph node for wear/12_rust_spread (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/12_rust_spread.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/12_rust_spread.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.rust_spread</sg:ProviderKey>
///     <sg:DisplayName>Rust Spread</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Rust Spread</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, rust, spread, wear</sg:SearchTerms>
///     <sg:Tooltip>Rust Spread (glsl-studies wear/12_rust_spread). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paintColor"><sg:DisplayName>Paint Colour</sg:DisplayName><sg:Default>0.125967, 0.210357, 0.165023</sg:Default></paramhints>
/// <paramhints name = "c_paintLightColor"><sg:DisplayName>Paint Light Colour</sg:DisplayName><sg:Default>0.204902, 0.281379, 0.205805</sg:Default></paramhints>
/// <paramhints name = "c_rustDarkColor"><sg:DisplayName>Rust Dark Colour</sg:DisplayName><sg:Default>0.024515, 0.00911677, 0.00621331</sg:Default></paramhints>
/// <paramhints name = "c_rustColor"><sg:DisplayName>Rust Colour</sg:DisplayName><sg:Default>0.335133, 0.0808869, 0.0203023</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0819402, 0.144359, 0.121264</sg:Default></paramhints>
/// <paramhints name = "p_rustSpread"><sg:DisplayName>Rust Spread</sg:DisplayName><sg:Range>-0.1, 0.4</sg:Range><sg:Default>0.049</sg:Default></paramhints>
/// <paramhints name = "p_rustEdgeRoughness"><sg:DisplayName>Rust Edge Roughness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.38</sg:Default></paramhints>
/// <paramhints name = "p_pitting"><sg:DisplayName>Pitting Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.47</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_RustSpread(
    float2 uv, float scale, float resolution, float time, float3 c_paintColor, float3 c_paintLightColor, float3 c_rustDarkColor, float3 c_rustColor, float3 c_backgroundColor, float p_rustSpread, float p_rustEdgeRoughness, float p_pitting, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_rust_spread_gsp_paintColor = GlslStudies_LinearToSRGB(c_paintColor);
    gs_wear_rust_spread_gsp_paintLightColor = GlslStudies_LinearToSRGB(c_paintLightColor);
    gs_wear_rust_spread_gsp_rustDarkColor = GlslStudies_LinearToSRGB(c_rustDarkColor);
    gs_wear_rust_spread_gsp_rustColor = GlslStudies_LinearToSRGB(c_rustColor);
    gs_wear_rust_spread_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_wear_rust_spread_gsp_rustSpread = p_rustSpread;
    gs_wear_rust_spread_gsp_rustEdgeRoughness = p_rustEdgeRoughness;
    gs_wear_rust_spread_gsp_pitting = p_pitting;
    float4 c;
    gs_wear_rust_spread_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
