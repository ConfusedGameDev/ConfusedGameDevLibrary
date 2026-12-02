// GLSL Studies: Shader Graph node for sculpt/17_weldbead (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/17_weldbead.glsl (MIT). See Third Party Notices.md.
// The study lays a fillet weld in the corner between two caller-supplied parts. The node hosts it on a
// flat slab: the uv plane is the two parent surfaces unfolded about a straight seam that runs along U
// through uv.y = 0.5 (part B's surface above the seam, part A's below), the study is evaluated on those
// surfaces and Height = -(returned distance), the weld's relief over the plates. Corner Fold = 1 instead
// gives the true 90 degree corner seen along its bisector (the plates rise as |v| on both sides).
// Left out: spatterCell and hazVariation stay at upstream defaults; other joint angles and curved seams.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/17_weldbead.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_weldbead_WeldBeadSpec GlslStudies_Weldbead_Spec(
    float legA, float legB, float convexity, float toeRadius,
    float ripplePitch, float rippleRelief, float rippleShape, float rippleLag, float rippleJitter,
    float start, float end, float startBulge, float startLength, float craterDepth, float craterLength,
    float pinholeRadius, float restartInterval, float restartHump, float undercutDepth, float undercutWidth,
    float spatterChance, float spatterSize, float spatterReach, float hazWidth)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    gs_sculpt_weldbead_WeldBeadSpec s = gs_sculpt_weldbead_weldBeadSpec();
    s.legA = max(legA, 1e-3);
    s.legB = max(legB, 1e-3);
    s.convexity = clamp(convexity, -0.3, 0.3);
    s.toeRadius = max(toeRadius, 0.0);
    s.ripplePitch = max(ripplePitch, 1e-3);
    s.rippleRelief = max(rippleRelief, 0.0);
    s.rippleShape = clamp(rippleShape, 1.0, 3.0);
    s.rippleLag = max(rippleLag, 0.0);
    s.rippleJitter = clamp(rippleJitter, 0.0, 0.3);
    s.start = start;
    s.end = max(end, start + 1e-3);
    s.startBulge = max(startBulge, 0.0);
    s.startLength = max(startLength, 0.0);
    s.craterDepth = max(craterDepth, 0.0);
    s.craterLength = max(craterLength, 0.0);
    s.pinholeRadius = max(pinholeRadius, 0.0);
    s.restartInterval = max(restartInterval, 0.0);
    s.restartHump = max(restartHump, 0.0);
    s.undercutDepth = max(undercutDepth, 0.0);
    s.undercutWidth = max(undercutWidth, 0.0);
    s.spatterChance = clamp(spatterChance, 0.0, 1.0);
    s.spatterSize = clamp(spatterSize, 0.0, 0.49 * s.spatterCell);
    s.spatterReach = max(spatterReach, 0.0);
    s.hazWidth = max(hazWidth, 0.0);
    return s;
}

// p.x = arc length along the seam, p.y = signed distance across it on the unfolded parent surfaces.
// k = 1 on the unfolded sheet, sqrt(2) for the corner seen along its bisector.
gs_sculpt_weldbead_WeldBead GlslStudies_Weldbead_At(float2 p, float k, gs_sculpt_weldbead_WeldBeadSpec s)
{
    return gs_sculpt_weldbead_weldBead(max(p.y, 0.0) * k, max(-p.y, 0.0) * k, p.x, s);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.weldbead</sg:ProviderKey>
///     <sg:DisplayName>Weld Bead</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Weld Bead</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, weld, bead, fillet, seam, ripple, spatter, heat affected zone, metal, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Fillet weld bead with ripples, start bulge, end crater, restarts, undercut, spatter and a heat-zone mask, along a straight seam through uv.y 0.5 on the two parent plates unfolded flat (Corner Fold 1 = true corner seen along its bisector); other joint shapes are not exposed (glsl-studies sculpt/17_weldbead). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "cornerFold"><sg:DisplayName>Corner Fold</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "start"><sg:DisplayName>Seam Start</sg:DisplayName><sg:Default>-0.4</sg:Default></paramhints>
/// <paramhints name = "end"><sg:DisplayName>Seam End</sg:DisplayName><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "legA"><sg:DisplayName>Leg A</sg:DisplayName><sg:Range>0.02, 0.3</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "legB"><sg:DisplayName>Leg B</sg:DisplayName><sg:Range>0.02, 0.3</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "convexity"><sg:DisplayName>Convexity</sg:DisplayName><sg:Range>-0.3, 0.3</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "toeRadius"><sg:DisplayName>Toe Radius</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.008</sg:Default></paramhints>
/// <paramhints name = "ripplePitch"><sg:DisplayName>Ripple Pitch</sg:DisplayName><sg:Range>0.005, 0.1</sg:Range><sg:Default>0.021</sg:Default></paramhints>
/// <paramhints name = "rippleRelief"><sg:DisplayName>Ripple Relief</sg:DisplayName><sg:Range>0, 0.005</sg:Range><sg:Default>0.0007</sg:Default></paramhints>
/// <paramhints name = "rippleShape"><sg:DisplayName>Ripple Shape</sg:DisplayName><sg:Range>1, 3</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "rippleLag"><sg:DisplayName>Ripple Lag</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "rippleJitter"><sg:DisplayName>Ripple Jitter</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "startBulge"><sg:DisplayName>Start Bulge</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "startLength"><sg:DisplayName>Start Length</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "craterDepth"><sg:DisplayName>Crater Depth</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.006</sg:Default></paramhints>
/// <paramhints name = "craterLength"><sg:DisplayName>Crater Length</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.09</sg:Default></paramhints>
/// <paramhints name = "pinholeRadius"><sg:DisplayName>Pinhole Radius</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.0025</sg:Default></paramhints>
/// <paramhints name = "restartInterval"><sg:DisplayName>Restart Interval</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "restartHump"><sg:DisplayName>Restart Hump</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "undercutDepth"><sg:DisplayName>Undercut Depth</sg:DisplayName><sg:Range>0, 0.003</sg:Range><sg:Default>0.0004</sg:Default></paramhints>
/// <paramhints name = "undercutWidth"><sg:DisplayName>Undercut Width</sg:DisplayName><sg:Range>0, 0.02</sg:Range><sg:Default>0.003</sg:Default></paramhints>
/// <paramhints name = "spatterChance"><sg:DisplayName>Spatter Chance</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "spatterSize"><sg:DisplayName>Spatter Size</sg:DisplayName><sg:Range>0, 0.0147</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "spatterReach"><sg:DisplayName>Spatter Reach</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "hazWidth"><sg:DisplayName>Heat Zone Width</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.001</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "beadMask"><sg:DisplayName>Bead Mask</sg:DisplayName></paramhints>
/// <paramhints name = "ripplePhase"><sg:DisplayName>Ripple Phase</sg:DisplayName></paramhints>
/// <paramhints name = "toeDistance"><sg:DisplayName>Toe Distance</sg:DisplayName></paramhints>
/// <paramhints name = "heatZone"><sg:DisplayName>Heat Zone</sg:DisplayName></paramhints>
/// <paramhints name = "spatterMask"><sg:DisplayName>Spatter Mask</sg:DisplayName></paramhints>
/// <paramhints name = "runId"><sg:DisplayName>Run ID</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Weldbead(
    float2 uv, float scale, float seed, float cornerFold, float start, float end,
    float legA, float legB, float convexity, float toeRadius,
    float ripplePitch, float rippleRelief, float rippleShape, float rippleLag, float rippleJitter,
    float startBulge, float startLength, float craterDepth, float craterLength, float pinholeRadius,
    float restartInterval, float restartHump, float undercutDepth, float undercutWidth,
    float spatterChance, float spatterSize, float spatterReach, float hazWidth,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float beadMask, out float ripplePhase, out float toeDistance,
    out float heatZone, out float spatterMask, out float runId)
{
    // The seed slides the seam coordinate (start and end move with it), which reshuffles every
    // seam-indexed variation: spatter, undercut, heat-zone width, ripple jitter stays run-relative.
    float so = GlslStudies_SeedOffset(seed).x;
    gs_sculpt_weldbead_WeldBeadSpec s = GlslStudies_Weldbead_Spec(legA, legB, convexity, toeRadius,
        ripplePitch, rippleRelief, rippleShape, rippleLag, rippleJitter, start + so, end + so,
        startBulge, startLength, craterDepth, craterLength, pinholeRadius, restartInterval, restartHump,
        undercutDepth, undercutWidth, spatterChance, spatterSize, spatterReach, hazWidth);
    float fold = saturate(cornerFold);
    float k = lerp(1.0, 1.41421356, fold);
    float2 p = (uv - 0.5) * scale + float2(so, 0.0);
    float e = max(normalStep, 1e-5);

    gs_sculpt_weldbead_WeldBead r = GlslStudies_Weldbead_At(p, k, s);
    float h = fold * abs(p.y) - r.d;
    float hx = fold * abs(p.y) - GlslStudies_Weldbead_At(p + float2(e, 0), k, s).d;
    float hy = fold * abs(p.y + e) - GlslStudies_Weldbead_At(p + float2(0, e), k, s).d;

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    beadMask = r.bead;
    ripplePhase = r.ripple;
    toeDistance = r.toe;
    heatZone = r.haz;
    spatterMask = r.spatter;
    runId = r.run;
}
