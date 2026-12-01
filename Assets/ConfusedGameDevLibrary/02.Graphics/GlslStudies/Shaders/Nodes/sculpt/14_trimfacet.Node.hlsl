// GLSL Studies: Shader Graph node for sculpt/14_trimfacet (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/14_trimfacet.glsl (MIT). See Third Party Notices.md.
// trimFacet() planes flat cuts into a rounded form (the cuts are laid tangent to a convex stand-in),
// so a flat slab has nothing to trim. The node hosts it on a dome seen from above: the stock is a
// sphere of radius Radius (also the stand-in), centred under uv (0.5, 0.5); the operator is evaluated
// on the stock surface (distance 0) and Height = Dome * (dome height) - (returned distance), a
// first-order displacement. Dome = 0 gives the cut relief alone, unrolled flat. Outside 0.95 Radius
// the dome is clamped. The two-ellipsoid stand-in is reduced to that one sphere; `tilt` is unused
// upstream.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/14_trimfacet.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_trimfacet_TrimFacetSpec GlslStudies_TrimFacet_Spec(
    float radius, float angle, float coverage, float stretch, float rasp, float raspPitch, float burr, float seed)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes
    // (angle .2..1.2, burr <= .1 angle radius, rasp <= .2 raspPitch).
    float3 rr = float3(radius, radius, radius);
    float angleC = clamp(angle, 0.2, 1.2);
    float pitchC = max(raspPitch, 1e-4);
    return make_gs_sculpt_trimfacet_TrimFacetSpec(
        float3(0, 0, 0), rr, float3(0, 0, 0), rr, 0.1,
        angleC, clamp(coverage, 0.0, 1.0), clamp(stretch, 0.0, 1.0),
        clamp(rasp, 0.0, 0.2 * pitchC), pitchC, clamp(burr, 0.0, 0.1 * angleC * radius), seed);
}

// Top-down height of the trimmed dome over the plane point q, and the operator result there.
float GlslStudies_TrimFacet_At(float2 q, float radius, float dome, gs_sculpt_trimfacet_TrimFacetSpec s,
                               out gs_sculpt_trimfacet_TrimFacet r)
{
    float lim = 0.95 * radius;
    float ql = length(q);
    q *= min(1.0, lim / max(ql, 1e-6));
    float pz = sqrt(max(radius * radius - dot(q, q), 0.0));
    float3 p = float3(q, pz);
    float3 n = p / radius;
    r = gs_sculpt_trimfacet_trimFacet(0.0, p, n, s);
    // Along the normal when unrolled (dome 0), along the view axis on the dome (dome 1).
    return dome * (pz - radius) - r.d * lerp(1.0, 1.0 / n.z, dome);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.trimfacet</sg:ProviderKey>
///     <sg:DisplayName>Trim Facet</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Trim Facet</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, trim, facet, planar, cut, trim dynamic, faceted, rasp, stone, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Flat planar cuts sliced into a rounded form (ZBrush Trim Dynamic), hosted on a dome of Radius centred on the uv square and seen from above (glsl-studies sculpt/14_trimfacet). First-order relief; Dome 0 unrolls the cuts flat. Lengths in units of uv * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1.2</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Radius</sg:DisplayName><sg:Range>0.1, 4</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "dome"><sg:DisplayName>Dome</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "angle"><sg:DisplayName>Cut Angle (rad)</sg:DisplayName><sg:Range>0.2, 1.2</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "coverage"><sg:DisplayName>Coverage</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "stretch"><sg:DisplayName>Stretch</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "rasp"><sg:DisplayName>Rasp Depth</sg:DisplayName><sg:Range>0, 0.004</sg:Range><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "raspPitch"><sg:DisplayName>Rasp Pitch</sg:DisplayName><sg:Range>0.005, 0.1</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "burr"><sg:DisplayName>Ridge Bevel</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "cut"><sg:DisplayName>Cut Mask</sg:DisplayName></paramhints>
/// <paramhints name = "cutId"><sg:DisplayName>Cut ID</sg:DisplayName></paramhints>
/// <paramhints name = "crease"><sg:DisplayName>Crease Distance</sg:DisplayName></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Cut Depth</sg:DisplayName></paramhints>
/// <paramhints name = "raspPhase"><sg:DisplayName>Rasp Phase</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_TrimFacet(
    float2 uv, float scale, float seed, float radius, float dome,
    float angle, float coverage, float stretch, float rasp, float raspPitch, float burr,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float cut, out float cutId, out float crease, out float depth,
    out float raspPhase)
{
    float rad = clamp(radius, 0.1, 4.0);
    float dm = clamp(dome, 0.0, 1.0);
    gs_sculpt_trimfacet_TrimFacetSpec s = GlslStudies_TrimFacet_Spec(rad, angle, coverage, stretch, rasp,
        raspPitch, burr, seed);
    float2 q = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    gs_sculpt_trimfacet_TrimFacet r, rx, ry;
    float h = GlslStudies_TrimFacet_At(q, rad, dm, s, r);
    float hx = GlslStudies_TrimFacet_At(q + float2(e, 0), rad, dm, s, rx);
    float hy = GlslStudies_TrimFacet_At(q + float2(0, e), rad, dm, s, ry);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    cut = r.cut;
    cutId = r.id;
    crease = r.crease;
    depth = r.d;                         // distance of the stock surface above the cut surface
    raspPhase = r.rasp;
}
