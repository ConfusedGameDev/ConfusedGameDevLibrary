// GLSL Studies: Shader Graph node for ice/10_compressed_footprint_with_displaced_snow (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies ice/lib/10_compressed_footprint_with_displaced_snow.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/ice/10_compressed_footprint_with_displaced_snow.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.ice.compressed_footprint_with_displaced_snow</sg:ProviderKey>
///     <sg:DisplayName>Compressed Footprint with Displaced Snow</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Ice</sg:SearchCategory>
///     <sg:SearchName>Compressed Footprint with Displaced Snow</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, compressed, footprint, displaced, snow, ice</sg:SearchTerms>
///     <sg:Tooltip>Compressed Footprint with Displaced Snow (glsl-studies ice/10_compressed_footprint_with_displaced_snow). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "pressure"><sg:DisplayName>Pressure</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_snowColor"><sg:DisplayName>Snow Colour</sg:DisplayName><sg:Default>0.807346, 0.868899, 0.911408</sg:Default></paramhints>
/// <paramhints name = "c_compactedColor"><sg:DisplayName>Compacted Snow Colour</sg:DisplayName><sg:Default>0.554222, 0.67386, 0.767769</sg:Default></paramhints>
/// <paramhints name = "p_printDepth"><sg:DisplayName>Print Depth</sg:DisplayName><sg:Range>0.02, 0.25</sg:Range><sg:Default>0.137</sg:Default></paramhints>
/// <paramhints name = "p_treadDepth"><sg:DisplayName>Tread Depth</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.038</sg:Default></paramhints>
/// <paramhints name = "p_bermHeight"><sg:DisplayName>Berm Height</sg:DisplayName><sg:Range>0, 0.25</sg:Range><sg:Default>0.093</sg:Default></paramhints>
/// <paramhints name = "p_chunkSize"><sg:DisplayName>Snow Chunk Size</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "p_snowUndulation"><sg:DisplayName>Snow Undulation</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.067</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Ice_CompressedFootprintWithDisplacedSnow(
    float2 uv, float scale, float resolution, float pressure, float3 c_snowColor, float3 c_compactedColor, float p_printDepth, float p_treadDepth, float p_bermHeight, float p_chunkSize, float p_snowUndulation, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_ice_compressed_footprint_with_displaced_snow_gsp_snowColor = GlslStudies_LinearToSRGB(c_snowColor);
    gs_ice_compressed_footprint_with_displaced_snow_gsp_compactedColor = GlslStudies_LinearToSRGB(c_compactedColor);
    gs_ice_compressed_footprint_with_displaced_snow_gsp_printDepth = p_printDepth;
    gs_ice_compressed_footprint_with_displaced_snow_gsp_treadDepth = p_treadDepth;
    gs_ice_compressed_footprint_with_displaced_snow_gsp_bermHeight = p_bermHeight;
    gs_ice_compressed_footprint_with_displaced_snow_gsp_chunkSize = p_chunkSize;
    gs_ice_compressed_footprint_with_displaced_snow_gsp_snowUndulation = p_snowUndulation;
    gs_ice_compressed_footprint_with_displaced_snow_uPressure = clamp(pressure, -1.0, 1.0);   // Shader Graph does not enforce slider ranges
    float4 c;
    gs_ice_compressed_footprint_with_displaced_snow_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
