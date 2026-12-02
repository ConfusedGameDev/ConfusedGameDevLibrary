// GLSL Studies: Shader Graph node for plants/01_bark_lenticels (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/01_bark_lenticels.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/01_bark_lenticels.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.bark_lenticels</sg:ProviderKey>
///     <sg:DisplayName>Bark Lenticels</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Bark Lenticels</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, bark, lenticels, plants</sg:SearchTerms>
///     <sg:Tooltip>Bark Lenticels (glsl-studies plants/01_bark_lenticels). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_barkColor"><sg:DisplayName>Bark Colour</sg:DisplayName><sg:Default>0.273838, 0.0929139, 0.0488973</sg:Default></paramhints>
/// <paramhints name = "c_barkShadeColor"><sg:DisplayName>Bark Shade Colour</sg:DisplayName><sg:Default>0.0592535, 0.0163381, 0.0100228</sg:Default></paramhints>
/// <paramhints name = "c_corkColor"><sg:DisplayName>Cork Colour</sg:DisplayName><sg:Default>0.538236, 0.284647, 0.132868</sg:Default></paramhints>
/// <paramhints name = "p_lenticelRows"><sg:DisplayName>Lenticel Rows</sg:DisplayName><sg:Range>1.5, 15</sg:Range><sg:Default>5.7</sg:Default></paramhints>
/// <paramhints name = "p_lenticelLength"><sg:DisplayName>Lenticel Length</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.62</sg:Default></paramhints>
/// <paramhints name = "p_lenticelOpening"><sg:DisplayName>Lenticel Opening</sg:DisplayName><sg:Range>0, 0.25</sg:Range><sg:Default>0.086</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.354692, 0.420033, 0.306999</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_BarkLenticels(
    float2 uv, float scale, float resolution, float3 c_barkColor, float3 c_barkShadeColor, float3 c_corkColor, float p_lenticelRows, float p_lenticelLength, float p_lenticelOpening, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_bark_lenticels_gsp_barkColor = GlslStudies_LinearToSRGB(c_barkColor);
    gs_plants_bark_lenticels_gsp_barkShadeColor = GlslStudies_LinearToSRGB(c_barkShadeColor);
    gs_plants_bark_lenticels_gsp_corkColor = GlslStudies_LinearToSRGB(c_corkColor);
    gs_plants_bark_lenticels_gsp_lenticelRows = p_lenticelRows;
    gs_plants_bark_lenticels_gsp_lenticelLength = p_lenticelLength;
    gs_plants_bark_lenticels_gsp_lenticelOpening = p_lenticelOpening;
    gs_plants_bark_lenticels_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_bark_lenticels_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
