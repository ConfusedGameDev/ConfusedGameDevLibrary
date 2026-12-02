// GLSL Studies: Shader Graph node for plants/05_buttress_root_flare (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies plants/lib/05_buttress_root_flare.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/plants/05_buttress_root_flare.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.plants.buttress_root_flare</sg:ProviderKey>
///     <sg:DisplayName>Buttress Root Flare</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Plants</sg:SearchCategory>
///     <sg:SearchName>Buttress Root Flare</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, buttress, root, flare, plants</sg:SearchTerms>
///     <sg:Tooltip>Buttress Root Flare (glsl-studies plants/05_buttress_root_flare). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_barkColor"><sg:DisplayName>Bark Colour</sg:DisplayName><sg:Default>0.284647, 0.223414, 0.134274</sg:Default></paramhints>
/// <paramhints name = "c_barkShadeColor"><sg:DisplayName>Bark Shade Colour</sg:DisplayName><sg:Default>0.0683849, 0.0529008, 0.0373008</sg:Default></paramhints>
/// <paramhints name = "c_mossColor"><sg:DisplayName>Moss Colour</sg:DisplayName><sg:Default>0.0683849, 0.0873265, 0.0263855</sg:Default></paramhints>
/// <paramhints name = "p_mossAmount"><sg:DisplayName>Moss Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.56</sg:Default></paramhints>
/// <paramhints name = "p_rootReach"><sg:DisplayName>Root Reach</sg:DisplayName><sg:Range>0.1, 1.6</sg:Range><sg:Default>0.81</sg:Default></paramhints>
/// <paramhints name = "p_rootThickness"><sg:DisplayName>Root Thickness</sg:DisplayName><sg:Range>0.03, 0.3</sg:Range><sg:Default>0.139</sg:Default></paramhints>
/// <paramhints name = "c_soilColor"><sg:DisplayName>Soil Colour</sg:DisplayName><sg:Default>0.11928, 0.0727448, 0.0266593</sg:Default></paramhints>
/// <paramhints name = "c_leafLitterColor"><sg:DisplayName>Leaf Litter Colour</sg:DisplayName><sg:Default>0.342392, 0.170645, 0.0379723</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Plants_ButtressRootFlare(
    float2 uv, float scale, float resolution, float3 c_barkColor, float3 c_barkShadeColor, float3 c_mossColor, float p_mossAmount, float p_rootReach, float p_rootThickness, float3 c_soilColor, float3 c_leafLitterColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_plants_buttress_root_flare_gsp_barkColor = GlslStudies_LinearToSRGB(c_barkColor);
    gs_plants_buttress_root_flare_gsp_barkShadeColor = GlslStudies_LinearToSRGB(c_barkShadeColor);
    gs_plants_buttress_root_flare_gsp_mossColor = GlslStudies_LinearToSRGB(c_mossColor);
    gs_plants_buttress_root_flare_gsp_mossAmount = p_mossAmount;
    gs_plants_buttress_root_flare_gsp_rootReach = p_rootReach;
    gs_plants_buttress_root_flare_gsp_rootThickness = p_rootThickness;
    gs_plants_buttress_root_flare_gsp_soilColor = GlslStudies_LinearToSRGB(c_soilColor);
    gs_plants_buttress_root_flare_gsp_leafLitterColor = GlslStudies_LinearToSRGB(c_leafLitterColor);
    float4 c;
    gs_plants_buttress_root_flare_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
