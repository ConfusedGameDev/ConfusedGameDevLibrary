// GLSL Studies: Shader Graph node for textiles/02_cable_knit_crossings (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/02_cable_knit_crossings.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/02_cable_knit_crossings.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.cable_knit_crossings</sg:ProviderKey>
///     <sg:DisplayName>Cable Knit Crossings</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Cable Knit Crossings</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, cable, knit, crossings, textiles</sg:SearchTerms>
///     <sg:Tooltip>Cable Knit Crossings (glsl-studies textiles/02_cable_knit_crossings). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_cableColor"><sg:DisplayName>Cable Colour</sg:DisplayName><sg:Default>0.507079, 0.369788, 0.200419</sg:Default></paramhints>
/// <paramhints name = "c_cableHighlightColor"><sg:DisplayName>Cable Highlight Colour</sg:DisplayName><sg:Default>0.748414, 0.560693, 0.320886</sg:Default></paramhints>
/// <paramhints name = "p_cableColourVariation"><sg:DisplayName>Cable Colour Variation</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.51</sg:Default></paramhints>
/// <paramhints name = "p_cableThickness"><sg:DisplayName>Cable Yarn Thickness</sg:DisplayName><sg:Range>0.08, 0.22</sg:Range><sg:Default>0.154</sg:Default></paramhints>
/// <paramhints name = "p_cableSway"><sg:DisplayName>Cable Sway</sg:DisplayName><sg:Range>0.5, 1.3</sg:Range><sg:Default>1.16</sg:Default></paramhints>
/// <paramhints name = "c_groundYarnColor"><sg:DisplayName>Purl Ground Colour</sg:DisplayName><sg:Default>0.360937, 0.273838, 0.161074</sg:Default></paramhints>
/// <paramhints name = "p_groundYarnThickness"><sg:DisplayName>Purl Ground Thickness</sg:DisplayName><sg:Range>0.06, 0.16</sg:Range><sg:Default>0.115</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0469642, 0.0366362, 0.0237378</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_CableKnitCrossings(
    float2 uv, float scale, float resolution, float3 c_cableColor, float3 c_cableHighlightColor, float p_cableColourVariation, float p_cableThickness, float p_cableSway, float3 c_groundYarnColor, float p_groundYarnThickness, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_cable_knit_crossings_gsp_cableColor = GlslStudies_LinearToSRGB(c_cableColor);
    gs_textiles_cable_knit_crossings_gsp_cableHighlightColor = GlslStudies_LinearToSRGB(c_cableHighlightColor);
    gs_textiles_cable_knit_crossings_gsp_cableColourVariation = p_cableColourVariation;
    gs_textiles_cable_knit_crossings_gsp_cableThickness = p_cableThickness;
    gs_textiles_cable_knit_crossings_gsp_cableSway = p_cableSway;
    gs_textiles_cable_knit_crossings_gsp_groundYarnColor = GlslStudies_LinearToSRGB(c_groundYarnColor);
    gs_textiles_cable_knit_crossings_gsp_groundYarnThickness = p_groundYarnThickness;
    gs_textiles_cable_knit_crossings_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_textiles_cable_knit_crossings_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
