// GLSL Studies: Shader Graph node for sculpt/07_knurl (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/07_knurl.glsl (MIT). See Third Party Notices.md.
// knurl(): the formed knurl band with its run-in taper, bulge, relief grooves, double tracking and
// the turning feed marks outside the band. uv * Scale = (circumferential arc length, axial position)
// in world units; Height is the radial displacement in the same units.
// Left out: knurlBound() / knurlSlope() (march bounds) and the standalone knurlTurning() helper.
// Seed slides the pattern around the part (U only), so the band stays where Band Start / End put it.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/07_knurl.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_knurl_KnurlSpec GlslStudies_Knurl_Spec(
    float kind, float pitch, float helix, float toothAngle, float truncation, float rootRadius, float burr,
    float bandStart, float bandEnd, float runIn, float bulge, float reliefWidth, float reliefDepth,
    float doubleTrack, float trackShift, float feed, float noseRadius, float edgeRadius, float circumference)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    float pt = max(pitch, 1e-3);
    return make_gs_sculpt_knurl_KnurlSpec(
        (int)clamp(round(kind), 0.0, 3.0), pt, clamp(helix, 0.0, 0.8), clamp(toothAngle, 1.0472, 1.7453),
        clamp(truncation, 0.0, 0.6), clamp(rootRadius, 0.0, 0.15 * pt), clamp(burr, 0.0, 0.1),
        bandStart, max(bandEnd, bandStart), max(runIn, 0.0), clamp(bulge, 0.0, 0.3),
        max(reliefWidth, 0.0), max(reliefDepth, 0.0), clamp(doubleTrack, 0.0, 1.0), clamp(trackShift, 0.0, 1.0),
        max(feed, 0.0), max(noseRadius, 0.0), clamp(edgeRadius, 0.0, 0.06 * pt), max(circumference, 0.0));
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.knurl</sg:ProviderKey>
///     <sg:DisplayName>Knurl</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Knurl</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, knurl, knurling, diamond, grip, machined, lathe, turned, height, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Formed (rolled) knurl on a turned part: diamond, straight or helical teeth with truncated lands, burr, run-in taper, relief grooves and turning marks (glsl-studies sculpt/07_knurl). uv * Scale is (arc length, axial position) in world units; Kind 0 diamond male, 1 diamond female, 2 straight, 3 helix.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "kind"><sg:DisplayName>Kind (0-3)</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "pitch"><sg:DisplayName>Pitch</sg:DisplayName><sg:Range>0.01, 0.5</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "helix"><sg:DisplayName>Helix Angle (rad)</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.5236</sg:Default></paramhints>
/// <paramhints name = "toothAngle"><sg:DisplayName>Tooth Angle (rad)</sg:DisplayName><sg:Range>1.0472, 1.7453</sg:Range><sg:Default>1.5708</sg:Default></paramhints>
/// <paramhints name = "truncation"><sg:DisplayName>Truncation</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.16</sg:Default></paramhints>
/// <paramhints name = "rootRadius"><sg:DisplayName>Root Radius</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.006</sg:Default></paramhints>
/// <paramhints name = "burr"><sg:DisplayName>Burr</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "bandStart"><sg:DisplayName>Band Start</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "bandEnd"><sg:DisplayName>Band End</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "runIn"><sg:DisplayName>Run-in</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "bulge"><sg:DisplayName>Bulge</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "reliefWidth"><sg:DisplayName>Relief Width</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.035</sg:Default></paramhints>
/// <paramhints name = "reliefDepth"><sg:DisplayName>Relief Depth</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.014</sg:Default></paramhints>
/// <paramhints name = "doubleTrack"><sg:DisplayName>Double Track</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "trackShift"><sg:DisplayName>Track Shift</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "feed"><sg:DisplayName>Turning Feed</sg:DisplayName><sg:Range>0, 0.02</sg:Range><sg:Default>0.006</sg:Default></paramhints>
/// <paramhints name = "noseRadius"><sg:DisplayName>Tool Nose Radius</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "edgeRadius"><sg:DisplayName>Edge Radius</sg:DisplayName><sg:Range>0, 0.005</sg:Range><sg:Default>0.0025</sg:Default></paramhints>
/// <paramhints name = "circumference"><sg:DisplayName>Circumference (ID Wrap)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "crest"><sg:DisplayName>Crest</sg:DisplayName></paramhints>
/// <paramhints name = "flank"><sg:DisplayName>Flank</sg:DisplayName></paramhints>
/// <paramhints name = "root"><sg:DisplayName>Root</sg:DisplayName></paramhints>
/// <paramhints name = "toothId"><sg:DisplayName>Tooth ID</sg:DisplayName></paramhints>
/// <paramhints name = "local"><sg:DisplayName>Tooth Local</sg:DisplayName></paramhints>
/// <paramhints name = "band"><sg:DisplayName>Band</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Knurl(
    float2 uv, float scale, float seed,
    float kind, float pitch, float helix, float toothAngle, float truncation, float rootRadius, float burr,
    float bandStart, float bandEnd, float runIn, float bulge, float reliefWidth, float reliefDepth,
    float doubleTrack, float trackShift, float feed, float noseRadius, float edgeRadius, float circumference,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float crest, out float flank, out float root, out float toothId,
    out float2 local, out float band)
{
    gs_sculpt_knurl_KnurlSpec s = GlslStudies_Knurl_Spec(kind, pitch, helix, toothAngle, truncation, rootRadius, burr,
        bandStart, bandEnd, runIn, bulge, reliefWidth, reliefDepth, doubleTrack, trackShift, feed, noseRadius,
        edgeRadius, circumference);
    float2 p = uv * scale + float2(GlslStudies_SeedOffset(seed).x, 0.0);
    float e = max(normalStep, 1e-6);

    gs_sculpt_knurl_Knurl r = gs_sculpt_knurl_knurl(p, s);
    float hx = gs_sculpt_knurl_knurl(p + float2(e, 0), s).h;
    float hy = gs_sculpt_knurl_knurl(p + float2(0, e), s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    crest = r.crest;
    flank = r.flank;
    root = r.root;
    toothId = r.id;
    local = r.local;
    band = r.band;
}
