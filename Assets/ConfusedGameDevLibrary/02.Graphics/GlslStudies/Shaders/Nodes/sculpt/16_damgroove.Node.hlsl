// GLSL Studies: Shader Graph node for sculpt/16_damgroove (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/16_damgroove.glsl (MIT). See Third Party Notices.md.
// The study incises strokes into a caller-supplied surface along caller-supplied paths. The node hosts
// it on a flat slab (base distance 0) with a built-in layout centred on uv = 0.5: one Archimedean
// spiral stroke and, optionally, one straight stroke drawn across it afterwards (so the later cut
// shears the earlier lips). Arbitrary paths (damArc, damJoin chains) are not exposed.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/16_damgroove.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_damgroove_DamGrooveSpec GlslStudies_Damgroove_Spec(
    float width, float wall, float cusp, float tilt, float lip, float lipWidth, float burr,
    float chatter, float chatterLen, float pinch, float taperIn, float taperOut, float dips, float dipLen, float seed)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    float w = max(width, 1e-4);
    return make_gs_sculpt_damgroove_DamGrooveSpec(
        w, clamp(wall, 0.0, 1.5), clamp(cusp, 0.0, 1.0), clamp(tilt, -1.0, 1.0),
        clamp(lip, 0.0, 0.6), clamp(lipWidth, 0.3, 1.5), clamp(burr, 0.0, 1.0),
        clamp(chatter, 0.0, 0.15), max(chatterLen, w / 12.0), clamp(pinch, 0.0, 1.0),
        max(taperIn, 0.0), max(taperOut, 0.0), clamp(dips, 0.0, 1.0), max(dipLen, 1e-3), seed);
}

// Built-in layout: spiral from the centre outward, then an optional straight stroke across it.
gs_sculpt_damgroove_DamGroove GlslStudies_Damgroove_At(float2 p, float r0, float pitch, float turns, float crossStroke,
                                                       gs_sculpt_damgroove_DamGrooveSpec s)
{
    gs_sculpt_damgroove_DamGroove g = gs_sculpt_damgroove_damSurface(0.0);
    g = gs_sculpt_damgroove_damGroove(g, gs_sculpt_damgroove_damSpiral(p, float2(0.0, 0.0), r0, pitch, turns), s);
    if (crossStroke > 0.5)
    {
        float R = r0 + pitch * turns;
        gs_sculpt_damgroove_DamGrooveSpec s2 = s;
        s2.seed = s.seed + 1.0;
        g = gs_sculpt_damgroove_damGroove(g,
            gs_sculpt_damgroove_damSegment(p, R * float2(-1.05, -0.6), R * float2(1.05, 0.75), 0.0), s2);
    }
    return g;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.damgroove</sg:ProviderKey>
///     <sg:DisplayName>Dam Groove</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Dam Groove</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, dam standard, groove, incise, stroke, stylus, clay, engrave, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Incised clay strokes with tapered ends, rolled lips, burr and drag marks, on a flat slab with a built-in spiral plus crossing stroke centred on uv 0.5; custom paths are not exposed (glsl-studies sculpt/16_damgroove). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "spiralStart"><sg:DisplayName>Spiral Start Radius</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "spiralPitch"><sg:DisplayName>Spiral Pitch</sg:DisplayName><sg:Range>0.05, 1</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "spiralTurns"><sg:DisplayName>Spiral Turns</sg:DisplayName><sg:Range>0.25, 4</sg:Range><sg:Default>1.75</sg:Default></paramhints>
/// <paramhints name = "crossStroke"><sg:DisplayName>Cross Stroke</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Half Width</sg:DisplayName><sg:Range>0.005, 0.1</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "wall"><sg:DisplayName>Wall Slope</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "cusp"><sg:DisplayName>Cusp (V to U)</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "tilt"><sg:DisplayName>Tool Tilt</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "lip"><sg:DisplayName>Lip</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.18</sg:Default></paramhints>
/// <paramhints name = "lipWidth"><sg:DisplayName>Lip Width</sg:DisplayName><sg:Range>0.3, 1.5</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "burr"><sg:DisplayName>Burr</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "chatter"><sg:DisplayName>Drag Marks</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "chatterLen"><sg:DisplayName>Drag Mark Spacing</sg:DisplayName><sg:Range>0.001, 0.02</sg:Range><sg:Default>0.003</sg:Default></paramhints>
/// <paramhints name = "pinch"><sg:DisplayName>Pinch</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "taperIn"><sg:DisplayName>Taper In</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "taperOut"><sg:DisplayName>Taper Out</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "dips"><sg:DisplayName>Pressure Dips</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "dipLen"><sg:DisplayName>Dip Length</sg:DisplayName><sg:Range>0.02, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.001</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "grooveMask"><sg:DisplayName>Groove Mask</sg:DisplayName></paramhints>
/// <paramhints name = "lipMask"><sg:DisplayName>Lip Mask</sg:DisplayName></paramhints>
/// <paramhints name = "along"><sg:DisplayName>Along Stroke</sg:DisplayName></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Depth</sg:DisplayName></paramhints>
/// <paramhints name = "distanceBound"><sg:DisplayName>Distance Bound</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Damgroove(
    float2 uv, float scale, float seed, float spiralStart, float spiralPitch, float spiralTurns, float crossStroke,
    float width, float wall, float cusp, float tilt, float lip, float lipWidth, float burr,
    float chatter, float chatterLen, float pinch, float taperIn, float taperOut, float dips, float dipLen,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float grooveMask, out float lipMask, out float along,
    out float depth, out float distanceBound)
{
    gs_sculpt_damgroove_DamGrooveSpec s = GlslStudies_Damgroove_Spec(width, wall, cusp, tilt, lip, lipWidth, burr,
        chatter, chatterLen, pinch, taperIn, taperOut, dips, dipLen, seed);
    // Upstream requires pitch > 2 * reach * width so the profiles of neighbouring arms never meet.
    float pitch = max(spiralPitch, 2.05 * gs_sculpt_damgroove_damGroove_reach(s) * s.width);
    float r0 = max(spiralStart, 0.0);
    float turns = clamp(spiralTurns, 0.25, 4.0);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    gs_sculpt_damgroove_DamGroove r = GlslStudies_Damgroove_At(p, r0, pitch, turns, crossStroke, s);
    float hx = GlslStudies_Damgroove_At(p + float2(e, 0), r0, pitch, turns, crossStroke, s).h;
    float hy = GlslStudies_Damgroove_At(p + float2(0, e), r0, pitch, turns, crossStroke, s).h;

    // h is the study's own surface offset from the slab (the exact displacement; d is only a bound of it).
    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    grooveMask = r.groove;
    lipMask = r.lip;
    along = r.along;
    depth = r.depth;
    distanceBound = r.d;
}
