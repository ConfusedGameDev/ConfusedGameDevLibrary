// GLSL Studies: Shader Graph node for textiles/04_bobbin_lace_junctions (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies textiles/lib/04_bobbin_lace_junctions.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/04_bobbin_lace_junctions.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.bobbin_lace_junctions</sg:ProviderKey>
///     <sg:DisplayName>Bobbin Lace Junctions</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Bobbin Lace Junctions</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, bobbin, lace, junctions, textiles</sg:SearchTerms>
///     <sg:Tooltip>Bobbin Lace Junctions (glsl-studies textiles/04_bobbin_lace_junctions). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_flaxColor"><sg:DisplayName>Thread Colour</sg:DisplayName><sg:Default>0.767769, 0.614047, 0.377474</sg:Default></paramhints>
/// <paramhints name = "p_threadThickness"><sg:DisplayName>Thread Thickness</sg:DisplayName><sg:Range>0.015, 0.06</sg:Range><sg:Default>0.034</sg:Default></paramhints>
/// <paramhints name = "c_pillowColor"><sg:DisplayName>Pillow Colour</sg:DisplayName><sg:Default>0.0283367, 0.0747332, 0.0917802</sg:Default></paramhints>
/// <paramhints name = "p_pillowWeaveDensity"><sg:DisplayName>Pillow Weave Density</sg:DisplayName><sg:Range>10, 70</sg:Range><sg:Default>39</sg:Default></paramhints>
/// <paramhints name = "c_pinHeadColor"><sg:DisplayName>Pin Head Colour</sg:DisplayName><sg:Default>0.767769, 0.342392, 0.0432336</sg:Default></paramhints>
/// <paramhints name = "p_pinHeadSize"><sg:DisplayName>Pin Head Size</sg:DisplayName><sg:Range>0.02, 0.09</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_BobbinLaceJunctions(
    float2 uv, float scale, float resolution, float3 c_flaxColor, float p_threadThickness, float3 c_pillowColor, float p_pillowWeaveDensity, float3 c_pinHeadColor, float p_pinHeadSize, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_textiles_bobbin_lace_junctions_gsp_flaxColor = GlslStudies_LinearToSRGB(c_flaxColor);
    gs_textiles_bobbin_lace_junctions_gsp_threadThickness = p_threadThickness;
    gs_textiles_bobbin_lace_junctions_gsp_pillowColor = GlslStudies_LinearToSRGB(c_pillowColor);
    gs_textiles_bobbin_lace_junctions_gsp_pillowWeaveDensity = p_pillowWeaveDensity;
    gs_textiles_bobbin_lace_junctions_gsp_pinHeadColor = GlslStudies_LinearToSRGB(c_pinHeadColor);
    gs_textiles_bobbin_lace_junctions_gsp_pinHeadSize = p_pinHeadSize;
    float4 c;
    gs_textiles_bobbin_lace_junctions_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
