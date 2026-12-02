// GLSL Studies: Shader Graph node for sculpt/10_weave (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/10_weave.glsl (MIT). See Third Party Notices.md.
// The woven height field weave() only: the fibre helpers (weaveHelix, weaveThread) and the scene's
// loose-fibre pass are not exposed. One thread per unit of uv * Scale (the pitch).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/10_weave.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_weave_WeaveSpec GlslStudies_Weave_Spec(
    float repeat, float up, float stepShift, float group, float width, float thick, float crimp,
    float floatSag, float press, float kind, float plies, float twist, float plyDepth, float fuzz,
    float slub, float jitter, float floorLevel, float clearance, float flank, float balance)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    // The lifting plan takes whole numbers (as floats): round them.
    float rep = clamp(round(repeat), 1.0, 16.0);
    return make_gs_sculpt_weave_WeaveSpec(
        rep, clamp(round(up), 0.0, rep), clamp(round(stepShift), -8.0, 8.0), clamp(round(group), 1.0, 8.0),
        clamp(width, 0.4, 1.1), clamp(thick, 0.15, 1.0), clamp(crimp, 0.0, 1.5), clamp(floatSag, 0.4, 1.0),
        clamp(press, 0.0, 1.0), clamp(kind, 0.0, 1.0), clamp(plies, 1.0, 5.0), clamp(twist, -3.0, 3.0),
        clamp(plyDepth, 0.0, 1.0), clamp(fuzz, 0.0, 0.3), clamp(slub, 0.0, 1.0), clamp(jitter, 0.0, 0.5),
        clamp(floorLevel, -3.0, -0.5), clamp(clearance, 0.0, 1.0), clamp(flank, 0.8, 3.0),
        clamp(balance, -1.0, 1.0));
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.weave</sg:ProviderKey>
///     <sg:DisplayName>Weave</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Weave</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, weave, cloth, fabric, twill, satin, basket, wicker, cane, thread, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Interlaced warp and weft threads from one lifting plan: plain, twill, satin or basket, plied yarn or cane strips (glsl-studies sculpt/10_weave). Height is in pitch units (one thread per unit of uv * Scale).</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale (Threads)</sg:DisplayName><sg:Default>8</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "repeat"><sg:DisplayName>Plan Repeat</sg:DisplayName><sg:Range>1, 16</sg:Range><sg:Default>4</sg:Default></paramhints>
/// <paramhints name = "up"><sg:DisplayName>Plan Up</sg:DisplayName><sg:Range>0, 16</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "stepShift"><sg:DisplayName>Plan Step</sg:DisplayName><sg:Range>-8, 8</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "group"><sg:DisplayName>Plan Group</sg:DisplayName><sg:Range>1, 8</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Thread Width</sg:DisplayName><sg:Range>0.4, 1.1</sg:Range><sg:Default>0.86</sg:Default></paramhints>
/// <paramhints name = "thick"><sg:DisplayName>Thread Thickness</sg:DisplayName><sg:Range>0.15, 1</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "crimp"><sg:DisplayName>Crimp</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "floatSag"><sg:DisplayName>Float Sag</sg:DisplayName><sg:Range>0.4, 1</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "press"><sg:DisplayName>Press</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "kind"><sg:DisplayName>Kind (Yarn to Cane)</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "plies"><sg:DisplayName>Plies</sg:DisplayName><sg:Range>1, 5</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "twist"><sg:DisplayName>Twist</sg:DisplayName><sg:Range>-3, 3</sg:Range><sg:Default>1.4</sg:Default></paramhints>
/// <paramhints name = "plyDepth"><sg:DisplayName>Ply Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "fuzz"><sg:DisplayName>Fuzz</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "slub"><sg:DisplayName>Slub</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Width Jitter</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "floorLevel"><sg:DisplayName>Floor Level</sg:DisplayName><sg:Range>-3, -0.5</sg:Range><sg:Default>-1.5</sg:Default></paramhints>
/// <paramhints name = "clearance"><sg:DisplayName>Clearance</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "flank"><sg:DisplayName>Flank Slope</sg:DisplayName><sg:Range>0.8, 3</sg:Range><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "balance"><sg:DisplayName>Crimp Balance</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "threadId"><sg:DisplayName>Thread ID</sg:DisplayName></paramhints>
/// <paramhints name = "warp"><sg:DisplayName>Warp Mask</sg:DisplayName></paramhints>
/// <paramhints name = "along"><sg:DisplayName>Along</sg:DisplayName></paramhints>
/// <paramhints name = "across"><sg:DisplayName>Across</sg:DisplayName></paramhints>
/// <paramhints name = "plyPhase"><sg:DisplayName>Ply Phase</sg:DisplayName></paramhints>
/// <paramhints name = "occ"><sg:DisplayName>Crossing Shadow</sg:DisplayName></paramhints>
/// <paramhints name = "gap"><sg:DisplayName>Gap Mask</sg:DisplayName></paramhints>
/// <paramhints name = "threadIndex"><sg:DisplayName>Thread Index</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Weave(
    float2 uv, float scale, float seed,
    float repeat, float up, float stepShift, float group, float width, float thick, float crimp,
    float floatSag, float press, float kind, float plies, float twist, float plyDepth, float fuzz,
    float slub, float jitter, float floorLevel, float clearance, float flank, float balance,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float threadId, out float warp, out float along, out float across,
    out float plyPhase, out float occ, out float gap, out float threadIndex)
{
    gs_sculpt_weave_WeaveSpec s = GlslStudies_Weave_Spec(repeat, up, stepShift, group, width, thick, crimp,
        floatSag, press, kind, plies, twist, plyDepth, fuzz, slub, jitter, floorLevel, clearance, flank, balance);
    // Whole-thread seed offset: the lattice stays aligned to uv, only the per-thread randoms change.
    float2 p = uv * scale + floor(GlslStudies_SeedOffset(seed));
    float e = max(normalStep, 1e-5);

    gs_sculpt_weave_Weave w = gs_sculpt_weave_weave(p, s);
    float hx = gs_sculpt_weave_weave(p + float2(e, 0), s).h;
    float hy = gs_sculpt_weave_weave(p + float2(0, e), s).h;

    height = w.h;
    normalTS = GlslStudies_NormalFromHeights(w.h, hx, hy, e, normalStrength);
    threadId = w.id;
    warp = w.warp;
    along = w.along;
    across = w.across;
    plyPhase = w.twist;
    occ = w.occ;
    gap = w.gap;
    threadIndex = w.index;
}
