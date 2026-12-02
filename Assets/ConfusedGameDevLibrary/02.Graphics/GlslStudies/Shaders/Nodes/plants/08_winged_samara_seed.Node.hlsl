// GLSL Studies: Shader Graph node for plants/08_winged_samara_seed (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/08_winged_samara_seed.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/08_winged_samara_seed.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.winged_samara_seed</sg:ProviderKey>
///     <sg:DisplayName>Winged Samara Seed</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Winged Samara Seed</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, winged, samara, seed, plants</sg:SearchTerms>
///     <sg:Tooltip>Winged Samara Seed (glsl-studies plants/08_winged_samara_seed). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_wingColor"><sg:DisplayName>Wing Colour</sg:DisplayName><sg:Default>0.868899, 0.491905, 0.0946296</sg:Default></paramhints>
/// <paramhints name = "c_wingPigmentColor"><sg:DisplayName>Wing Pigment Colour</sg:DisplayName><sg:Default>0.462361, 0.0529008, 0.0125104</sg:Default></paramhints>
/// <paramhints name = "p_pigmentSpread"><sg:DisplayName>Pigment Spread</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "p_veinCount"><sg:DisplayName>Vein Count</sg:DisplayName><sg:Range>3, 30</sg:Range><sg:Default>13</sg:Default></paramhints>
/// <paramhints name = "p_strandStrength"><sg:DisplayName>Strand Strength</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.21</sg:Default></paramhints>
/// <paramhints name = "c_sparColor"><sg:DisplayName>Spar Colour</sg:DisplayName><sg:Default>0.204902, 0.0683849, 0.0108164</sg:Default></paramhints>
/// <paramhints name = "c_seedColor"><sg:DisplayName>Seed Colour</sg:DisplayName><sg:Default>0.420033, 0.306999, 0.0592535</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.868899, 0.807346, 0.603827</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_WingedSamaraSeed(
    float2 uv, float scale, float resolution, float3 c_wingColor, float3 c_wingPigmentColor, float p_pigmentSpread, float p_veinCount, float p_strandStrength, float3 c_sparColor, float3 c_seedColor, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_winged_samara_seed_gsp_wingColor = GlslStudies_LinearToSRGB(c_wingColor);
    gs_plants_winged_samara_seed_gsp_wingPigmentColor = GlslStudies_LinearToSRGB(c_wingPigmentColor);
    gs_plants_winged_samara_seed_gsp_pigmentSpread = p_pigmentSpread;
    gs_plants_winged_samara_seed_gsp_veinCount = p_veinCount;
    gs_plants_winged_samara_seed_gsp_strandStrength = p_strandStrength;
    gs_plants_winged_samara_seed_gsp_sparColor = GlslStudies_LinearToSRGB(c_sparColor);
    gs_plants_winged_samara_seed_gsp_seedColor = GlslStudies_LinearToSRGB(c_seedColor);
    gs_plants_winged_samara_seed_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_winged_samara_seed_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
