// GLSL Studies: Shader Graph node for plants/13_pine_bark_plates (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/13_pine_bark_plates.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/13_pine_bark_plates.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.pine_bark_plates</sg:ProviderKey>
///     <sg:DisplayName>Pine Bark Plates</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Pine Bark Plates</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, pine, bark, plates, plants</sg:SearchTerms>
///     <sg:Tooltip>Pine Bark Plates (glsl-studies plants/13_pine_bark_plates). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_barkColor"><sg:DisplayName>Bark Colour</sg:DisplayName><sg:Default>0.447988, 0.157956, 0.0492894</sg:Default></paramhints>
/// <paramhints name = "c_barkShadeColor"><sg:DisplayName>Bark Shade Colour</sg:DisplayName><sg:Default>0.132868, 0.0450764, 0.020774</sg:Default></paramhints>
/// <paramhints name = "c_freshFlakeColor"><sg:DisplayName>Fresh Flake Colour</sg:DisplayName><sg:Default>0.367246, 0.0660303, 0.0163381</sg:Default></paramhints>
/// <paramhints name = "c_creviceColor"><sg:DisplayName>Crevice Colour</sg:DisplayName><sg:Default>0.073239, 0.0239953, 0.0104947</sg:Default></paramhints>
/// <paramhints name = "p_plateColumns"><sg:DisplayName>Plate Columns</sg:DisplayName><sg:Range>1, 8</sg:Range><sg:Default>3.15</sg:Default></paramhints>
/// <paramhints name = "p_plateRows"><sg:DisplayName>Plate Rows</sg:DisplayName><sg:Range>0.5, 5</sg:Range><sg:Default>1.63</sg:Default></paramhints>
/// <paramhints name = "p_crackWidth"><sg:DisplayName>Crack Width</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.039</sg:Default></paramhints>
/// <paramhints name = "p_flakingAmount"><sg:DisplayName>Flaking Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.26</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_PineBarkPlates(
    float2 uv, float scale, float resolution, float3 c_barkColor, float3 c_barkShadeColor, float3 c_freshFlakeColor, float3 c_creviceColor, float p_plateColumns, float p_plateRows, float p_crackWidth, float p_flakingAmount, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_pine_bark_plates_gsp_barkColor = GlslStudies_LinearToSRGB(c_barkColor);
    gs_plants_pine_bark_plates_gsp_barkShadeColor = GlslStudies_LinearToSRGB(c_barkShadeColor);
    gs_plants_pine_bark_plates_gsp_freshFlakeColor = GlslStudies_LinearToSRGB(c_freshFlakeColor);
    gs_plants_pine_bark_plates_gsp_creviceColor = GlslStudies_LinearToSRGB(c_creviceColor);
    gs_plants_pine_bark_plates_gsp_plateColumns = p_plateColumns;
    gs_plants_pine_bark_plates_gsp_plateRows = p_plateRows;
    gs_plants_pine_bark_plates_gsp_crackWidth = p_crackWidth;
    gs_plants_pine_bark_plates_gsp_flakingAmount = p_flakingAmount;
    float4 c;
    gs_plants_pine_bark_plates_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
