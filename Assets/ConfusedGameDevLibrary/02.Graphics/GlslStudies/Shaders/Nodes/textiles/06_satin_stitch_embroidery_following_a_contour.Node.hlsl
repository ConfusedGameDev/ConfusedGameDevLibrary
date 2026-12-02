// GLSL Studies: Shader Graph node for textiles/06_satin_stitch_embroidery_following_a_contour (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/06_satin_stitch_embroidery_following_a_contour.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/06_satin_stitch_embroidery_following_a_contour.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.satin_stitch_embroidery_following_a_contour</sg:ProviderKey>
///     <sg:DisplayName>Satin Stitch Embroidery Following a Contour</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Satin Stitch Embroidery Following a Contour</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, satin, stitch, embroidery, following, contour, textiles</sg:SearchTerms>
///     <sg:Tooltip>Satin Stitch Embroidery Following a Contour (glsl-studies textiles/06_satin_stitch_embroidery_following_a_contour). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_leafOneColor"><sg:DisplayName>Lower Leaf Colour</sg:DisplayName><sg:Default>0.367246, 0.0469642, 0.0196066</sg:Default></paramhints>
/// <paramhints name = "c_leafTwoColor"><sg:DisplayName>Middle Leaf Colour</sg:DisplayName><sg:Default>0.570482, 0.147319, 0.0363065</sg:Default></paramhints>
/// <paramhints name = "c_leafThreeColor"><sg:DisplayName>Upper Leaf Colour</sg:DisplayName><sg:Default>0.342392, 0.0782883, 0.024515</sg:Default></paramhints>
/// <paramhints name = "c_sheenColor"><sg:DisplayName>Silk Sheen Colour</sg:DisplayName><sg:Default>0.0835351, 0.0549717, 0.024515</sg:Default></paramhints>
/// <paramhints name = "c_stemColor"><sg:DisplayName>Stem Colour</sg:DisplayName><sg:Default>0.125967, 0.178868, 0.0637238</sg:Default></paramhints>
/// <paramhints name = "c_clothColor"><sg:DisplayName>Cloth Colour</sg:DisplayName><sg:Default>0.284647, 0.2957, 0.195994</sg:Default></paramhints>
/// <paramhints name = "p_stitchDensity"><sg:DisplayName>Stitch Density</sg:DisplayName><sg:Range>10, 70</sg:Range><sg:Default>33</sg:Default></paramhints>
/// <paramhints name = "p_leafWidth"><sg:DisplayName>Leaf Width</sg:DisplayName><sg:Range>0.1, 0.4</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_SatinStitchEmbroideryFollowingAContour(
    float2 uv, float scale, float resolution, float3 c_leafOneColor, float3 c_leafTwoColor, float3 c_leafThreeColor, float3 c_sheenColor, float3 c_stemColor, float3 c_clothColor, float p_stitchDensity, float p_leafWidth, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_satin_stitch_embroidery_following_a_contour_gsp_leafOneColor = GlslStudies_LinearToSRGB(c_leafOneColor);
    gs_textiles_satin_stitch_embroidery_following_a_contour_gsp_leafTwoColor = GlslStudies_LinearToSRGB(c_leafTwoColor);
    gs_textiles_satin_stitch_embroidery_following_a_contour_gsp_leafThreeColor = GlslStudies_LinearToSRGB(c_leafThreeColor);
    gs_textiles_satin_stitch_embroidery_following_a_contour_gsp_sheenColor = GlslStudies_LinearToSRGB(c_sheenColor);
    gs_textiles_satin_stitch_embroidery_following_a_contour_gsp_stemColor = GlslStudies_LinearToSRGB(c_stemColor);
    gs_textiles_satin_stitch_embroidery_following_a_contour_gsp_clothColor = GlslStudies_LinearToSRGB(c_clothColor);
    gs_textiles_satin_stitch_embroidery_following_a_contour_gsp_stitchDensity = p_stitchDensity;
    gs_textiles_satin_stitch_embroidery_following_a_contour_gsp_leafWidth = p_leafWidth;
    float4 c;
    gs_textiles_satin_stitch_embroidery_following_a_contour_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
