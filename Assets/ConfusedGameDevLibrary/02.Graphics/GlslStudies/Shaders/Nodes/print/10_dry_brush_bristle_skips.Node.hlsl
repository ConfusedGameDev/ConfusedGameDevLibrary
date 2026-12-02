// GLSL Studies: Shader Graph node for print/10_dry_brush_bristle_skips (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies print/lib/10_dry_brush_bristle_skips.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/print/10_dry_brush_bristle_skips.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.print.dry_brush_bristle_skips</sg:ProviderKey>
///     <sg:DisplayName>Dry Brush Bristle Skips</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Print</sg:SearchCategory>
///     <sg:SearchName>Dry Brush Bristle Skips</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, dry, brush, bristle, skips, print</sg:SearchTerms>
///     <sg:Tooltip>Dry Brush Bristle Skips (glsl-studies print/10_dry_brush_bristle_skips). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_paperColor"><sg:DisplayName>Paper Colour</sg:DisplayName><sg:Default>0.856377, 0.758055, 0.565575</sg:Default></paramhints>
/// <paramhints name = "p_paperRoughness"><sg:DisplayName>Paper Roughness</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1.22</sg:Default></paramhints>
/// <paramhints name = "c_paintColor"><sg:DisplayName>Paint Colour</sg:DisplayName><sg:Default>0.00719441, 0.0219809, 0.031266</sg:Default></paramhints>
/// <paramhints name = "c_bristleColor"><sg:DisplayName>Bristle Colour</sg:DisplayName><sg:Default>0.420033, 0.204902, 0.0707876</sg:Default></paramhints>
/// <paramhints name = "p_dryness"><sg:DisplayName>Dryness</sg:DisplayName><sg:Range>0.1, 0.6</sg:Range><sg:Default>0.41</sg:Default></paramhints>
/// <paramhints name = "p_bristleDensity"><sg:DisplayName>Bristle Density</sg:DisplayName><sg:Range>20, 200</sg:Range><sg:Default>75</sg:Default></paramhints>
/// <paramhints name = "p_underlayerStrength"><sg:DisplayName>Ochre Underlayer Strength</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.96</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Print_DryBrushBristleSkips(
    float2 uv, float scale, float resolution, float3 c_paperColor, float p_paperRoughness, float3 c_paintColor, float3 c_bristleColor, float p_dryness, float p_bristleDensity, float p_underlayerStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_print_dry_brush_bristle_skips_gsp_paperColor = GlslStudies_LinearToSRGB(c_paperColor);
    gs_print_dry_brush_bristle_skips_gsp_paperRoughness = p_paperRoughness;
    gs_print_dry_brush_bristle_skips_gsp_paintColor = GlslStudies_LinearToSRGB(c_paintColor);
    gs_print_dry_brush_bristle_skips_gsp_bristleColor = GlslStudies_LinearToSRGB(c_bristleColor);
    gs_print_dry_brush_bristle_skips_gsp_dryness = p_dryness;
    gs_print_dry_brush_bristle_skips_gsp_bristleDensity = p_bristleDensity;
    gs_print_dry_brush_bristle_skips_gsp_underlayerStrength = p_underlayerStrength;
    float4 c;
    gs_print_dry_brush_bristle_skips_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
