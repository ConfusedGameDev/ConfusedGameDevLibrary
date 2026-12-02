// GLSL Studies: Shader Graph node for textiles/09_quilted_batting_between_stitches (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/09_quilted_batting_between_stitches.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/09_quilted_batting_between_stitches.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.quilted_batting_between_stitches</sg:ProviderKey>
///     <sg:DisplayName>Quilted Batting between Stitches</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Quilted Batting between Stitches</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, quilted, batting, stitches, textiles</sg:SearchTerms>
///     <sg:Tooltip>Quilted Batting between Stitches (glsl-studies textiles/09_quilted_batting_between_stitches). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_topClothColor"><sg:DisplayName>Top Cloth Colour</sg:DisplayName><sg:Default>0.0549717, 0.204902, 0.195994</sg:Default></paramhints>
/// <paramhints name = "c_stitchColor"><sg:DisplayName>Stitch Colour</sg:DisplayName><sg:Default>0.67386, 0.554222, 0.2957</sg:Default></paramhints>
/// <paramhints name = "c_battingColor"><sg:DisplayName>Batting Colour</sg:DisplayName><sg:Default>0.748414, 0.692071, 0.477</sg:Default></paramhints>
/// <paramhints name = "c_backingColor"><sg:DisplayName>Backing Colour</sg:DisplayName><sg:Default>0.0889815, 0.147319, 0.100482</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.178868, 0.120601, 0.073239</sg:Default></paramhints>
/// <paramhints name = "p_loft"><sg:DisplayName>Loft</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.165</sg:Default></paramhints>
/// <paramhints name = "p_quiltingDensity"><sg:DisplayName>Quilting Density</sg:DisplayName><sg:Range>0.8, 3</sg:Range><sg:Default>1.53</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_QuiltedBattingBetweenStitches(
    float2 uv, float scale, float resolution, float3 c_topClothColor, float3 c_stitchColor, float3 c_battingColor, float3 c_backingColor, float3 c_backgroundColor, float p_loft, float p_quiltingDensity, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_quilted_batting_between_stitches_gsp_topClothColor = GlslStudies_LinearToSRGB(c_topClothColor);
    gs_textiles_quilted_batting_between_stitches_gsp_stitchColor = GlslStudies_LinearToSRGB(c_stitchColor);
    gs_textiles_quilted_batting_between_stitches_gsp_battingColor = GlslStudies_LinearToSRGB(c_battingColor);
    gs_textiles_quilted_batting_between_stitches_gsp_backingColor = GlslStudies_LinearToSRGB(c_backingColor);
    gs_textiles_quilted_batting_between_stitches_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_textiles_quilted_batting_between_stitches_gsp_loft = p_loft;
    gs_textiles_quilted_batting_between_stitches_gsp_quiltingDensity = p_quiltingDensity;
    float4 c;
    gs_textiles_quilted_batting_between_stitches_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
