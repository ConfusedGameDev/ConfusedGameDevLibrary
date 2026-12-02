// GLSL Studies: Shader Graph node for plants/06_hanging_aerial_roots (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/06_hanging_aerial_roots.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/06_hanging_aerial_roots.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.hanging_aerial_roots</sg:ProviderKey>
///     <sg:DisplayName>Hanging Aerial Roots</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Hanging Aerial Roots</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, hanging, aerial, roots, plants</sg:SearchTerms>
///     <sg:Tooltip>Hanging Aerial Roots (glsl-studies plants/06_hanging_aerial_roots). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_rootColor"><sg:DisplayName>Root Colour</sg:DisplayName><sg:Default>0.330344, 0.112805, 0.032485</sg:Default></paramhints>
/// <paramhints name = "c_rootShadeColor"><sg:DisplayName>Root Shade Colour</sg:DisplayName><sg:Default>0.0549717, 0.0182575, 0.00854038</sg:Default></paramhints>
/// <paramhints name = "c_rootTipColor"><sg:DisplayName>Root Tip Colour</sg:DisplayName><sg:Default>0.587016, 0.2957, 0.101677</sg:Default></paramhints>
/// <paramhints name = "p_rootLength"><sg:DisplayName>Root Length</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "c_branchColor"><sg:DisplayName>Branch Colour</sg:DisplayName><sg:Default>0.195994, 0.130775, 0.0655652</sg:Default></paramhints>
/// <paramhints name = "c_mossColor"><sg:DisplayName>Moss Colour</sg:DisplayName><sg:Default>0.106539, 0.1364, 0.0379723</sg:Default></paramhints>
/// <paramhints name = "p_mossAmount"><sg:DisplayName>Moss Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.83</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.477, 0.499458, 0.279212</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_HangingAerialRoots(
    float2 uv, float scale, float resolution, float3 c_rootColor, float3 c_rootShadeColor, float3 c_rootTipColor, float p_rootLength, float3 c_branchColor, float3 c_mossColor, float p_mossAmount, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_hanging_aerial_roots_gsp_rootColor = GlslStudies_LinearToSRGB(c_rootColor);
    gs_plants_hanging_aerial_roots_gsp_rootShadeColor = GlslStudies_LinearToSRGB(c_rootShadeColor);
    gs_plants_hanging_aerial_roots_gsp_rootTipColor = GlslStudies_LinearToSRGB(c_rootTipColor);
    gs_plants_hanging_aerial_roots_gsp_rootLength = p_rootLength;
    gs_plants_hanging_aerial_roots_gsp_branchColor = GlslStudies_LinearToSRGB(c_branchColor);
    gs_plants_hanging_aerial_roots_gsp_mossColor = GlslStudies_LinearToSRGB(c_mossColor);
    gs_plants_hanging_aerial_roots_gsp_mossAmount = p_mossAmount;
    gs_plants_hanging_aerial_roots_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_hanging_aerial_roots_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
