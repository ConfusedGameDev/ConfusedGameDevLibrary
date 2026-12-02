// GLSL Studies: Shader Graph node for plants/15_strawberry (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/15_strawberry.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/15_strawberry.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.strawberry</sg:ProviderKey>
///     <sg:DisplayName>Strawberry</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Strawberry</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, strawberry, plants</sg:SearchTerms>
///     <sg:Tooltip>Strawberry (glsl-studies plants/15_strawberry). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_skinColor"><sg:DisplayName>Skin Colour</sg:DisplayName><sg:Default>0.848088, 0.0153252, 0.00645074</sg:Default></paramhints>
/// <paramhints name = "c_skinShadeColor"><sg:DisplayName>Skin Shade Colour</sg:DisplayName><sg:Default>0.318547, 0.00147059, 0.00216718</sg:Default></paramhints>
/// <paramhints name = "c_seedColor"><sg:DisplayName>Seed Colour</sg:DisplayName><sg:Default>0.933107, 0.507079, 0.100482</sg:Default></paramhints>
/// <paramhints name = "p_seedRows"><sg:DisplayName>Seed Rows</sg:DisplayName><sg:Range>2, 10</sg:Range><sg:Default>5.25</sg:Default></paramhints>
/// <paramhints name = "p_seedsPerRow"><sg:DisplayName>Seeds Per Row</sg:DisplayName><sg:Range>8, 50</sg:Range><sg:Default>26</sg:Default></paramhints>
/// <paramhints name = "p_pitDepth"><sg:DisplayName>Pit Depth</sg:DisplayName><sg:Range>0, 0.04</sg:Range><sg:Default>0.012</sg:Default></paramhints>
/// <paramhints name = "c_leafColor"><sg:DisplayName>Leaf Colour</sg:DisplayName><sg:Default>0.112805, 0.174728, 0.0134117</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.125967, 0.0757391, 0.0508761</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_Strawberry(
    float2 uv, float scale, float resolution, float3 c_skinColor, float3 c_skinShadeColor, float3 c_seedColor, float p_seedRows, float p_seedsPerRow, float p_pitDepth, float3 c_leafColor, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_strawberry_gsp_skinColor = GlslStudies_LinearToSRGB(c_skinColor);
    gs_plants_strawberry_gsp_skinShadeColor = GlslStudies_LinearToSRGB(c_skinShadeColor);
    gs_plants_strawberry_gsp_seedColor = GlslStudies_LinearToSRGB(c_seedColor);
    gs_plants_strawberry_gsp_seedRows = p_seedRows;
    gs_plants_strawberry_gsp_seedsPerRow = p_seedsPerRow;
    gs_plants_strawberry_gsp_pitDepth = p_pitDepth;
    gs_plants_strawberry_gsp_leafColor = GlslStudies_LinearToSRGB(c_leafColor);
    gs_plants_strawberry_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_strawberry_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
