// GLSL Studies: Shader Graph node for animal/08_sea_urchin_spine_sockets (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/08_sea_urchin_spine_sockets.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/08_sea_urchin_spine_sockets.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.sea_urchin_spine_sockets</sg:ProviderKey>
///     <sg:DisplayName>Sea Urchin Spine Sockets</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Sea Urchin Spine Sockets</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, sea, urchin, spine, sockets, animal</sg:SearchTerms>
///     <sg:Tooltip>Sea Urchin Spine Sockets (glsl-studies animal/08_sea_urchin_spine_sockets). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_testColor"><sg:DisplayName>Test Colour</sg:DisplayName><sg:Default>0.507079, 0.342392, 0.223414</sg:Default></paramhints>
/// <paramhints name = "c_testShadeColor"><sg:DisplayName>Test Shade Colour</sg:DisplayName><sg:Default>0.178868, 0.0917802, 0.0757391</sg:Default></paramhints>
/// <paramhints name = "c_tubercleColor"><sg:DisplayName>Tubercle Colour</sg:DisplayName><sg:Default>0.890005, 0.692071, 0.393123</sg:Default></paramhints>
/// <paramhints name = "p_tubercleHeight"><sg:DisplayName>Tubercle Height</sg:DisplayName><sg:Range>0, 0.08</sg:Range><sg:Default>0.033</sg:Default></paramhints>
/// <paramhints name = "p_poreDepth"><sg:DisplayName>Pore Depth</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "p_tubercleSize"><sg:DisplayName>Tubercle Size</sg:DisplayName><sg:Range>0.1, 0.9</sg:Range><sg:Default>0.44</sg:Default></paramhints>
/// <paramhints name = "p_poreDarkness"><sg:DisplayName>Pore Darkness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.37</sg:Default></paramhints>
/// <paramhints name = "c_sandColor"><sg:DisplayName>Sand Colour</sg:DisplayName><sg:Default>0.0946296, 0.0862332, 0.0669664</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_SeaUrchinSpineSockets(
    float2 uv, float scale, float resolution, float3 c_testColor, float3 c_testShadeColor, float3 c_tubercleColor, float p_tubercleHeight, float p_poreDepth, float p_tubercleSize, float p_poreDarkness, float3 c_sandColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_sea_urchin_spine_sockets_gsp_testColor = GlslStudies_LinearToSRGB(c_testColor);
    gs_animal_sea_urchin_spine_sockets_gsp_testShadeColor = GlslStudies_LinearToSRGB(c_testShadeColor);
    gs_animal_sea_urchin_spine_sockets_gsp_tubercleColor = GlslStudies_LinearToSRGB(c_tubercleColor);
    gs_animal_sea_urchin_spine_sockets_gsp_tubercleHeight = p_tubercleHeight;
    gs_animal_sea_urchin_spine_sockets_gsp_poreDepth = p_poreDepth;
    gs_animal_sea_urchin_spine_sockets_gsp_tubercleSize = p_tubercleSize;
    gs_animal_sea_urchin_spine_sockets_gsp_poreDarkness = p_poreDarkness;
    gs_animal_sea_urchin_spine_sockets_gsp_sandColor = GlslStudies_LinearToSRGB(c_sandColor);
    float4 c;
    gs_animal_sea_urchin_spine_sockets_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
