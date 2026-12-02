// GLSL Studies: Shader Graph node for animal/05_radial_limpet_shell_ribs (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/05_radial_limpet_shell_ribs.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/05_radial_limpet_shell_ribs.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.radial_limpet_shell_ribs</sg:ProviderKey>
///     <sg:DisplayName>Radial Limpet Shell Ribs</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Radial Limpet Shell Ribs</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, radial, limpet, shell, ribs, animal</sg:SearchTerms>
///     <sg:Tooltip>Radial Limpet Shell Ribs (glsl-studies animal/05_radial_limpet_shell_ribs). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_shellColor"><sg:DisplayName>Shell Colour</sg:DisplayName><sg:Default>0.477, 0.380056, 0.195994</sg:Default></paramhints>
/// <paramhints name = "c_shellShadeColor"><sg:DisplayName>Shell Shade Colour</sg:DisplayName><sg:Default>0.0664974, 0.0428705, 0.0196066</sg:Default></paramhints>
/// <paramhints name = "c_bleachedColor"><sg:DisplayName>Bleached Colour</sg:DisplayName><sg:Default>0.692071, 0.620916, 0.406448</sg:Default></paramhints>
/// <paramhints name = "p_bleachAmount"><sg:DisplayName>Bleach Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.78</sg:Default></paramhints>
/// <paramhints name = "p_ribHeight"><sg:DisplayName>Rib Height</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.062</sg:Default></paramhints>
/// <paramhints name = "p_growthLineDepth"><sg:DisplayName>Growth Line Depth</sg:DisplayName><sg:Range>0, 0.012</sg:Range><sg:Default>0.0043</sg:Default></paramhints>
/// <paramhints name = "p_shellHeight"><sg:DisplayName>Shell Height</sg:DisplayName><sg:Range>0.2, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "c_rockColor"><sg:DisplayName>Rock Colour</sg:DisplayName><sg:Default>0.0808869, 0.0835351, 0.0592535</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_RadialLimpetShellRibs(
    float2 uv, float scale, float resolution, float3 c_shellColor, float3 c_shellShadeColor, float3 c_bleachedColor, float p_bleachAmount, float p_ribHeight, float p_growthLineDepth, float p_shellHeight, float3 c_rockColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_radial_limpet_shell_ribs_gsp_shellColor = GlslStudies_LinearToSRGB(c_shellColor);
    gs_animal_radial_limpet_shell_ribs_gsp_shellShadeColor = GlslStudies_LinearToSRGB(c_shellShadeColor);
    gs_animal_radial_limpet_shell_ribs_gsp_bleachedColor = GlslStudies_LinearToSRGB(c_bleachedColor);
    gs_animal_radial_limpet_shell_ribs_gsp_bleachAmount = p_bleachAmount;
    gs_animal_radial_limpet_shell_ribs_gsp_ribHeight = p_ribHeight;
    gs_animal_radial_limpet_shell_ribs_gsp_growthLineDepth = p_growthLineDepth;
    gs_animal_radial_limpet_shell_ribs_gsp_shellHeight = p_shellHeight;
    gs_animal_radial_limpet_shell_ribs_gsp_rockColor = GlslStudies_LinearToSRGB(c_rockColor);
    float4 c;
    gs_animal_radial_limpet_shell_ribs_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
