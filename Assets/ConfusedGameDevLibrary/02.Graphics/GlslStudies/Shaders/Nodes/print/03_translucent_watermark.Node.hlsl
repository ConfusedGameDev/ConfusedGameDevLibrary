// GLSL Studies: Shader Graph node for print/03_translucent_watermark (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/03_translucent_watermark.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/03_translucent_watermark.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.translucent_watermark</sg:ProviderKey>
///     <sg:DisplayName>Translucent Watermark</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Translucent Watermark</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, translucent, watermark, print</sg:SearchTerms>
///     <sg:Tooltip>Translucent Watermark (glsl-studies print/03_translucent_watermark). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.046583, 0.0318721, 0.0180381</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.00542287, 0.00564232, 0.00575395</sg:Default></paramhints>
/// <paramhints name = "c_lightboxColor"><sg:DisplayName>Lightbox Colour</sg:DisplayName><sg:Default>0.787412, 0.650607, 0.360937</sg:Default></paramhints>
/// <paramhints name = "p_paperDensity"><sg:DisplayName>Paper Density</sg:DisplayName><sg:Range>0.4, 2.5</sg:Range><sg:Default>1.26</sg:Default></paramhints>
/// <paramhints name = "p_laidLineStrength"><sg:DisplayName>Laid Line Strength</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.135</sg:Default></paramhints>
/// <paramhints name = "p_chainLineStrength"><sg:DisplayName>Chain Line Strength</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.235</sg:Default></paramhints>
/// <paramhints name = "p_watermarkStrength"><sg:DisplayName>Watermark Strength</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.545</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_TranslucentWatermark(
    float2 uv, float scale, float resolution, float time, float3 c_paperColor, float3 c_backgroundColor, float3 c_lightboxColor, float p_paperDensity, float p_laidLineStrength, float p_chainLineStrength, float p_watermarkStrength, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_translucent_watermark_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_translucent_watermark_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_print_translucent_watermark_gsp_lightboxColor = GlslStudies_LinearToSRGB(c_lightboxColor);
    gs_print_translucent_watermark_gsp_paperDensity = p_paperDensity;
    gs_print_translucent_watermark_gsp_laidLineStrength = p_laidLineStrength;
    gs_print_translucent_watermark_gsp_chainLineStrength = p_chainLineStrength;
    gs_print_translucent_watermark_gsp_watermarkStrength = p_watermarkStrength;
    float4 c;
    gs_print_translucent_watermark_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
