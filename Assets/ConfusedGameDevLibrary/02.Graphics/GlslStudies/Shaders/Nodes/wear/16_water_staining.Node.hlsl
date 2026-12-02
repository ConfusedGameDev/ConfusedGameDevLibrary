// GLSL Studies: Shader Graph node for wear/16_water_staining (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies wear/lib/16_water_staining.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/wear/16_water_staining.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.wear.water_staining</sg:ProviderKey>
///     <sg:DisplayName>Water Staining</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Wear</sg:SearchCategory>
///     <sg:SearchName>Water Staining</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, water, staining, wear</sg:SearchTerms>
///     <sg:Tooltip>Water Staining (glsl-studies wear/16_water_staining). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_plasterColor"><sg:DisplayName>Plaster Colour</sg:DisplayName><sg:Default>0.756121, 0.684752, 0.497942</sg:Default></paramhints>
/// <paramhints name = "c_plasterShadeColor"><sg:DisplayName>Plaster Shade Colour</sg:DisplayName><sg:Default>0.530345, 0.469647, 0.313898</sg:Default></paramhints>
/// <paramhints name = "c_stainColor"><sg:DisplayName>Stain Colour</sg:DisplayName><sg:Default>0.380056, 0.216828, 0.0757391</sg:Default></paramhints>
/// <paramhints name = "p_stainStrength"><sg:DisplayName>Stain Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.23</sg:Default></paramhints>
/// <paramhints name = "c_dampColor"><sg:DisplayName>Damp Colour</sg:DisplayName><sg:Default>0.183064, 0.145096, 0.0884278</sg:Default></paramhints>
/// <paramhints name = "p_stainSize"><sg:DisplayName>Stain Size</sg:DisplayName><sg:Range>0.2, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "p_tideLineDarkness"><sg:DisplayName>Tide Line Darkness</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "p_edgeRoughness"><sg:DisplayName>Edge Roughness</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.134</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Wear_WaterStaining(
    float2 uv, float scale, float resolution, float time, float3 c_plasterColor, float3 c_plasterShadeColor, float3 c_stainColor, float p_stainStrength, float3 c_dampColor, float p_stainSize, float p_tideLineDarkness, float p_edgeRoughness, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_wear_water_staining_gsp_plasterColor = GlslStudies_LinearToSRGB(c_plasterColor);
    gs_wear_water_staining_gsp_plasterShadeColor = GlslStudies_LinearToSRGB(c_plasterShadeColor);
    gs_wear_water_staining_gsp_stainColor = GlslStudies_LinearToSRGB(c_stainColor);
    gs_wear_water_staining_gsp_stainStrength = p_stainStrength;
    gs_wear_water_staining_gsp_dampColor = GlslStudies_LinearToSRGB(c_dampColor);
    gs_wear_water_staining_gsp_stainSize = p_stainSize;
    gs_wear_water_staining_gsp_tideLineDarkness = p_tideLineDarkness;
    gs_wear_water_staining_gsp_edgeRoughness = p_edgeRoughness;
    float4 c;
    gs_wear_water_staining_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
