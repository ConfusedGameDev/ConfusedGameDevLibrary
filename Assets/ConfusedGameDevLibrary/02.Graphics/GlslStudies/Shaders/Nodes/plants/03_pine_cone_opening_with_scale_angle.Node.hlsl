// GLSL Studies: Shader Graph node for plants/03_pine_cone_opening_with_scale_angle (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/03_pine_cone_opening_with_scale_angle.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/03_pine_cone_opening_with_scale_angle.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.pine_cone_opening_with_scale_angle</sg:ProviderKey>
///     <sg:DisplayName>Pine Cone Opening with Scale Angle</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Pine Cone Opening with Scale Angle</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, pine, cone, opening, scale, angle, plants</sg:SearchTerms>
///     <sg:Tooltip>Pine Cone Opening with Scale Angle (glsl-studies plants/03_pine_cone_opening_with_scale_angle). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "open"><sg:DisplayName>Open</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_scaleColor"><sg:DisplayName>Scale Colour</sg:DisplayName><sg:Default>0.263273, 0.0906547, 0.0269347</sg:Default></paramhints>
/// <paramhints name = "c_scaleShadeColor"><sg:DisplayName>Scale Shade Colour</sg:DisplayName><sg:Default>0.0549717, 0.019837, 0.00798583</sg:Default></paramhints>
/// <paramhints name = "c_shieldColor"><sg:DisplayName>Shield Colour</sg:DisplayName><sg:Default>0.477, 0.242867, 0.1047</sg:Default></paramhints>
/// <paramhints name = "p_umboDarkness"><sg:DisplayName>Umbo Darkness</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.29</sg:Default></paramhints>
/// <paramhints name = "p_scaleLength"><sg:DisplayName>Scale Length</sg:DisplayName><sg:Range>0.05, 0.5</sg:Range><sg:Default>0.312</sg:Default></paramhints>
/// <paramhints name = "p_scaleWidth"><sg:DisplayName>Scale Width</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.073</sg:Default></paramhints>
/// <paramhints name = "c_stalkColor"><sg:DisplayName>Stalk Colour</sg:DisplayName><sg:Default>0.132868, 0.073239, 0.0300741</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.242867, 0.247879, 0.125289</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_PineConeOpeningWithScaleAngle(
    float2 uv, float scale, float resolution, float open, float3 c_scaleColor, float3 c_scaleShadeColor, float3 c_shieldColor, float p_umboDarkness, float p_scaleLength, float p_scaleWidth, float3 c_stalkColor, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_pine_cone_opening_with_scale_angle_gsp_scaleColor = GlslStudies_LinearToSRGB(c_scaleColor);
    gs_plants_pine_cone_opening_with_scale_angle_gsp_scaleShadeColor = GlslStudies_LinearToSRGB(c_scaleShadeColor);
    gs_plants_pine_cone_opening_with_scale_angle_gsp_shieldColor = GlslStudies_LinearToSRGB(c_shieldColor);
    gs_plants_pine_cone_opening_with_scale_angle_gsp_umboDarkness = p_umboDarkness;
    gs_plants_pine_cone_opening_with_scale_angle_gsp_scaleLength = p_scaleLength;
    gs_plants_pine_cone_opening_with_scale_angle_gsp_scaleWidth = p_scaleWidth;
    gs_plants_pine_cone_opening_with_scale_angle_gsp_stalkColor = GlslStudies_LinearToSRGB(c_stalkColor);
    gs_plants_pine_cone_opening_with_scale_angle_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    gs_plants_pine_cone_opening_with_scale_angle_uOpen = clamp(open, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_plants_pine_cone_opening_with_scale_angle_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
