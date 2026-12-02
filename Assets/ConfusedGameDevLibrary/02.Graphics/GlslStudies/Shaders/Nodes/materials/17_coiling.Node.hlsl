// GLSL Studies: Shader Graph node for materials/17_coiling (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/17_coiling.glsl (MIT). See Third Party Notices.md.
// The study is a 3D distance field of a coiled, set viscous rope standing on a plate. This node
// unwraps the outer wall of the stack: U is the azimuth (one full turn per uv * Scale unit, so it
// tiles in U), V is the height above the plate (0 .. Wall Height). The field is sampled on the
// stock cylinder r = Radius + Wall Offset * Gauge and height = -distance, i.e. the first-order
// relief of the stacked, flattened turns, their fillet necks, the start blob and the lift-off.
// Left out: the inside of the coil, the heel and falling strand on the axis, the plate itself and
// the translucency helper (they need a 3D view or a ray).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/17_coiling.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_coiling_RopeCoilSpec GlslStudies_Coiling_Spec(
    float turns, float squash, float softness, float lean, float stagger, float wander, float wobble,
    float pulse, float buckle, float taper, float startLength, float startSpread, float startShift,
    float lift, float liftLength, float finish, float fillet, float meniscus, float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    // strandHeight and strandGauge keep the upstream defaults: the strand is not on the wall.
    gs_materials_coiling_RopeCoilSpec s = gs_materials_coiling_ropeCoilSpec();
    s.turns = clamp(turns, 0.5, 10.0);
    s.squash = clamp(squash, 0.0, 1.0);
    s.softness = clamp(softness, 0.0, 1.0);
    s.lean = clamp(lean, -0.06, 0.03);
    s.stagger = clamp(stagger, 0.0, 0.4);
    s.wander = clamp(wander, 0.0, 1.0);
    s.wobble = clamp(wobble, 0.0, 0.4);
    s.pulse = clamp(pulse, 0.0, 0.15);
    s.buckle = clamp(buckle, 0.0, 1.2);
    s.taper = clamp(taper, 0.0, 0.4);
    s.startLength = clamp(startLength, 4.0, 12.0);
    s.startSpread = clamp(startSpread, 0.0, 2.5);
    s.startShift = clamp(startShift, -1.0, 1.0);
    s.lift = clamp(lift, 0.0, 2.0);
    s.liftLength = clamp(liftLength, 0.05, 0.6);
    s.finish = clamp(finish, 0.0, 1.0);
    s.fillet = clamp(fillet, 0.0, 0.6);
    s.meniscus = clamp(meniscus, 0.0, 0.8);
    s.seed = seed;
    return s;
}

// Coil-space point on the stock cylinder of radius rw for unwrapped wall coordinates (arc length a, height y).
float3 GlslStudies_Coiling_WallPoint(float a, float y, float rw)
{
    float th = a / rw;
    return float3(rw * cos(th), y, rw * sin(th));
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.coiling</sg:ProviderKey>
///     <sg:DisplayName>Rope Coil (Stack Wall)</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Rope Coil (Stack Wall)</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, coil, coiling, rope, syrup, caramel, honey, viscous, stack, materials</sg:SearchTerms>
///     <sg:Tooltip>Unwrapped outer wall of a coiled, set viscous rope: stacked flattened turns, fillet necks, start blob and lift-off as relief over the stock cylinder (glsl-studies materials/17_coiling). U is one turn of azimuth, V is 0 to Wall Height above the plate, world units. The falling strand, coil interior and translucency are not covered.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Coil Radius</sg:DisplayName><sg:Range>0.1, 2</sg:Range><sg:Default>0.42</sg:Default></paramhints>
/// <paramhints name = "pitch"><sg:DisplayName>Pitch</sg:DisplayName><sg:Range>0.02, 0.5</sg:Range><sg:Default>0.11</sg:Default></paramhints>
/// <paramhints name = "gauge"><sg:DisplayName>Gauge</sg:DisplayName><sg:Range>0.01, 0.3</sg:Range><sg:Default>0.073</sg:Default></paramhints>
/// <paramhints name = "wallOffset"><sg:DisplayName>Wall Offset (gauges)</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "wallHeight"><sg:DisplayName>Wall Height</sg:DisplayName><sg:Range>0.05, 4</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "turns"><sg:DisplayName>Turns</sg:DisplayName><sg:Range>0.5, 10</sg:Range><sg:Default>3.13</sg:Default></paramhints>
/// <paramhints name = "squash"><sg:DisplayName>Squash</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "softness"><sg:DisplayName>Softness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "lean"><sg:DisplayName>Lean</sg:DisplayName><sg:Range>-0.06, 0.03</sg:Range><sg:Default>-0.02</sg:Default></paramhints>
/// <paramhints name = "stagger"><sg:DisplayName>Stagger</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "wander"><sg:DisplayName>Wander</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "wobble"><sg:DisplayName>Wobble</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "pulse"><sg:DisplayName>Pulse</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "buckle"><sg:DisplayName>Buckle</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "taper"><sg:DisplayName>Taper</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "startLength"><sg:DisplayName>Start Length</sg:DisplayName><sg:Range>4, 12</sg:Range><sg:Default>6</sg:Default></paramhints>
/// <paramhints name = "startSpread"><sg:DisplayName>Start Spread</sg:DisplayName><sg:Range>0, 2.5</sg:Range><sg:Default>1.3</sg:Default></paramhints>
/// <paramhints name = "startShift"><sg:DisplayName>Start Shift</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "lift"><sg:DisplayName>Lift</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "liftLength"><sg:DisplayName>Lift Length</sg:DisplayName><sg:Range>0.05, 0.6</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "finish"><sg:DisplayName>Finish</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "fillet"><sg:DisplayName>Fillet</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "meniscus"><sg:DisplayName>Meniscus</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.001</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "turn"><sg:DisplayName>Turn</sg:DisplayName></paramhints>
/// <paramhints name = "contactMask"><sg:DisplayName>Contact Mask</sg:DisplayName></paramhints>
/// <paramhints name = "plateMask"><sg:DisplayName>Plate Mask</sg:DisplayName></paramhints>
/// <paramhints name = "ropeMask"><sg:DisplayName>Rope Contact Mask</sg:DisplayName></paramhints>
/// <paramhints name = "stripe"><sg:DisplayName>Flow Stripe</sg:DisplayName></paramhints>
/// <paramhints name = "arcLength"><sg:DisplayName>Arc Length</sg:DisplayName></paramhints>
/// <paramhints name = "sectionAngle"><sg:DisplayName>Section Angle (rad)</sg:DisplayName></paramhints>
/// <paramhints name = "load"><sg:DisplayName>Load</sg:DisplayName></paramhints>
/// <paramhints name = "squashOut"><sg:DisplayName>Squash</sg:DisplayName></paramhints>
/// <paramhints name = "part"><sg:DisplayName>Part</sg:DisplayName></paramhints>
/// <paramhints name = "flowDir"><sg:DisplayName>Flow Direction</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Coiling(
    float2 uv, float scale, float seed, float radius, float pitch, float gauge, float wallOffset, float wallHeight,
    float turns, float squash, float softness, float lean, float stagger, float wander, float wobble,
    float pulse, float buckle, float taper, float startLength, float startSpread, float startShift,
    float lift, float liftLength, float finish, float fillet, float meniscus,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float turn, out float contactMask, out float plateMask,
    out float ropeMask, out float stripe, out float arcLength, out float sectionAngle, out float load,
    out float squashOut, out float part, out float2 flowDir)
{
    gs_materials_coiling_RopeCoilSpec s = GlslStudies_Coiling_Spec(turns, squash, softness, lean, stagger, wander,
        wobble, pulse, buckle, taper, startLength, startSpread, startShift, lift, liftLength, finish, fillet,
        meniscus, seed);
    // Same limits as upstream: radius > 3 gauges, pitch within [1.1, 2] gauges.
    float g = clamp(gauge, 0.01, 0.3);
    float R = clamp(radius, 3.0 * g, 2.0);
    float pt = clamp(pitch, 1.1 * g, 2.0 * g);
    float rw = R + clamp(wallOffset, 0.0, 2.0) * g;
    float e = max(normalStep, 1e-5);

    // Unwrapped wall: a = arc length round the stack (one turn per unit of uv * scale), y = height.
    float2 q = uv * scale;
    float a = q.x * 6.28318530718 * rw;
    float y = q.y * clamp(wallHeight, 0.05, 4.0);

    gs_materials_coiling_RopeCoil r = gs_materials_coiling_ropeCoil(GlslStudies_Coiling_WallPoint(a, y, rw), R, pt, g, s);
    float hx = -gs_materials_coiling_ropeCoil(GlslStudies_Coiling_WallPoint(a + e, y, rw), R, pt, g, s).d;
    float hy = -gs_materials_coiling_ropeCoil(GlslStudies_Coiling_WallPoint(a, y + e, rw), R, pt, g, s).d;

    height = -r.d;
    normalTS = GlslStudies_NormalFromHeights(height, hx, hy, e, normalStrength);
    turn = r.turn;
    contactMask = r.contact;
    plateMask = r.plate;
    ropeMask = r.rope;
    stripe = r.stripe;
    arcLength = r.s;
    sectionAngle = r.angle;
    load = r.load;
    squashOut = r.squash;
    part = r.part;
    // Coil-space laying tangent expressed in the unwrapped wall frame (U = azimuth, V = up).
    float th = a / rw;
    flowDir = float2(dot(r.T.xz, float2(-sin(th), cos(th))), r.T.y);
}
