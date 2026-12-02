// GLSL Studies: Shader Graph node for animal/02_compound_eye_facets (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/02_compound_eye_facets.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/02_compound_eye_facets.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.compound_eye_facets</sg:ProviderKey>
///     <sg:DisplayName>Compound Eye Facets</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Compound Eye Facets</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, compound, eye, facets, animal</sg:SearchTerms>
///     <sg:Tooltip>Compound Eye Facets (glsl-studies animal/02_compound_eye_facets). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_facetColor"><sg:DisplayName>Facet Colour</sg:DisplayName><sg:Default>0.491905, 0.0414356, 0.0134117</sg:Default></paramhints>
/// <paramhints name = "c_facetShadeColor"><sg:DisplayName>Facet Shade Colour</sg:DisplayName><sg:Default>0.0660303, 0.00499912, 0.00367142</sg:Default></paramhints>
/// <paramhints name = "p_facetDensity"><sg:DisplayName>Facet Density</sg:DisplayName><sg:Range>8, 48</sg:Range><sg:Default>24</sg:Default></paramhints>
/// <paramhints name = "p_seamBrightness"><sg:DisplayName>Seam Brightness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "c_headColor"><sg:DisplayName>Head Colour</sg:DisplayName><sg:Default>0.195994, 0.187317, 0.0835351</sg:Default></paramhints>
/// <paramhints name = "c_antennaColor"><sg:DisplayName>Antenna Colour</sg:DisplayName><sg:Default>0.204902, 0.0835351, 0.0261134</sg:Default></paramhints>
/// <paramhints name = "c_bristleColor"><sg:DisplayName>Bristle Colour</sg:DisplayName><sg:Default>0.0125104, 0.00771666, 0.00489631</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.187317, 0.178868, 0.09753</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_CompoundEyeFacets(
    float2 uv, float scale, float resolution, float3 c_facetColor, float3 c_facetShadeColor, float p_facetDensity, float p_seamBrightness, float3 c_headColor, float3 c_antennaColor, float3 c_bristleColor, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_compound_eye_facets_gsp_facetColor = GlslStudies_LinearToSRGB(c_facetColor);
    gs_animal_compound_eye_facets_gsp_facetShadeColor = GlslStudies_LinearToSRGB(c_facetShadeColor);
    gs_animal_compound_eye_facets_gsp_facetDensity = p_facetDensity;
    gs_animal_compound_eye_facets_gsp_seamBrightness = p_seamBrightness;
    gs_animal_compound_eye_facets_gsp_headColor = GlslStudies_LinearToSRGB(c_headColor);
    gs_animal_compound_eye_facets_gsp_antennaColor = GlslStudies_LinearToSRGB(c_antennaColor);
    gs_animal_compound_eye_facets_gsp_bristleColor = GlslStudies_LinearToSRGB(c_bristleColor);
    gs_animal_compound_eye_facets_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_animal_compound_eye_facets_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
