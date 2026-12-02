// GLSL Studies: Shader Graph node for sculpt/02_polish (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/02_polish.glsl (MIT). See Third Party Notices.md.
// polish() grinds an input height field down to a plane. The node feeds it
// rawHeight = Relief Height + Built-in Relief * (fbm - 0.5), so it shows lands with nothing connected.
// Left out: polishPoreSd() (exact pinhole distance for SDF marchers) and polishSlope().
// The normal is finite-differenced over the built-in relief only: a connected Relief Height is a
// single sample, so derive its normal from the Height output (Normal From Height) instead.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/02_polish.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_polish_PolishSpec GlslStudies_Polish_Spec(
    float tilt, float tiltAngle, float offset, float knee, float chamfer, float shoulder,
    float grit, float stage, float scratchAngle, float scratchDepth, float scratchLength, float scratchCurve,
    float pores, float poreSize, float poreFill)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    // Plane normal from a tilt off vertical (upstream needs n.y >= 0.2, i.e. tilt <= 1.36 rad).
    float t = clamp(tilt, 0.0, 1.3);
    float3 n = float3(sin(t) * cos(tiltAngle), cos(t), sin(t) * sin(tiltAngle));
    float g = clamp(grit, 0.0005, 0.006);
    return make_gs_sculpt_polish_PolishSpec(
        n, offset, clamp(knee, 0.0, 0.03), clamp(chamfer, 0.0, 0.006), clamp(shoulder, 0.0, 0.9),
        g, clamp(stage, 0.0, 1.0), scratchAngle, clamp(scratchDepth, 0.0, 0.25 * g),
        clamp(pores, 0.0, 0.5), max(poreSize, 1e-3), clamp(poreFill, 0.0, 1.0),
        max(scratchLength, 10.0 * g), clamp(scratchCurve, 0.0, 1.0));
}

// Raw (unpolished) height at plane point q, then polish() on the y-up point (q.x, raw, q.y).
gs_sculpt_polish_Polish GlslStudies_Polish_At(float2 q, float relief, float reliefAmount, float reliefScale,
                                              gs_sculpt_polish_PolishSpec s)
{
    float raw = relief + reliefAmount * (gs_sculpt_fbm(q * reliefScale) - 0.5);
    return gs_sculpt_polish_polish(float3(q.x, raw, q.y), s);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.polish</sg:ProviderKey>
///     <sg:DisplayName>Polish</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Polish</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, polish, flatten, grind, lap, hPolish, scratches, pinholes, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Abrasive flattening of a height field to a plane: land, chamfered edge, arc scratches and pinholes (glsl-studies sculpt/02_polish). Lengths and heights are world units of uv * Scale; the normal covers the built-in relief only.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "relief"><sg:DisplayName>Relief Height</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "reliefAmount"><sg:DisplayName>Built-in Relief</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "reliefScale"><sg:DisplayName>Built-in Relief Scale</sg:DisplayName><sg:Range>0.5, 20</sg:Range><sg:Default>5</sg:Default></paramhints>
/// <paramhints name = "tilt"><sg:DisplayName>Plane Tilt (rad)</sg:DisplayName><sg:Range>0, 1.3</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "tiltAngle"><sg:DisplayName>Tilt Direction (rad)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "offset"><sg:DisplayName>Plane Offset</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "knee"><sg:DisplayName>Knee</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "chamfer"><sg:DisplayName>Chamfer</sg:DisplayName><sg:Range>0, 0.006</sg:Range><sg:Default>0.0012</sg:Default></paramhints>
/// <paramhints name = "shoulder"><sg:DisplayName>Shoulder</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "grit"><sg:DisplayName>Grit</sg:DisplayName><sg:Range>0.0005, 0.006</sg:Range><sg:Default>0.0016</sg:Default></paramhints>
/// <paramhints name = "stage"><sg:DisplayName>Stage</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "scratchAngle"><sg:DisplayName>Scratch Angle (rad)</sg:DisplayName><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "scratchDepth"><sg:DisplayName>Scratch Depth</sg:DisplayName><sg:Range>0, 0.0015</sg:Range><sg:Default>0.0003</sg:Default></paramhints>
/// <paramhints name = "scratchLength"><sg:DisplayName>Scratch Length</sg:DisplayName><sg:Range>0.005, 0.3</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "scratchCurve"><sg:DisplayName>Scratch Curve</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "pores"><sg:DisplayName>Pores</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "poreSize"><sg:DisplayName>Pore Size</sg:DisplayName><sg:Range>0.005, 0.1</sg:Range><sg:Default>0.025</sg:Default></paramhints>
/// <paramhints name = "poreFill"><sg:DisplayName>Pore Fill</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "heightNoPores"><sg:DisplayName>Height (No Pores)</sg:DisplayName></paramhints>
/// <paramhints name = "land"><sg:DisplayName>Land</sg:DisplayName></paramhints>
/// <paramhints name = "removed"><sg:DisplayName>Removed</sg:DisplayName></paramhints>
/// <paramhints name = "scratch"><sg:DisplayName>Scratch</sg:DisplayName></paramhints>
/// <paramhints name = "edge"><sg:DisplayName>Edge</sg:DisplayName></paramhints>
/// <paramhints name = "pore"><sg:DisplayName>Pore Depth</sg:DisplayName></paramhints>
/// <paramhints name = "wornHeight"><sg:DisplayName>Worn Height Above Plane</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Polish(
    float2 uv, float scale, float seed, float relief, float reliefAmount, float reliefScale,
    float tilt, float tiltAngle, float offset, float knee, float chamfer, float shoulder,
    float grit, float stage, float scratchAngle, float scratchDepth, float scratchLength, float scratchCurve,
    float pores, float poreSize, float poreFill,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float heightNoPores, out float land, out float removed,
    out float scratch, out float edge, out float pore, out float wornHeight)
{
    gs_sculpt_polish_PolishSpec s = GlslStudies_Polish_Spec(tilt, tiltAngle, offset, knee, chamfer, shoulder,
        grit, stage, scratchAngle, scratchDepth, scratchLength, scratchCurve, pores, poreSize, poreFill);
    float ra = clamp(reliefAmount, 0.0, 0.2);
    float rs = clamp(reliefScale, 0.5, 20.0);
    float2 q = uv * scale + GlslStudies_SeedOffset(seed);
    float e = max(normalStep, 1e-6);

    gs_sculpt_polish_Polish r = GlslStudies_Polish_At(q, relief, ra, rs, s);
    float hx = GlslStudies_Polish_At(q + float2(e, 0), relief, ra, rs, s).h;
    float hy = GlslStudies_Polish_At(q + float2(0, e), relief, ra, rs, s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    heightNoPores = r.hs;
    land = r.land;
    removed = r.removed;
    scratch = r.scratch;
    edge = r.edge;
    pore = r.pore;
    wornHeight = r.zs;
}
