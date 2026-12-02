// GLSL Studies: Shader Graph node for ice/04_needle_ice_lifting_soil (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/04_needle_ice_lifting_soil.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/04_needle_ice_lifting_soil.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.needle_ice_lifting_soil</sg:ProviderKey>
///     <sg:DisplayName>Needle Ice Lifting Soil</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Needle Ice Lifting Soil</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, needle, ice, lifting, soil</sg:SearchTerms>
///     <sg:Tooltip>Needle Ice Lifting Soil (glsl-studies ice/04_needle_ice_lifting_soil). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_iceColor"><sg:DisplayName>Ice Colour</sg:DisplayName><sg:Default>0.868899, 0.911408, 0.767769</sg:Default></paramhints>
/// <paramhints name = "c_iceShadeColor"><sg:DisplayName>Ice Shade Colour</sg:DisplayName><sg:Default>0.0331048, 0.0592535, 0.0549717</sg:Default></paramhints>
/// <paramhints name = "c_soilColor"><sg:DisplayName>Soil Colour</sg:DisplayName><sg:Default>0.170645, 0.0788041, 0.0346841</sg:Default></paramhints>
/// <paramhints name = "c_soilShadeColor"><sg:DisplayName>Soil Shade Colour</sg:DisplayName><sg:Default>0.010336, 0.00633137, 0.00411827</sg:Default></paramhints>
/// <paramhints name = "c_pebbleColor"><sg:DisplayName>Pebble Colour</sg:DisplayName><sg:Default>0.342392, 0.223414, 0.11928</sg:Default></paramhints>
/// <paramhints name = "p_needleThickness"><sg:DisplayName>Needle Thickness</sg:DisplayName><sg:Range>0.001, 0.02</sg:Range><sg:Default>0.0078</sg:Default></paramhints>
/// <paramhints name = "p_ribbonBend"><sg:DisplayName>Ribbon Bend</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.125</sg:Default></paramhints>
/// <paramhints name = "p_liftHeight"><sg:DisplayName>Lift Height</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.23</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_NeedleIceLiftingSoil(
    float2 uv, float scale, float resolution, float3 c_iceColor, float3 c_iceShadeColor, float3 c_soilColor, float3 c_soilShadeColor, float3 c_pebbleColor, float p_needleThickness, float p_ribbonBend, float p_liftHeight, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_needle_ice_lifting_soil_gsp_iceColor = GlslStudies_LinearToSRGB(c_iceColor);
    gs_ice_needle_ice_lifting_soil_gsp_iceShadeColor = GlslStudies_LinearToSRGB(c_iceShadeColor);
    gs_ice_needle_ice_lifting_soil_gsp_soilColor = GlslStudies_LinearToSRGB(c_soilColor);
    gs_ice_needle_ice_lifting_soil_gsp_soilShadeColor = GlslStudies_LinearToSRGB(c_soilShadeColor);
    gs_ice_needle_ice_lifting_soil_gsp_pebbleColor = GlslStudies_LinearToSRGB(c_pebbleColor);
    gs_ice_needle_ice_lifting_soil_gsp_needleThickness = p_needleThickness;
    gs_ice_needle_ice_lifting_soil_gsp_ribbonBend = p_ribbonBend;
    gs_ice_needle_ice_lifting_soil_gsp_liftHeight = p_liftHeight;
    float4 c;
    gs_ice_needle_ice_lifting_soil_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
