// GLSL Studies: Shader Graph node for animal/03_gecko_toe_pad_lamellae (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/03_gecko_toe_pad_lamellae.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/03_gecko_toe_pad_lamellae.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.gecko_toe_pad_lamellae</sg:ProviderKey>
///     <sg:DisplayName>Gecko Toe Pad Lamellae</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Gecko Toe Pad Lamellae</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, gecko, toe, pad, lamellae, animal</sg:SearchTerms>
///     <sg:Tooltip>Gecko Toe Pad Lamellae (glsl-studies animal/03_gecko_toe_pad_lamellae). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_skinColor"><sg:DisplayName>Skin Colour</sg:DisplayName><sg:Default>0.447988, 0.429698, 0.303584</sg:Default></paramhints>
/// <paramhints name = "c_spotColor"><sg:DisplayName>Spot Colour</sg:DisplayName><sg:Default>0.603827, 0.2957, 0.0432336</sg:Default></paramhints>
/// <paramhints name = "p_spotThreshold"><sg:DisplayName>Spot Threshold</sg:DisplayName><sg:Range>0.2, 0.72</sg:Range><sg:Default>0.53</sg:Default></paramhints>
/// <paramhints name = "c_lamellaColor"><sg:DisplayName>Lamella Colour</sg:DisplayName><sg:Default>0.67386, 0.64179, 0.504022</sg:Default></paramhints>
/// <paramhints name = "c_lamellaShadeColor"><sg:DisplayName>Lamella Shade Colour</sg:DisplayName><sg:Default>0.112805, 0.0757391, 0.0570892</sg:Default></paramhints>
/// <paramhints name = "p_lamellaCount"><sg:DisplayName>Lamella Count</sg:DisplayName><sg:Range>10, 45</sg:Range><sg:Default>26.8</sg:Default></paramhints>
/// <paramhints name = "p_lamellaDepth"><sg:DisplayName>Lamella Depth</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.0104</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0549717, 0.0835351, 0.0537236</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_GeckoToePadLamellae(
    float2 uv, float scale, float resolution, float3 c_skinColor, float3 c_spotColor, float p_spotThreshold, float3 c_lamellaColor, float3 c_lamellaShadeColor, float p_lamellaCount, float p_lamellaDepth, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_gecko_toe_pad_lamellae_gsp_skinColor = GlslStudies_LinearToSRGB(c_skinColor);
    gs_animal_gecko_toe_pad_lamellae_gsp_spotColor = GlslStudies_LinearToSRGB(c_spotColor);
    gs_animal_gecko_toe_pad_lamellae_gsp_spotThreshold = p_spotThreshold;
    gs_animal_gecko_toe_pad_lamellae_gsp_lamellaColor = GlslStudies_LinearToSRGB(c_lamellaColor);
    gs_animal_gecko_toe_pad_lamellae_gsp_lamellaShadeColor = GlslStudies_LinearToSRGB(c_lamellaShadeColor);
    gs_animal_gecko_toe_pad_lamellae_gsp_lamellaCount = p_lamellaCount;
    gs_animal_gecko_toe_pad_lamellae_gsp_lamellaDepth = p_lamellaDepth;
    gs_animal_gecko_toe_pad_lamellae_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_animal_gecko_toe_pad_lamellae_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
