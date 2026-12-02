// GLSL Studies: Shader Graph node for textiles/14_chainmail (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/14_chainmail.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/14_chainmail.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.chainmail</sg:ProviderKey>
///     <sg:DisplayName>Chainmail</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Chainmail</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, chainmail, textiles</sg:SearchTerms>
///     <sg:Tooltip>Chainmail (glsl-studies textiles/14_chainmail). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_steelColor"><sg:DisplayName>Steel Colour</sg:DisplayName><sg:Default>0.0683849, 0.0757391, 0.0717623</sg:Default></paramhints>
/// <paramhints name = "c_steelHighlightColor"><sg:DisplayName>Steel Highlight Colour</sg:DisplayName><sg:Default>0.25295, 0.2957, 0.306999</sg:Default></paramhints>
/// <paramhints name = "c_rivetColor"><sg:DisplayName>Rivet Colour</sg:DisplayName><sg:Default>0.306999, 0.154872, 0.0508761</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0946296, 0.0504767, 0.0294883</sg:Default></paramhints>
/// <paramhints name = "p_wireGauge"><sg:DisplayName>Wire Gauge</sg:DisplayName><sg:Range>0.06, 0.18</sg:Range><sg:Default>0.115</sg:Default></paramhints>
/// <paramhints name = "p_pitting"><sg:DisplayName>Pitting</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_Chainmail(
    float2 uv, float scale, float resolution, float3 c_steelColor, float3 c_steelHighlightColor, float3 c_rivetColor, float3 c_backgroundColor, float p_wireGauge, float p_pitting, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_chainmail_gsp_steelColor = GlslStudies_LinearToSRGB(c_steelColor);
    gs_textiles_chainmail_gsp_steelHighlightColor = GlslStudies_LinearToSRGB(c_steelHighlightColor);
    gs_textiles_chainmail_gsp_rivetColor = GlslStudies_LinearToSRGB(c_rivetColor);
    gs_textiles_chainmail_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_textiles_chainmail_gsp_wireGauge = p_wireGauge;
    gs_textiles_chainmail_gsp_pitting = p_pitting;
    float4 c;
    gs_textiles_chainmail_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
