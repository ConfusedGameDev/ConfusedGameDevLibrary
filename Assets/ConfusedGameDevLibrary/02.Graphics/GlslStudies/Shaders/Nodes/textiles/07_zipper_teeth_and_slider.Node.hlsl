// GLSL Studies: Shader Graph node for textiles/07_zipper_teeth_and_slider (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/07_zipper_teeth_and_slider.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/07_zipper_teeth_and_slider.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.zipper_teeth_and_slider</sg:ProviderKey>
///     <sg:DisplayName>Zipper Teeth and Slider</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Zipper Teeth and Slider</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, zipper, teeth, slider, textiles</sg:SearchTerms>
///     <sg:Tooltip>Zipper Teeth and Slider (glsl-studies textiles/07_zipper_teeth_and_slider). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_denimColor"><sg:DisplayName>Denim Colour</sg:DisplayName><sg:Default>0.0300741, 0.0683849, 0.106539</sg:Default></paramhints>
/// <paramhints name = "c_tapeColor"><sg:DisplayName>Tape Colour</sg:DisplayName><sg:Default>0.0592535, 0.0835351, 0.0835351</sg:Default></paramhints>
/// <paramhints name = "c_stitchColor"><sg:DisplayName>Stitch Colour</sg:DisplayName><sg:Default>0.570482, 0.284647, 0.0835351</sg:Default></paramhints>
/// <paramhints name = "c_metalColor"><sg:DisplayName>Metal Colour</sg:DisplayName><sg:Default>0.132868, 0.0772627, 0.0321777</sg:Default></paramhints>
/// <paramhints name = "c_metalHighlightColor"><sg:DisplayName>Metal Highlight Colour</sg:DisplayName><sg:Default>0.284647, 0.214041, 0.112805</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0137826, 0.0108164, 0.00897061</sg:Default></paramhints>
/// <paramhints name = "p_openingSpread"><sg:DisplayName>Opening Spread</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_ZipperTeethAndSlider(
    float2 uv, float scale, float resolution, float3 c_denimColor, float3 c_tapeColor, float3 c_stitchColor, float3 c_metalColor, float3 c_metalHighlightColor, float3 c_backgroundColor, float p_openingSpread, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_zipper_teeth_and_slider_gsp_denimColor = GlslStudies_LinearToSRGB(c_denimColor);
    gs_textiles_zipper_teeth_and_slider_gsp_tapeColor = GlslStudies_LinearToSRGB(c_tapeColor);
    gs_textiles_zipper_teeth_and_slider_gsp_stitchColor = GlslStudies_LinearToSRGB(c_stitchColor);
    gs_textiles_zipper_teeth_and_slider_gsp_metalColor = GlslStudies_LinearToSRGB(c_metalColor);
    gs_textiles_zipper_teeth_and_slider_gsp_metalHighlightColor = GlslStudies_LinearToSRGB(c_metalHighlightColor);
    gs_textiles_zipper_teeth_and_slider_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_textiles_zipper_teeth_and_slider_gsp_openingSpread = p_openingSpread;
    float4 c;
    gs_textiles_zipper_teeth_and_slider_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
