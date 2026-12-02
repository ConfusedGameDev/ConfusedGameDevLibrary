// GLSL Studies: Shader Graph node for plants/09_packed_pomegranate_arils (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/09_packed_pomegranate_arils.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/09_packed_pomegranate_arils.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.packed_pomegranate_arils</sg:ProviderKey>
///     <sg:DisplayName>Packed Pomegranate Arils</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Packed Pomegranate Arils</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, packed, pomegranate, arils, plants</sg:SearchTerms>
///     <sg:Tooltip>Packed Pomegranate Arils (glsl-studies plants/09_packed_pomegranate_arils). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_arilColor"><sg:DisplayName>Aril Colour</sg:DisplayName><sg:Default>0.710566, 0.00531504, 0.0173891</sg:Default></paramhints>
/// <paramhints name = "c_arilShadeColor"><sg:DisplayName>Aril Shade Colour</sg:DisplayName><sg:Default>0.154872, 0.000928793, 0.00440085</sg:Default></paramhints>
/// <paramhints name = "p_arilDensity"><sg:DisplayName>Aril Density</sg:DisplayName><sg:Range>4, 20</sg:Range><sg:Default>9.1</sg:Default></paramhints>
/// <paramhints name = "c_rindColor"><sg:DisplayName>Rind Colour</sg:DisplayName><sg:Default>0.603827, 0.0219809, 0.0111437</sg:Default></paramhints>
/// <paramhints name = "c_pithColor"><sg:DisplayName>Pith Colour</sg:DisplayName><sg:Default>0.955105, 0.748414, 0.420033</sg:Default></paramhints>
/// <paramhints name = "p_pithWallWidth"><sg:DisplayName>Pith Wall Width</sg:DisplayName><sg:Range>0, 0.12</sg:Range><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "c_backgroundColor"><sg:DisplayName>Background Colour</sg:DisplayName><sg:Default>0.0592535, 0.0340472, 0.0321777</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_PackedPomegranateArils(
    float2 uv, float scale, float resolution, float3 c_arilColor, float3 c_arilShadeColor, float p_arilDensity, float3 c_rindColor, float3 c_pithColor, float p_pithWallWidth, float3 c_backgroundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_packed_pomegranate_arils_gsp_arilColor = GlslStudies_LinearToSRGB(c_arilColor);
    gs_plants_packed_pomegranate_arils_gsp_arilShadeColor = GlslStudies_LinearToSRGB(c_arilShadeColor);
    gs_plants_packed_pomegranate_arils_gsp_arilDensity = p_arilDensity;
    gs_plants_packed_pomegranate_arils_gsp_rindColor = GlslStudies_LinearToSRGB(c_rindColor);
    gs_plants_packed_pomegranate_arils_gsp_pithColor = GlslStudies_LinearToSRGB(c_pithColor);
    gs_plants_packed_pomegranate_arils_gsp_pithWallWidth = p_pithWallWidth;
    gs_plants_packed_pomegranate_arils_gsp_backgroundColor = GlslStudies_LinearToSRGB(c_backgroundColor);
    float4 c;
    gs_plants_packed_pomegranate_arils_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
