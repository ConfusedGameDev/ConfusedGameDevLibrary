// GLSL Studies: Shader Graph node for animal/07_hinged_bivalve_shell_with_growth_lines (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/07_hinged_bivalve_shell_with_growth_lines.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/07_hinged_bivalve_shell_with_growth_lines.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.hinged_bivalve_shell_with_growth_lines</sg:ProviderKey>
///     <sg:DisplayName>Hinged Bivalve Shell with Growth Lines</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Hinged Bivalve Shell with Growth Lines</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, hinged, bivalve, shell, growth, lines, animal</sg:SearchTerms>
///     <sg:Tooltip>Hinged Bivalve Shell with Growth Lines (glsl-studies animal/07_hinged_bivalve_shell_with_growth_lines). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "open"><sg:DisplayName>Open</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_outerColor"><sg:DisplayName>Outer Colour</sg:DisplayName><sg:Default>0.748414, 0.429698, 0.20853</sg:Default></paramhints>
/// <paramhints name = "c_outerShadeColor"><sg:DisplayName>Outer Shade Colour</sg:DisplayName><sg:Default>0.162647, 0.0383107, 0.018701</sg:Default></paramhints>
/// <paramhints name = "c_blotchColor"><sg:DisplayName>Blotch Colour</sg:DisplayName><sg:Default>0.748414, 0.655931, 0.462361</sg:Default></paramhints>
/// <paramhints name = "p_blotchAmount"><sg:DisplayName>Blotch Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "c_innerColor"><sg:DisplayName>Inner Colour</sg:DisplayName><sg:Default>0.868899, 0.767769, 0.587016</sg:Default></paramhints>
/// <paramhints name = "p_ribCount"><sg:DisplayName>Rib Count</sg:DisplayName><sg:Range>6, 40</sg:Range><sg:Default>20</sg:Default></paramhints>
/// <paramhints name = "p_ribHeight"><sg:DisplayName>Rib Height</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.046</sg:Default></paramhints>
/// <paramhints name = "c_hingeColor"><sg:DisplayName>Hinge Colour</sg:DisplayName><sg:Default>0.0683849, 0.0410813, 0.0180381</sg:Default></paramhints>
/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_HingedBivalveShellWithGrowthLines(
    float2 uv, float scale, float resolution, float time, float open, float3 c_outerColor, float3 c_outerShadeColor, float3 c_blotchColor, float p_blotchAmount, float3 c_innerColor, float p_ribCount, float p_ribHeight, float3 c_hingeColor, float timeSpeed, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_hinged_bivalve_shell_with_growth_lines_gsp_outerColor = GlslStudies_LinearToSRGB(c_outerColor);
    gs_animal_hinged_bivalve_shell_with_growth_lines_gsp_outerShadeColor = GlslStudies_LinearToSRGB(c_outerShadeColor);
    gs_animal_hinged_bivalve_shell_with_growth_lines_gsp_blotchColor = GlslStudies_LinearToSRGB(c_blotchColor);
    gs_animal_hinged_bivalve_shell_with_growth_lines_gsp_blotchAmount = p_blotchAmount;
    gs_animal_hinged_bivalve_shell_with_growth_lines_gsp_innerColor = GlslStudies_LinearToSRGB(c_innerColor);
    gs_animal_hinged_bivalve_shell_with_growth_lines_gsp_ribCount = p_ribCount;
    gs_animal_hinged_bivalve_shell_with_growth_lines_gsp_ribHeight = p_ribHeight;
    gs_animal_hinged_bivalve_shell_with_growth_lines_gsp_hingeColor = GlslStudies_LinearToSRGB(c_hingeColor);
    gs_animal_hinged_bivalve_shell_with_growth_lines_uOpen = clamp(open, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_animal_hinged_bivalve_shell_with_growth_lines_mainImage(fragCoord, float2(res, res), time + timeSpeed * _TimeParameters.x, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
