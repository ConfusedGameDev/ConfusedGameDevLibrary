// GLSL Studies: Shader Graph node for animal/01_human_iris_fibres_responding_to_pupil_dilation (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/01_human_iris_fibres_responding_to_pupil_dilation.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/01_human_iris_fibres_responding_to_pupil_dilation.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.human_iris_fibres_responding_to_pupil_dilation</sg:ProviderKey>
///     <sg:DisplayName>Human Iris Fibres Responding to Pupil Dilation</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Human Iris Fibres Responding to Pupil Dilation</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, human, iris, fibres, responding, pupil, dilation, animal</sg:SearchTerms>
///     <sg:Tooltip>Human Iris Fibres Responding to Pupil Dilation (glsl-studies animal/01_human_iris_fibres_responding_to_pupil_dilation). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "dilation"><sg:DisplayName>Dilation</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_irisColor"><sg:DisplayName>Iris Colour</sg:DisplayName><sg:Default>0.2957, 0.342392, 0.178868</sg:Default></paramhints>
/// <paramhints name = "c_irisShadeColor"><sg:DisplayName>Iris Shade Colour</sg:DisplayName><sg:Default>0.0272118, 0.0570892, 0.0450764</sg:Default></paramhints>
/// <paramhints name = "c_collaretteColor"><sg:DisplayName>Collarette Colour</sg:DisplayName><sg:Default>0.538236, 0.223414, 0.0450764</sg:Default></paramhints>
/// <paramhints name = "p_collaretteWidth"><sg:DisplayName>Collarette Width</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.17</sg:Default></paramhints>
/// <paramhints name = "p_cryptDepth"><sg:DisplayName>Crypt Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.53</sg:Default></paramhints>
/// <paramhints name = "c_scleraColor"><sg:DisplayName>Sclera Colour</sg:DisplayName><sg:Default>0.807346, 0.729347, 0.570482</sg:Default></paramhints>
/// <paramhints name = "c_veinColor"><sg:DisplayName>Vein Colour</sg:DisplayName><sg:Default>0.380056, 0.0946296, 0.0782883</sg:Default></paramhints>
/// <paramhints name = "p_veinStrength"><sg:DisplayName>Vein Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_HumanIrisFibresRespondingToPupilDilation(
    float2 uv, float scale, float resolution, float dilation, float3 c_irisColor, float3 c_irisShadeColor, float3 c_collaretteColor, float p_collaretteWidth, float p_cryptDepth, float3 c_scleraColor, float3 c_veinColor, float p_veinStrength, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_gsp_irisColor = GlslStudies_LinearToSRGB(c_irisColor);
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_gsp_irisShadeColor = GlslStudies_LinearToSRGB(c_irisShadeColor);
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_gsp_collaretteColor = GlslStudies_LinearToSRGB(c_collaretteColor);
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_gsp_collaretteWidth = p_collaretteWidth;
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_gsp_cryptDepth = p_cryptDepth;
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_gsp_scleraColor = GlslStudies_LinearToSRGB(c_scleraColor);
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_gsp_veinColor = GlslStudies_LinearToSRGB(c_veinColor);
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_gsp_veinStrength = p_veinStrength;
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_uDilation = clamp(dilation, 0.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_animal_human_iris_fibres_responding_to_pupil_dilation_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
