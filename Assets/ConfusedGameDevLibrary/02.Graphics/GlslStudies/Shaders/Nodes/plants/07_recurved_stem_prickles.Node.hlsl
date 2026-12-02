// GLSL Studies: Shader Graph node for plants/07_recurved_stem_prickles (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/07_recurved_stem_prickles.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/07_recurved_stem_prickles.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.recurved_stem_prickles</sg:ProviderKey>
///     <sg:DisplayName>Recurved Stem Prickles</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Recurved Stem Prickles</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, recurved, stem, prickles, plants</sg:SearchTerms>
///     <sg:Tooltip>Recurved Stem Prickles (glsl-studies plants/07_recurved_stem_prickles). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_prickleColor"><sg:DisplayName>Prickle Colour</sg:DisplayName><sg:Default>0.354692, 0.0929139, 0.0389928</sg:Default></paramhints>
/// <paramhints name = "c_prickleShadeColor"><sg:DisplayName>Prickle Shade Colour</sg:DisplayName><sg:Default>0.125967, 0.0266593, 0.014542</sg:Default></paramhints>
/// <paramhints name = "c_prickleTipColor"><sg:DisplayName>Prickle Tip Colour</sg:DisplayName><sg:Default>0.112805, 0.0462037, 0.0203023</sg:Default></paramhints>
/// <paramhints name = "p_prickleSize"><sg:DisplayName>Prickle Size</sg:DisplayName><sg:Range>0.2, 1.5</sg:Range><sg:Default>0.72</sg:Default></paramhints>
/// <paramhints name = "c_stemColor"><sg:DisplayName>Stem Colour</sg:DisplayName><sg:Default>0.2957, 0.301319, 0.0610189</sg:Default></paramhints>
/// <paramhints name = "c_blushColor"><sg:DisplayName>Blush Colour</sg:DisplayName><sg:Default>0.263273, 0.0562366, 0.0269347</sg:Default></paramhints>
/// <paramhints name = "p_blushAmount"><sg:DisplayName>Blush Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.72</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.380056, 0.339962, 0.163437</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_RecurvedStemPrickles(
    float2 uv, float scale, float resolution, float3 c_prickleColor, float3 c_prickleShadeColor, float3 c_prickleTipColor, float p_prickleSize, float3 c_stemColor, float3 c_blushColor, float p_blushAmount, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_recurved_stem_prickles_gsp_prickleColor = GlslStudies_LinearToSRGB(c_prickleColor);
    gs_plants_recurved_stem_prickles_gsp_prickleShadeColor = GlslStudies_LinearToSRGB(c_prickleShadeColor);
    gs_plants_recurved_stem_prickles_gsp_prickleTipColor = GlslStudies_LinearToSRGB(c_prickleTipColor);
    gs_plants_recurved_stem_prickles_gsp_prickleSize = p_prickleSize;
    gs_plants_recurved_stem_prickles_gsp_stemColor = GlslStudies_LinearToSRGB(c_stemColor);
    gs_plants_recurved_stem_prickles_gsp_blushColor = GlslStudies_LinearToSRGB(c_blushColor);
    gs_plants_recurved_stem_prickles_gsp_blushAmount = p_blushAmount;
    gs_plants_recurved_stem_prickles_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_recurved_stem_prickles_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
