// GLSL Studies: Shader Graph node for wear/11_lint_trapped_along_a_seam (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/11_lint_trapped_along_a_seam.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/11_lint_trapped_along_a_seam.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.lint_trapped_along_a_seam</sg:ProviderKey>
///     <sg:DisplayName>Lint Trapped along a Seam</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Lint Trapped along a Seam</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, lint, trapped, seam, wear</sg:SearchTerms>
///     <sg:Tooltip>Lint Trapped along a Seam (glsl-studies wear/11_lint_trapped_along_a_seam). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_clothColor"><sg:DisplayName>Cloth Colour</sg:DisplayName><sg:Default>0.0425091, 0.0767529, 0.0884278</sg:Default></paramhints>
/// <paramhints name = "c_clothWarpColor"><sg:DisplayName>Cloth Warp Colour</sg:DisplayName><sg:Default>0.00911677, 0.0321777, 0.0570892</sg:Default></paramhints>
/// <paramhints name = "c_stitchColor"><sg:DisplayName>Stitch Colour</sg:DisplayName><sg:Default>0.587016, 0.25295, 0.056662</sg:Default></paramhints>
/// <paramhints name = "c_lintColor"><sg:DisplayName>Lint Colour</sg:DisplayName><sg:Default>0.710566, 0.64179, 0.447988</sg:Default></paramhints>
/// <paramhints name = "c_lintShadeColor"><sg:DisplayName>Lint Shade Colour</sg:DisplayName><sg:Default>0.073239, 0.121264, 0.12733</sg:Default></paramhints>
/// <paramhints name = "p_clumpSize"><sg:DisplayName>Lint Clump Size</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.067</sg:Default></paramhints>
/// <paramhints name = "p_fibreLength"><sg:DisplayName>Fibre Length</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1.34</sg:Default></paramhints>
/// <paramhints name = "p_fibreCurl"><sg:DisplayName>Fibre Curl</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_LintTrappedAlongASeam(
    float2 uv, float scale, float resolution, float3 c_clothColor, float3 c_clothWarpColor, float3 c_stitchColor, float3 c_lintColor, float3 c_lintShadeColor, float p_clumpSize, float p_fibreLength, float p_fibreCurl, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_lint_trapped_along_a_seam_gsp_clothColor = GlslStudies_LinearToSRGB(c_clothColor);
    gs_wear_lint_trapped_along_a_seam_gsp_clothWarpColor = GlslStudies_LinearToSRGB(c_clothWarpColor);
    gs_wear_lint_trapped_along_a_seam_gsp_stitchColor = GlslStudies_LinearToSRGB(c_stitchColor);
    gs_wear_lint_trapped_along_a_seam_gsp_lintColor = GlslStudies_LinearToSRGB(c_lintColor);
    gs_wear_lint_trapped_along_a_seam_gsp_lintShadeColor = GlslStudies_LinearToSRGB(c_lintShadeColor);
    gs_wear_lint_trapped_along_a_seam_gsp_clumpSize = p_clumpSize;
    gs_wear_lint_trapped_along_a_seam_gsp_fibreLength = p_fibreLength;
    gs_wear_lint_trapped_along_a_seam_gsp_fibreCurl = p_fibreCurl;
    float4 c;
    gs_wear_lint_trapped_along_a_seam_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
