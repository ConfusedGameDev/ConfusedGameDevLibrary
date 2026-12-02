// GLSL Studies: Shader Graph node for textiles/03_crochet_chain (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/03_crochet_chain.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/03_crochet_chain.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.crochet_chain</sg:ProviderKey>
///     <sg:DisplayName>Crochet Chain</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Crochet Chain</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, crochet, chain, textiles</sg:SearchTerms>
///     <sg:Tooltip>Crochet Chain (glsl-studies textiles/03_crochet_chain). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_cottonColor"><sg:DisplayName>Cotton Colour</sg:DisplayName><sg:Default>0.0153252, 0.125967, 0.143625</sg:Default></paramhints>
/// <paramhints name = "p_chainThickness"><sg:DisplayName>Chain Yarn Thickness</sg:DisplayName><sg:Range>0.05, 0.14</sg:Range><sg:Default>0.099</sg:Default></paramhints>
/// <paramhints name = "p_chainMeander"><sg:DisplayName>Chain Meander</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.51</sg:Default></paramhints>
/// <paramhints name = "c_hookColor"><sg:DisplayName>Hook Colour</sg:DisplayName><sg:Default>0.587016, 0.26747, 0.0516804</sg:Default></paramhints>
/// <paramhints name = "c_hookTipColor"><sg:DisplayName>Hook Tip Colour</sg:DisplayName><sg:Default>0.655931, 0.318547, 0.0683849</sg:Default></paramhints>
/// <paramhints name = "c_clothColor"><sg:DisplayName>Cloth Colour</sg:DisplayName><sg:Default>0.447988, 0.360937, 0.242867</sg:Default></paramhints>
/// <paramhints name = "p_clothWeaveDensity"><sg:DisplayName>Cloth Weave Density</sg:DisplayName><sg:Range>10, 60</sg:Range><sg:Default>31</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_CrochetChain(
    float2 uv, float scale, float resolution, float3 c_cottonColor, float p_chainThickness, float p_chainMeander, float3 c_hookColor, float3 c_hookTipColor, float3 c_clothColor, float p_clothWeaveDensity, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_crochet_chain_gsp_cottonColor = GlslStudies_LinearToSRGB(c_cottonColor);
    gs_textiles_crochet_chain_gsp_chainThickness = p_chainThickness;
    gs_textiles_crochet_chain_gsp_chainMeander = p_chainMeander;
    gs_textiles_crochet_chain_gsp_hookColor = GlslStudies_LinearToSRGB(c_hookColor);
    gs_textiles_crochet_chain_gsp_hookTipColor = GlslStudies_LinearToSRGB(c_hookTipColor);
    gs_textiles_crochet_chain_gsp_clothColor = GlslStudies_LinearToSRGB(c_clothColor);
    gs_textiles_crochet_chain_gsp_clothWeaveDensity = p_clothWeaveDensity;
    float4 c;
    gs_textiles_crochet_chain_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
