// GLSL Studies: Shader Graph node for plants/02_overlapping_bud_scales (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/02_overlapping_bud_scales.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/02_overlapping_bud_scales.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.overlapping_bud_scales</sg:ProviderKey>
///     <sg:DisplayName>Overlapping Bud Scales</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Overlapping Bud Scales</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, overlapping, bud, scales, plants</sg:SearchTerms>
///     <sg:Tooltip>Overlapping Bud Scales (glsl-studies plants/02_overlapping_bud_scales). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_scaleColor"><sg:DisplayName>Scale Colour</sg:DisplayName><sg:Default>0.306999, 0.0524922, 0.0113095</sg:Default></paramhints>
/// <paramhints name = "c_scaleShadeColor"><sg:DisplayName>Scale Shade Colour</sg:DisplayName><sg:Default>0.0450764, 0.00609654, 0.00286378</sg:Default></paramhints>
/// <paramhints name = "c_scaleEdgeColor"><sg:DisplayName>Scale Edge Colour</sg:DisplayName><sg:Default>0.284647, 0.0782883, 0.0214934</sg:Default></paramhints>
/// <paramhints name = "p_scaleEdgeStrength"><sg:DisplayName>Scale Edge Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.72</sg:Default></paramhints>
/// <paramhints name = "p_outerScaleWidth"><sg:DisplayName>Outer Scale Width</sg:DisplayName><sg:Range>0.5, 2</sg:Range><sg:Default>1.26</sg:Default></paramhints>
/// <paramhints name = "c_twigColor"><sg:DisplayName>Twig Colour</sg:DisplayName><sg:Default>0.263273, 0.170645, 0.0782883</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.420033, 0.342392, 0.214041</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_OverlappingBudScales(
    float2 uv, float scale, float resolution, float3 c_scaleColor, float3 c_scaleShadeColor, float3 c_scaleEdgeColor, float p_scaleEdgeStrength, float p_outerScaleWidth, float3 c_twigColor, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_overlapping_bud_scales_gsp_scaleColor = GlslStudies_LinearToSRGB(c_scaleColor);
    gs_plants_overlapping_bud_scales_gsp_scaleShadeColor = GlslStudies_LinearToSRGB(c_scaleShadeColor);
    gs_plants_overlapping_bud_scales_gsp_scaleEdgeColor = GlslStudies_LinearToSRGB(c_scaleEdgeColor);
    gs_plants_overlapping_bud_scales_gsp_scaleEdgeStrength = p_scaleEdgeStrength;
    gs_plants_overlapping_bud_scales_gsp_outerScaleWidth = p_outerScaleWidth;
    gs_plants_overlapping_bud_scales_gsp_twigColor = GlslStudies_LinearToSRGB(c_twigColor);
    gs_plants_overlapping_bud_scales_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_overlapping_bud_scales_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
