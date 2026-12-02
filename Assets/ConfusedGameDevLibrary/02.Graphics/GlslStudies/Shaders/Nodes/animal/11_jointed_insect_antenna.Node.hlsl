// GLSL Studies: Shader Graph node for animal/11_jointed_insect_antenna (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/11_jointed_insect_antenna.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/11_jointed_insect_antenna.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.jointed_insect_antenna</sg:ProviderKey>
///     <sg:DisplayName>Jointed Insect Antenna</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Jointed Insect Antenna</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, jointed, insect, antenna, animal</sg:SearchTerms>
///     <sg:Tooltip>Jointed Insect Antenna (glsl-studies animal/11_jointed_insect_antenna). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_segmentColor"><sg:DisplayName>Segment Colour</sg:DisplayName><sg:Default>0.263273, 0.0862332, 0.0167539</sg:Default></paramhints>
/// <paramhints name = "c_segmentShadeColor"><sg:DisplayName>Segment Shade Colour</sg:DisplayName><sg:Default>0.0196066, 0.0075841, 0.00421125</sg:Default></paramhints>
/// <paramhints name = "c_jointBandColor"><sg:DisplayName>Joint Band Colour</sg:DisplayName><sg:Default>0.477, 0.233022, 0.0683849</sg:Default></paramhints>
/// <paramhints name = "p_jointBandAmount"><sg:DisplayName>Joint Band Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.76</sg:Default></paramhints>
/// <paramhints name = "p_antennaThickness"><sg:DisplayName>Antenna Thickness</sg:DisplayName><sg:Range>0.015, 0.09</sg:Range><sg:Default>0.045</sg:Default></paramhints>
/// <paramhints name = "c_headColor"><sg:DisplayName>Head Colour</sg:DisplayName><sg:Default>0.263273, 0.0900949, 0.0167539</sg:Default></paramhints>
/// <paramhints name = "c_hairColor"><sg:DisplayName>Hair Colour</sg:DisplayName><sg:Default>0.106539, 0.0512773, 0.0157258</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.2957, 0.284647, 0.143625</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_JointedInsectAntenna(
    float2 uv, float scale, float resolution, float time, float3 c_segmentColor, float3 c_segmentShadeColor, float3 c_jointBandColor, float p_jointBandAmount, float p_antennaThickness, float3 c_headColor, float3 c_hairColor, float3 c_backgroundColor, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_jointed_insect_antenna_gsp_segmentColor = GlslStudies_LinearToSRGB(c_segmentColor);
    gs_animal_jointed_insect_antenna_gsp_segmentShadeColor = GlslStudies_LinearToSRGB(c_segmentShadeColor);
    gs_animal_jointed_insect_antenna_gsp_jointBandColor = GlslStudies_LinearToSRGB(c_jointBandColor);
    gs_animal_jointed_insect_antenna_gsp_jointBandAmount = p_jointBandAmount;
    gs_animal_jointed_insect_antenna_gsp_antennaThickness = p_antennaThickness;
    gs_animal_jointed_insect_antenna_gsp_headColor = GlslStudies_LinearToSRGB(c_headColor);
    gs_animal_jointed_insect_antenna_gsp_hairColor = GlslStudies_LinearToSRGB(c_hairColor);
    gs_animal_jointed_insect_antenna_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_animal_jointed_insect_antenna_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
