// GLSL Studies: Shader Graph node for textiles/11_unraveling_knit_with_a_dropped_stitch (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/11_unraveling_knit_with_a_dropped_stitch.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/11_unraveling_knit_with_a_dropped_stitch.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.unraveling_knit_with_a_dropped_stitch</sg:ProviderKey>
///     <sg:DisplayName>Unraveling Knit with a Dropped Stitch</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Unraveling Knit with a Dropped Stitch</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, unraveling, knit, dropped, stitch, textiles</sg:SearchTerms>
///     <sg:Tooltip>Unraveling Knit with a Dropped Stitch (glsl-studies textiles/11_unraveling_knit_with_a_dropped_stitch). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_woolColor"><sg:DisplayName>Wool Colour</sg:DisplayName><sg:Default>0.729347, 0.380056, 0.162647</sg:Default></paramhints>
/// <paramhints name = "c_woolShadeColor"><sg:DisplayName>Wool Shade Colour</sg:DisplayName><sg:Default>0.380056, 0.11928, 0.0488973</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0232278, 0.0184785, 0.0184785</sg:Default></paramhints>
/// <paramhints name = "p_yarnThickness"><sg:DisplayName>Yarn Thickness</sg:DisplayName><sg:Range>0.1, 0.24</sg:Range><sg:Default>0.174</sg:Default></paramhints>
/// <paramhints name = "p_ladderThickness"><sg:DisplayName>Ladder Strand Thickness</sg:DisplayName><sg:Range>0.05, 0.16</sg:Range><sg:Default>0.109</sg:Default></paramhints>
/// <paramhints name = "p_ladderSpread"><sg:DisplayName>Ladder Spread</sg:DisplayName><sg:Range>0, 0.45</sg:Range><sg:Default>0.205</sg:Default></paramhints>
/// <paramhints name = "p_heatherStrength"><sg:DisplayName>Heather Strength</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_UnravelingKnitWithADroppedStitch(
    float2 uv, float scale, float resolution, float3 c_woolColor, float3 c_woolShadeColor, float3 c_backgroundColor, float p_yarnThickness, float p_ladderThickness, float p_ladderSpread, float p_heatherStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_unraveling_knit_with_a_dropped_stitch_gsp_woolColor = GlslStudies_LinearToSRGB(c_woolColor);
    gs_textiles_unraveling_knit_with_a_dropped_stitch_gsp_woolShadeColor = GlslStudies_LinearToSRGB(c_woolShadeColor);
    gs_textiles_unraveling_knit_with_a_dropped_stitch_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_textiles_unraveling_knit_with_a_dropped_stitch_gsp_yarnThickness = p_yarnThickness;
    gs_textiles_unraveling_knit_with_a_dropped_stitch_gsp_ladderThickness = p_ladderThickness;
    gs_textiles_unraveling_knit_with_a_dropped_stitch_gsp_ladderSpread = p_ladderSpread;
    gs_textiles_unraveling_knit_with_a_dropped_stitch_gsp_heatherStrength = p_heatherStrength;
    float4 c;
    gs_textiles_unraveling_knit_with_a_dropped_stitch_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
