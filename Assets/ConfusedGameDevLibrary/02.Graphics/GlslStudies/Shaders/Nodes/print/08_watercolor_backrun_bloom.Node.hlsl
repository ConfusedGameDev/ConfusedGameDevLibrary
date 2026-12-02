// GLSL Studies: Shader Graph node for print/08_watercolor_backrun_bloom (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/08_watercolor_backrun_bloom.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/08_watercolor_backrun_bloom.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.watercolor_backrun_bloom</sg:ProviderKey>
///     <sg:DisplayName>Watercolor Backrun Bloom</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Watercolor Backrun Bloom</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, watercolor, backrun, bloom, print</sg:SearchTerms>
///     <sg:Tooltip>Watercolor Backrun Bloom (glsl-studies print/08_watercolor_backrun_bloom). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.911408, 0.797343, 0.638283</sg:Default></paramhints>
/// <paramhints name = "p_paperRoughness"><sg:DisplayName>Paper Roughness</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "p_washDensity"><sg:DisplayName>Wash Density</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.68</sg:Default></paramhints>
/// <paramhints name = "p_bloomClearing"><sg:DisplayName>Bloom Clearing</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.87</sg:Default></paramhints>
/// <paramhints name = "p_edgeDarkness"><sg:DisplayName>Bloom Edge Darkness</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.58</sg:Default></paramhints>
/// <paramhints name = "p_tideLineStrength"><sg:DisplayName>Tide Line Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.28</sg:Default></paramhints>
/// <paramhints name = "p_bloomWarp"><sg:DisplayName>Bloom Edge Warp</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.13</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_WatercolorBackrunBloom(
    float2 uv, float scale, float resolution, float3 c_paperColor, float p_paperRoughness, float p_washDensity, float p_bloomClearing, float p_edgeDarkness, float p_tideLineStrength, float p_bloomWarp, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_watercolor_backrun_bloom_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_watercolor_backrun_bloom_gsp_paperRoughness = p_paperRoughness;
    gs_print_watercolor_backrun_bloom_gsp_washDensity = p_washDensity;
    gs_print_watercolor_backrun_bloom_gsp_bloomClearing = p_bloomClearing;
    gs_print_watercolor_backrun_bloom_gsp_edgeDarkness = p_edgeDarkness;
    gs_print_watercolor_backrun_bloom_gsp_tideLineStrength = p_tideLineStrength;
    gs_print_watercolor_backrun_bloom_gsp_bloomWarp = p_bloomWarp;
    float4 c;
    gs_print_watercolor_backrun_bloom_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
