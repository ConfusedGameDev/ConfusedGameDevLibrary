// GLSL Studies: Shader Graph node for wear/06_salt_efflorescence_on_masonry (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/06_salt_efflorescence_on_masonry.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/06_salt_efflorescence_on_masonry.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.salt_efflorescence_on_masonry</sg:ProviderKey>
///     <sg:DisplayName>Salt Efflorescence on Masonry</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Salt Efflorescence on Masonry</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, salt, efflorescence, masonry, wear</sg:SearchTerms>
///     <sg:Tooltip>Salt Efflorescence on Masonry (glsl-studies wear/06_salt_efflorescence_on_masonry). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_brickColor"><sg:DisplayName>Brick Colour</sg:DisplayName><sg:Default>0.393123, 0.0929139, 0.0300741</sg:Default></paramhints>
/// <paramhints name = "c_brickShadeColor"><sg:DisplayName>Brick Shade Colour</sg:DisplayName><sg:Default>0.11928, 0.0219809, 0.00812243</sg:Default></paramhints>
/// <paramhints name = "c_mortarColor"><sg:DisplayName>Mortar Colour</sg:DisplayName><sg:Default>0.154872, 0.125967, 0.0782883</sg:Default></paramhints>
/// <paramhints name = "c_saltColor"><sg:DisplayName>Salt Colour</sg:DisplayName><sg:Default>0.787412, 0.729347, 0.538236</sg:Default></paramhints>
/// <paramhints name = "p_veilThreshold"><sg:DisplayName>Salt Veil Threshold</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.62</sg:Default></paramhints>
/// <paramhints name = "p_crustThreshold"><sg:DisplayName>Crystal Crust Threshold</sg:DisplayName><sg:Range>0.3, 1.1</sg:Range><sg:Default>0.88</sg:Default></paramhints>
/// <paramhints name = "p_dampDarkening"><sg:DisplayName>Damp Darkening</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "p_dampLineHeight"><sg:DisplayName>Damp Line Height</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_SaltEfflorescenceOnMasonry(
    float2 uv, float scale, float resolution, float3 c_brickColor, float3 c_brickShadeColor, float3 c_mortarColor, float3 c_saltColor, float p_veilThreshold, float p_crustThreshold, float p_dampDarkening, float p_dampLineHeight, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_salt_efflorescence_on_masonry_gsp_brickColor = GlslStudies_LinearToSRGB(c_brickColor);
    gs_wear_salt_efflorescence_on_masonry_gsp_brickShadeColor = GlslStudies_LinearToSRGB(c_brickShadeColor);
    gs_wear_salt_efflorescence_on_masonry_gsp_mortarColor = GlslStudies_LinearToSRGB(c_mortarColor);
    gs_wear_salt_efflorescence_on_masonry_gsp_saltColor = GlslStudies_LinearToSRGB(c_saltColor);
    gs_wear_salt_efflorescence_on_masonry_gsp_veilThreshold = p_veilThreshold;
    gs_wear_salt_efflorescence_on_masonry_gsp_crustThreshold = p_crustThreshold;
    gs_wear_salt_efflorescence_on_masonry_gsp_dampDarkening = p_dampDarkening;
    gs_wear_salt_efflorescence_on_masonry_gsp_dampLineHeight = p_dampLineHeight;
    float4 c;
    gs_wear_salt_efflorescence_on_masonry_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
