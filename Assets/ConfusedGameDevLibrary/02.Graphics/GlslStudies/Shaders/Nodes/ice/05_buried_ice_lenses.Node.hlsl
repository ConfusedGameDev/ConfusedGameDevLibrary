// GLSL Studies: Shader Graph node for ice/05_buried_ice_lenses (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/05_buried_ice_lenses.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/05_buried_ice_lenses.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.buried_ice_lenses</sg:ProviderKey>
///     <sg:DisplayName>Buried Ice Lenses</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Buried Ice Lenses</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, buried, ice, lenses</sg:SearchTerms>
///     <sg:Tooltip>Buried Ice Lenses (glsl-studies ice/05_buried_ice_lenses). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_lensColor"><sg:DisplayName>Lens Ice Colour</sg:DisplayName><sg:Default>0.447988, 0.554222, 0.507079</sg:Default></paramhints>
/// <paramhints name = "c_lensShadeColor"><sg:DisplayName>Lens Shade Colour</sg:DisplayName><sg:Default>0.0508761, 0.100482, 0.106539</sg:Default></paramhints>
/// <paramhints name = "c_soilColor"><sg:DisplayName>Soil Colour</sg:DisplayName><sg:Default>0.170645, 0.0788041, 0.0346841</sg:Default></paramhints>
/// <paramhints name = "c_soilShadeColor"><sg:DisplayName>Soil Shade Colour</sg:DisplayName><sg:Default>0.010336, 0.00633137, 0.00411827</sg:Default></paramhints>
/// <paramhints name = "p_lensThickness"><sg:DisplayName>Lens Thickness</sg:DisplayName><sg:Range>0, 0.12</sg:Range><sg:Default>0.045</sg:Default></paramhints>
/// <paramhints name = "p_lensContinuity"><sg:DisplayName>Lens Continuity</sg:DisplayName><sg:Range>-0.5, 1</sg:Range><sg:Default>0.32</sg:Default></paramhints>
/// <paramhints name = "p_gritInclusion"><sg:DisplayName>Grit Inclusion</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.74</sg:Default></paramhints>
/// <paramhints name = "p_frostContrast"><sg:DisplayName>Frost Contrast</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.18</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_BuriedIceLenses(
    float2 uv, float scale, float resolution, float3 c_lensColor, float3 c_lensShadeColor, float3 c_soilColor, float3 c_soilShadeColor, float p_lensThickness, float p_lensContinuity, float p_gritInclusion, float p_frostContrast, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_buried_ice_lenses_gsp_lensColor = GlslStudies_LinearToSRGB(c_lensColor);
    gs_ice_buried_ice_lenses_gsp_lensShadeColor = GlslStudies_LinearToSRGB(c_lensShadeColor);
    gs_ice_buried_ice_lenses_gsp_soilColor = GlslStudies_LinearToSRGB(c_soilColor);
    gs_ice_buried_ice_lenses_gsp_soilShadeColor = GlslStudies_LinearToSRGB(c_soilShadeColor);
    gs_ice_buried_ice_lenses_gsp_lensThickness = p_lensThickness;
    gs_ice_buried_ice_lenses_gsp_lensContinuity = p_lensContinuity;
    gs_ice_buried_ice_lenses_gsp_gritInclusion = p_gritInclusion;
    gs_ice_buried_ice_lenses_gsp_frostContrast = p_frostContrast;
    float4 c;
    gs_ice_buried_ice_lenses_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
