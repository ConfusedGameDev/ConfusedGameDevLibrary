// GLSL Studies: Shader Graph node for plants/12_birch_bark (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/12_birch_bark.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/12_birch_bark.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.birch_bark</sg:ProviderKey>
///     <sg:DisplayName>Birch Bark</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Birch Bark</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, birch, bark, plants</sg:SearchTerms>
///     <sg:Tooltip>Birch Bark (glsl-studies plants/12_birch_bark). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_barkColor"><sg:DisplayName>Bark Colour</sg:DisplayName><sg:Default>0.890005, 0.868899, 0.748414</sg:Default></paramhints>
/// <paramhints name = "c_barkShadeColor"><sg:DisplayName>Bark Shade Colour</sg:DisplayName><sg:Default>0.462361, 0.393123, 0.263273</sg:Default></paramhints>
/// <paramhints name = "c_lenticelColor"><sg:DisplayName>Lenticel Colour</sg:DisplayName><sg:Default>0.0300741, 0.0232278, 0.0161325</sg:Default></paramhints>
/// <paramhints name = "p_lenticelStrength"><sg:DisplayName>Lenticel Strength</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.73</sg:Default></paramhints>
/// <paramhints name = "p_lenticelLength"><sg:DisplayName>Lenticel Length</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.39</sg:Default></paramhints>
/// <paramhints name = "p_lenticelRows"><sg:DisplayName>Lenticel Rows</sg:DisplayName><sg:Range>4, 40</sg:Range><sg:Default>14</sg:Default></paramhints>
/// <paramhints name = "c_innerBarkColor"><sg:DisplayName>Inner Bark Colour</sg:DisplayName><sg:Default>0.620916, 0.318547, 0.147319</sg:Default></paramhints>
/// <paramhints name = "c_scarColor"><sg:DisplayName>Scar Colour</sg:DisplayName><sg:Default>0.0889815, 0.0508761, 0.0300741</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.11928, 0.125967, 0.0592535</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_BirchBark(
    float2 uv, float scale, float resolution, float3 c_barkColor, float3 c_barkShadeColor, float3 c_lenticelColor, float p_lenticelStrength, float p_lenticelLength, float p_lenticelRows, float3 c_innerBarkColor, float3 c_scarColor, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_birch_bark_gsp_barkColor = GlslStudies_LinearToSRGB(c_barkColor);
    gs_plants_birch_bark_gsp_barkShadeColor = GlslStudies_LinearToSRGB(c_barkShadeColor);
    gs_plants_birch_bark_gsp_lenticelColor = GlslStudies_LinearToSRGB(c_lenticelColor);
    gs_plants_birch_bark_gsp_lenticelStrength = p_lenticelStrength;
    gs_plants_birch_bark_gsp_lenticelLength = p_lenticelLength;
    gs_plants_birch_bark_gsp_lenticelRows = p_lenticelRows;
    gs_plants_birch_bark_gsp_innerBarkColor = GlslStudies_LinearToSRGB(c_innerBarkColor);
    gs_plants_birch_bark_gsp_scarColor = GlslStudies_LinearToSRGB(c_scarColor);
    gs_plants_birch_bark_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_birch_bark_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
