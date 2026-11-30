// GLSL Studies: Shader Graph node for sculpt/01_terrace (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/01_terrace.glsl (MIT). See Third Party Notices.md.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/01_terrace.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_terrace_TerraceSpec GlslStudies_Terrace_Spec(
    float steps, float jitter, float batter, float crest, float talus, float backSlope,
    float bund, float bundWidth, float water, float breakup, float breakupScale,
    float gully, float gullyScale, float gullyCut, float rows, float rowDepth)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    float bundC = clamp(bund, 0.0, 0.3);
    return make_gs_sculpt_terrace_TerraceSpec(
        max(steps, 0.01), clamp(jitter, 0.0, 0.45), clamp(batter, 0.05, 0.6), clamp(crest, 0.0, 0.4),
        clamp(talus, 0.0, 0.5), clamp(backSlope, 0.0, 0.2),
        bundC, clamp(bundWidth, 0.01, 0.1), clamp(water, 0.0, max(bundC - 1e-4, 0.0)),
        clamp(breakup, 0.0, 1.0), max(breakupScale, 1e-3), clamp(gully, 0.0, 0.1), max(gullyScale, 1e-3),
        clamp(gullyCut, 0.0, 0.5), clamp(rows, 0.0, 40.0), clamp(rowDepth, 0.0, 0.03));
}

// The study terraces an input height field x over the plane p. The node builds x as a ramp
// along U (baseHeight + slope * p.x) so it shows terraces with nothing connected.
gs_sculpt_terrace_Terrace GlslStudies_Terrace_At(float2 p, float baseHeight, float slope, float2 seedOffset,
                                                 gs_sculpt_terrace_TerraceSpec s)
{
    float x = baseHeight + slope * p.x;
    return gs_sculpt_terrace_terrace(x, p + seedOffset, s);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.terrace</sg:ProviderKey>
///     <sg:DisplayName>Terrace</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Terrace</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, terrace, paddy, height, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Irrigated paddy terraces: levels, battered risers, bunds, talus and crop rows (glsl-studies sculpt/01_terrace).</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>4</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "baseHeight"><sg:DisplayName>Base Height</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slope"><sg:DisplayName>Slope</sg:DisplayName><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "steps"><sg:DisplayName>Steps</sg:DisplayName><sg:Range>1, 32</sg:Range><sg:Default>8</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Jitter</sg:DisplayName><sg:Range>0, 0.45</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "batter"><sg:DisplayName>Batter</sg:DisplayName><sg:Range>0.05, 0.6</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "crest"><sg:DisplayName>Crest</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "talus"><sg:DisplayName>Talus</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.16</sg:Default></paramhints>
/// <paramhints name = "backSlope"><sg:DisplayName>Back Slope</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "bund"><sg:DisplayName>Bund</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "bundWidth"><sg:DisplayName>Bund Width</sg:DisplayName><sg:Range>0.01, 0.1</sg:Range><sg:Default>0.035</sg:Default></paramhints>
/// <paramhints name = "water"><sg:DisplayName>Water</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.055</sg:Default></paramhints>
/// <paramhints name = "breakup"><sg:DisplayName>Breakup</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "breakupScale"><sg:DisplayName>Breakup Scale</sg:DisplayName><sg:Range>0.05, 4</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "gully"><sg:DisplayName>Gully</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.035</sg:Default></paramhints>
/// <paramhints name = "gullyScale"><sg:DisplayName>Gully Scale</sg:DisplayName><sg:Range>0.05, 4</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "gullyCut"><sg:DisplayName>Gully Cut</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "rows"><sg:DisplayName>Rows</sg:DisplayName><sg:Range>0, 40</sg:Range><sg:Default>18</sg:Default></paramhints>
/// <paramhints name = "rowDepth"><sg:DisplayName>Row Depth</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.025</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "waterHeight"><sg:DisplayName>Water Height</sg:DisplayName></paramhints>
/// <paramhints name = "level"><sg:DisplayName>Level</sg:DisplayName></paramhints>
/// <paramhints name = "levelId"><sg:DisplayName>Level ID</sg:DisplayName></paramhints>
/// <paramhints name = "phase"><sg:DisplayName>Phase</sg:DisplayName></paramhints>
/// <paramhints name = "tread"><sg:DisplayName>Tread</sg:DisplayName></paramhints>
/// <paramhints name = "riser"><sg:DisplayName>Riser</sg:DisplayName></paramhints>
/// <paramhints name = "bundMask"><sg:DisplayName>Bund Mask</sg:DisplayName></paramhints>
/// <paramhints name = "foot"><sg:DisplayName>Foot</sg:DisplayName></paramhints>
/// <paramhints name = "rowsMask"><sg:DisplayName>Rows Mask</sg:DisplayName></paramhints>
/// <paramhints name = "gullyMask"><sg:DisplayName>Gully Mask</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Terrace(
    float2 uv, float scale, float seed, float baseHeight, float slope,
    float steps, float jitter, float batter, float crest, float talus, float backSlope,
    float bund, float bundWidth, float water, float breakup, float breakupScale,
    float gully, float gullyScale, float gullyCut, float rows, float rowDepth,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float waterHeight, out float level, out float levelId, out float phase,
    out float tread, out float riser, out float bundMask, out float foot, out float rowsMask, out float gullyMask)
{
    gs_sculpt_terrace_TerraceSpec s = GlslStudies_Terrace_Spec(steps, jitter, batter, crest, talus, backSlope,
        bund, bundWidth, water, breakup, breakupScale, gully, gullyScale, gullyCut, rows, rowDepth);
    float2 p = uv * scale;
    float2 so = GlslStudies_SeedOffset(seed);
    float e = max(normalStep, 1e-5);

    gs_sculpt_terrace_Terrace r = GlslStudies_Terrace_At(p, baseHeight, slope, so, s);
    float hx = GlslStudies_Terrace_At(p + float2(e, 0), baseHeight, slope, so, s).h;
    float hy = GlslStudies_Terrace_At(p + float2(0, e), baseHeight, slope, so, s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    waterHeight = r.water;
    level = r.level;
    levelId = r.id;
    phase = r.f;
    tread = r.tread;
    riser = r.riser;
    bundMask = r.bund;
    foot = r.foot;
    rowsMask = r.rows;
    gullyMask = r.gully;
}
