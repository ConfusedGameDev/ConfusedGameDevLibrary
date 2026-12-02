// GLSL Studies: Shader Graph node for sculpt/11_claystrips (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/11_claystrips.glsl (MIT). See Third Party Notices.md.
// clayStrips() takes a 3D point with the caller's flow tangent and surface normal. The node evaluates
// it on the plane float3(uv * Scale, Slice) with normal +Z and the flow at Flow Angle in the plane.
// Upstream's h is in "height units" (thickness 1 = 1 unit); Amplitude converts it to cell units
// (the A of upstream's "relief A * h"), so Height and the normal are true relief in uv * Scale units.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/11_claystrips.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_claystrips_ClayStripsSpec GlslStudies_ClayStrips_Spec(
    float width, float stripLength, float thickness, float sizeVar, float angleVar, float taper, float pile,
    float bead, float teeth, float rake, float smear, float smudge, float crumbs, float reach, float perCell,
    float seed, float cap, float edge)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    return make_gs_sculpt_claystrips_ClayStripsSpec(
        clamp(width, 0.2, 0.6), clamp(stripLength, 0.5, 1.7), clamp(thickness, 0.0, 1.0),
        clamp(sizeVar, 0.0, 0.5), clamp(angleVar, 0.0, 0.6), clamp(taper, 0.0, 0.7), clamp(pile, 0.0, 0.8),
        clamp(bead, 0.0, 0.5), clamp(teeth, 0.0, 16.0), clamp(rake, 0.0, 0.25), clamp(smear, 0.0, 1.0),
        clamp(smudge, 0.0, 1.0), clamp(crumbs, 0.0, 0.6), clamp(reach, 0.2, 0.45),
        (int)clamp(round(perCell), 0.0, 8.0), seed, clamp(cap, 1.0, 4.0), clamp(edge, 0.15, 0.6));
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.claystrips</sg:ProviderKey>
///     <sg:DisplayName>Clay Strips</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Clay Strips</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, clay, strips, buildup, sculpt, rake, loop tool, maquette</sg:SearchTerms>
///     <sg:Tooltip>Clay laid on in overlapping raked strips with rolled beads, end piles and crumbs, on a flat plane with the stroke flow at Flow Angle (glsl-studies sculpt/11_claystrips). One strip anchor cell per unit of uv * Scale; Height = Amplitude * clay height.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice (Depth)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "flowAngle"><sg:DisplayName>Flow Angle (rad)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "amplitude"><sg:DisplayName>Amplitude</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Strip Width</sg:DisplayName><sg:Range>0.2, 0.6</sg:Range><sg:Default>0.42</sg:Default></paramhints>
/// <paramhints name = "stripLength"><sg:DisplayName>Strip Length</sg:DisplayName><sg:Range>0.5, 1.7</sg:Range><sg:Default>1.3</sg:Default></paramhints>
/// <paramhints name = "thickness"><sg:DisplayName>Thickness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "sizeVar"><sg:DisplayName>Size Variation</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "angleVar"><sg:DisplayName>Angle Variation (rad)</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "taper"><sg:DisplayName>Taper</sg:DisplayName><sg:Range>0, 0.7</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "pile"><sg:DisplayName>End Pile</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "bead"><sg:DisplayName>Bead</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.18</sg:Default></paramhints>
/// <paramhints name = "teeth"><sg:DisplayName>Teeth</sg:DisplayName><sg:Range>0, 16</sg:Range><sg:Default>14</sg:Default></paramhints>
/// <paramhints name = "rake"><sg:DisplayName>Rake Depth</sg:DisplayName><sg:Range>0, 0.25</sg:Range><sg:Default>0.09</sg:Default></paramhints>
/// <paramhints name = "smear"><sg:DisplayName>Smear</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "smudge"><sg:DisplayName>Smudge</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "crumbs"><sg:DisplayName>Crumbs</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "reach"><sg:DisplayName>Reach</sg:DisplayName><sg:Range>0.2, 0.45</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "perCell"><sg:DisplayName>Strips Per Cell</sg:DisplayName><sg:Range>0, 8</sg:Range><sg:Default>6</sg:Default></paramhints>
/// <paramhints name = "cap"><sg:DisplayName>Build-up Cap</sg:DisplayName><sg:Range>1, 4</sg:Range><sg:Default>2.4</sg:Default></paramhints>
/// <paramhints name = "edge"><sg:DisplayName>Edge Band</sg:DisplayName><sg:Range>0.15, 0.6</sg:Range><sg:Default>0.38</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "stripId"><sg:DisplayName>Strip ID</sg:DisplayName></paramhints>
/// <paramhints name = "along"><sg:DisplayName>Along</sg:DisplayName></paramhints>
/// <paramhints name = "across"><sg:DisplayName>Across</sg:DisplayName></paramhints>
/// <paramhints name = "order"><sg:DisplayName>Order</sg:DisplayName></paramhints>
/// <paramhints name = "edgeMask"><sg:DisplayName>Edge Mask</sg:DisplayName></paramhints>
/// <paramhints name = "cover"><sg:DisplayName>Cover</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_ClayStrips(
    float2 uv, float scale, float seed, float slice, float flowAngle, float amplitude,
    float width, float stripLength, float thickness, float sizeVar, float angleVar, float taper, float pile,
    float bead, float teeth, float rake, float smear, float smudge, float crumbs, float reach, float perCell,
    float cap, float edge,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float stripId, out float along, out float across,
    out float order, out float edgeMask, out float cover)
{
    gs_sculpt_claystrips_ClayStripsSpec s = GlslStudies_ClayStrips_Spec(width, stripLength, thickness, sizeVar,
        angleVar, taper, pile, bead, teeth, rake, smear, smudge, crumbs, reach, perCell, seed, cap, edge);
    float3 p = float3(uv * scale, slice);
    float3 flow = float3(cos(flowAngle), sin(flowAngle), 0.0);
    float3 nrm = float3(0.0, 0.0, 1.0);
    float a = max(amplitude, 0.0);
    float e = max(normalStep, 1e-5);

    gs_sculpt_claystrips_ClayStrips r = gs_sculpt_claystrips_clayStrips(p, flow, nrm, s);
    float hx = gs_sculpt_claystrips_clayStrips(p + float3(e, 0, 0), flow, nrm, s).h;
    float hy = gs_sculpt_claystrips_clayStrips(p + float3(0, e, 0), flow, nrm, s).h;

    height = a * r.h;
    normalTS = GlslStudies_NormalFromHeights(a * r.h, a * hx, a * hy, e, normalStrength);
    stripId = r.id;
    along = r.along;
    across = r.across;
    order = r.order;
    edgeMask = r.edge;
    cover = r.cover;
}
