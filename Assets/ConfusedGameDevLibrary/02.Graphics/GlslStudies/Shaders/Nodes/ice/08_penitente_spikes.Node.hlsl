// GLSL Studies: Shader Graph node for ice/08_penitente_spikes (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/08_penitente_spikes.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/08_penitente_spikes.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.penitente_spikes</sg:ProviderKey>
///     <sg:DisplayName>Penitente Spikes</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Penitente Spikes</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, penitente, spikes, ice</sg:SearchTerms>
///     <sg:Tooltip>Penitente Spikes (glsl-studies ice/08_penitente_spikes). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_iceColor"><sg:DisplayName>Ice Colour</sg:DisplayName><sg:Default>0.195994, 0.330344, 0.43388</sg:Default></paramhints>
/// <paramhints name = "c_groundColor"><sg:DisplayName>Ground Colour</sg:DisplayName><sg:Default>0.242867, 0.25295, 0.223414</sg:Default></paramhints>
/// <paramhints name = "c_mountainColor"><sg:DisplayName>Mountain Colour</sg:DisplayName><sg:Default>0.342392, 0.273838, 0.204902</sg:Default></paramhints>
/// <paramhints name = "p_spikeHeight"><sg:DisplayName>Spike Height</sg:DisplayName><sg:Range>0.3, 3</sg:Range><sg:Default>1.68</sg:Default></paramhints>
/// <paramhints name = "p_spikeLean"><sg:DisplayName>Spike Lean</sg:DisplayName><sg:Range>-0.3, 0.6</sg:Range><sg:Default>0.17</sg:Default></paramhints>
/// <paramhints name = "p_spireTaper"><sg:DisplayName>Spire Taper</sg:DisplayName><sg:Range>0.3, 1.5</sg:Range><sg:Default>0.75</sg:Default></paramhints>
/// <paramhints name = "p_fluteDepth"><sg:DisplayName>Flute Depth</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.068</sg:Default></paramhints>
/// <paramhints name = "p_channelContrast"><sg:DisplayName>Channel Contrast</sg:DisplayName><sg:Range>0, 0.25</sg:Range><sg:Default>0.092</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_PenitenteSpikes(
    float2 uv, float scale, float resolution, float3 c_iceColor, float3 c_groundColor, float3 c_mountainColor, float p_spikeHeight, float p_spikeLean, float p_spireTaper, float p_fluteDepth, float p_channelContrast, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_penitente_spikes_gsp_iceColor = GlslStudies_LinearToSRGB(c_iceColor);
    gs_ice_penitente_spikes_gsp_groundColor = GlslStudies_LinearToSRGB(c_groundColor);
    gs_ice_penitente_spikes_gsp_mountainColor = GlslStudies_LinearToSRGB(c_mountainColor);
    gs_ice_penitente_spikes_gsp_spikeHeight = p_spikeHeight;
    gs_ice_penitente_spikes_gsp_spikeLean = p_spikeLean;
    gs_ice_penitente_spikes_gsp_spireTaper = p_spireTaper;
    gs_ice_penitente_spikes_gsp_fluteDepth = p_fluteDepth;
    gs_ice_penitente_spikes_gsp_channelContrast = p_channelContrast;
    float4 c;
    gs_ice_penitente_spikes_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
