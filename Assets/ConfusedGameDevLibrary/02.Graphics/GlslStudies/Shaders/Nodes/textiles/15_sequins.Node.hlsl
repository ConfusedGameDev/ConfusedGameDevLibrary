// GLSL Studies: Shader Graph node for textiles/15_sequins (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/15_sequins.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/15_sequins.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.sequins</sg:ProviderKey>
///     <sg:DisplayName>Sequins</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Sequins</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, sequins, textiles</sg:SearchTerms>
///     <sg:Tooltip>Sequins (glsl-studies textiles/15_sequins). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_silkColor"><sg:DisplayName>Silk Colour</sg:DisplayName><sg:Default>0.0153252, 0.00270898, 0.00459534</sg:Default></paramhints>
/// <paramhints name = "c_copperSequinColor"><sg:DisplayName>Copper Sequin Colour</sg:DisplayName><sg:Default>0.447988, 0.0889815, 0.0508761</sg:Default></paramhints>
/// <paramhints name = "c_champagneSequinColor"><sg:DisplayName>Champagne Sequin Colour</sg:DisplayName><sg:Default>0.748414, 0.462361, 0.187317</sg:Default></paramhints>
/// <paramhints name = "c_threadColor"><sg:DisplayName>Thread Colour</sg:DisplayName><sg:Default>0.106539, 0.0300741, 0.0149306</sg:Default></paramhints>
/// <paramhints name = "p_sequinRoughness"><sg:DisplayName>Sequin Roughness</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.035</sg:Default></paramhints>
/// <paramhints name = "p_facetStrength"><sg:DisplayName>Facet Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.42</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_Sequins(
    float2 uv, float scale, float resolution, float3 c_silkColor, float3 c_copperSequinColor, float3 c_champagneSequinColor, float3 c_threadColor, float p_sequinRoughness, float p_facetStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_sequins_gsp_silkColor = GlslStudies_LinearToSRGB(c_silkColor);
    gs_textiles_sequins_gsp_copperSequinColor = GlslStudies_LinearToSRGB(c_copperSequinColor);
    gs_textiles_sequins_gsp_champagneSequinColor = GlslStudies_LinearToSRGB(c_champagneSequinColor);
    gs_textiles_sequins_gsp_threadColor = GlslStudies_LinearToSRGB(c_threadColor);
    gs_textiles_sequins_gsp_sequinRoughness = p_sequinRoughness;
    gs_textiles_sequins_gsp_facetStrength = p_facetStrength;
    float4 c;
    gs_textiles_sequins_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
