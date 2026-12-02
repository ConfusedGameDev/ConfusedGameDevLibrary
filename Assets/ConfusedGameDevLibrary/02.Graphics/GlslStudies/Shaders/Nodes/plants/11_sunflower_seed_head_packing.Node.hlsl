// GLSL Studies: Shader Graph node for plants/11_sunflower_seed_head_packing (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/11_sunflower_seed_head_packing.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/11_sunflower_seed_head_packing.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.sunflower_seed_head_packing</sg:ProviderKey>
///     <sg:DisplayName>Sunflower Seed Head Packing</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Sunflower Seed Head Packing</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, sunflower, seed, head, packing, plants</sg:SearchTerms>
///     <sg:Tooltip>Sunflower Seed Head Packing (glsl-studies plants/11_sunflower_seed_head_packing). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_petalColor"><sg:DisplayName>Petal Colour</sg:DisplayName><sg:Default>0.977402, 0.570482, 0.0396819</sg:Default></paramhints>
/// <paramhints name = "c_petalBaseColor"><sg:DisplayName>Petal Base Colour</sg:DisplayName><sg:Default>0.462361, 0.100482, 0.00384657</sg:Default></paramhints>
/// <paramhints name = "p_petalWidth"><sg:DisplayName>Petal Width</sg:DisplayName><sg:Range>0.01, 0.12</sg:Range><sg:Default>0.047</sg:Default></paramhints>
/// <paramhints name = "c_seedColor"><sg:DisplayName>Seed Colour</sg:DisplayName><sg:Default>0.0835351, 0.0570892, 0.025574</sg:Default></paramhints>
/// <paramhints name = "c_seedStripeColor"><sg:DisplayName>Seed Stripe Colour</sg:DisplayName><sg:Default>0.106539, 0.0782883, 0.0396819</sg:Default></paramhints>
/// <paramhints name = "c_floretColor"><sg:DisplayName>Floret Colour</sg:DisplayName><sg:Default>0.767769, 0.273838, 0.0196066</sg:Default></paramhints>
/// <paramhints name = "p_floretDiscSize"><sg:DisplayName>Floret Disc Size</sg:DisplayName><sg:Range>0.2, 0.75</sg:Range><sg:Default>0.43</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0432336, 0.0683849, 0.0219809</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_SunflowerSeedHeadPacking(
    float2 uv, float scale, float resolution, float3 c_petalColor, float3 c_petalBaseColor, float p_petalWidth, float3 c_seedColor, float3 c_seedStripeColor, float3 c_floretColor, float p_floretDiscSize, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_sunflower_seed_head_packing_gsp_petalColor = GlslStudies_LinearToSRGB(c_petalColor);
    gs_plants_sunflower_seed_head_packing_gsp_petalBaseColor = GlslStudies_LinearToSRGB(c_petalBaseColor);
    gs_plants_sunflower_seed_head_packing_gsp_petalWidth = p_petalWidth;
    gs_plants_sunflower_seed_head_packing_gsp_seedColor = GlslStudies_LinearToSRGB(c_seedColor);
    gs_plants_sunflower_seed_head_packing_gsp_seedStripeColor = GlslStudies_LinearToSRGB(c_seedStripeColor);
    gs_plants_sunflower_seed_head_packing_gsp_floretColor = GlslStudies_LinearToSRGB(c_floretColor);
    gs_plants_sunflower_seed_head_packing_gsp_floretDiscSize = p_floretDiscSize;
    gs_plants_sunflower_seed_head_packing_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_sunflower_seed_head_packing_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
