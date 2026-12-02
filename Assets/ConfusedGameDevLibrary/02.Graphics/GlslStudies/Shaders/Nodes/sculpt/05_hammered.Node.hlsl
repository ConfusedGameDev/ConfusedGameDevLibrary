// GLSL Studies: Shader Graph node for sculpt/05_hammered (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/05_hammered.glsl (MIT). See Third Party Notices.md.
// hammered() places blows on the unit sphere of directions around a vessel. The node evaluates it
// on a longitude/latitude patch centred on the equator: (lon, lat) = (uv - 0.5) * Scale radians,
// which is close to isometric for |lat| < ~0.5 (the courses get shorter toward the poles, as upstream).
// Height is in the study's height units (Depth = 1 is one full facet depth); Normal Strength is the
// displacement amplitude per unit of vessel radius. Left out: hammeredSlope() (march bound).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/05_hammered.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_hammered_HammeredSpec GlslStudies_Hammered_Spec(
    float seed, float spacing, float radius, float radiusVar, float depth, float depthVar, float face,
    float ellipse, float tilt, float pile, float ridge, float course, float density,
    float latMin, float latMax, float restrike, float faceMarks, float fade)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    float lo = clamp(latMin, -1.3, 1.3);
    float hi = clamp(latMax, lo, 1.3);
    return make_gs_sculpt_hammered_HammeredSpec(
        clamp(spacing, 0.02, 0.3), clamp(radius, 0.3, 1.0), clamp(radiusVar, 0.0, 0.5), clamp(depth, 0.0, 1.0),
        clamp(depthVar, 0.0, 0.8), clamp(face, 0.0, 1.0), clamp(ellipse, 0.0, 0.4), clamp(tilt, 0.0, 0.5),
        clamp(pile, 0.0, 0.1), clamp(ridge, 0.0, 0.4), clamp(course, 0.0, 1.0), clamp(density, 0.0, 1.0),
        lo, hi, clamp(restrike, 0.0, 0.5), clamp(faceMarks, 0.0, 0.01), seed, clamp(fade, 0.0, 1.0));
}

// Direction on the unit sphere for chart coordinates c = (longitude, latitude) in radians.
float3 GlslStudies_Hammered_Dir(float2 c)
{
    float la = clamp(c.y, -1.55, 1.55);
    return float3(cos(la) * cos(c.x), sin(la), cos(la) * sin(c.x));
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.hammered</sg:ProviderKey>
///     <sg:DisplayName>Hammered Metal</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Hammered Metal</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, hammered, hammer, planish, peen, raised, copper, dents, facets, height, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Individual hammer blows on sheet metal, overlapping facets meeting on crisp ridges (glsl-studies sculpt/05_hammered). Evaluated on a longitude/latitude patch of the direction sphere: (uv - 0.5) * Scale is in radians; Height is in facet-depth units.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "spacing"><sg:DisplayName>Spacing (rad)</sg:DisplayName><sg:Range>0.02, 0.3</sg:Range><sg:Default>0.09</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Radius</sg:DisplayName><sg:Range>0.3, 1</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "radiusVar"><sg:DisplayName>Radius Variation</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "depthVar"><sg:DisplayName>Depth Variation</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "face"><sg:DisplayName>Face (Peen to Planish)</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "ellipse"><sg:DisplayName>Ellipse</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "tilt"><sg:DisplayName>Tilt</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "pile"><sg:DisplayName>Pile-up</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "ridge"><sg:DisplayName>Ridge Rounding</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "course"><sg:DisplayName>Course Regularity</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "density"><sg:DisplayName>Density</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.97</sg:Default></paramhints>
/// <paramhints name = "latMin"><sg:DisplayName>Latitude Min (rad)</sg:DisplayName><sg:Range>-1.3, 1.3</sg:Range><sg:Default>-1.2</sg:Default></paramhints>
/// <paramhints name = "latMax"><sg:DisplayName>Latitude Max (rad)</sg:DisplayName><sg:Range>-1.3, 1.3</sg:Range><sg:Default>1.2</sg:Default></paramhints>
/// <paramhints name = "restrike"><sg:DisplayName>Restrike</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "faceMarks"><sg:DisplayName>Face Marks</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "fade"><sg:DisplayName>Band Fade (rad)</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.008</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "blowId"><sg:DisplayName>Blow ID</sg:DisplayName></paramhints>
/// <paramhints name = "order"><sg:DisplayName>Blow Order</sg:DisplayName></paramhints>
/// <paramhints name = "rim"><sg:DisplayName>Rim</sg:DisplayName></paramhints>
/// <paramhints name = "rho"><sg:DisplayName>Facet Radius</sg:DisplayName></paramhints>
/// <paramhints name = "edge"><sg:DisplayName>Ridge Edge</sg:DisplayName></paramhints>
/// <paramhints name = "struck"><sg:DisplayName>Struck</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Hammered(
    float2 uv, float scale, float seed,
    float spacing, float radius, float radiusVar, float depth, float depthVar, float face,
    float ellipse, float tilt, float pile, float ridge, float course, float density,
    float latMin, float latMax, float restrike, float faceMarks, float fade,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float blowId, out float order, out float rim, out float rho,
    out float edge, out float struck)
{
    gs_sculpt_hammered_HammeredSpec s = GlslStudies_Hammered_Spec(seed, spacing, radius, radiusVar, depth, depthVar,
        face, ellipse, tilt, pile, ridge, course, density, latMin, latMax, restrike, faceMarks, fade);
    float2 c = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);
    // A longitude step of e / cos(lat) is an arc of length e, so both differences are per radian of arc.
    float ex = e / max(cos(clamp(c.y, -1.55, 1.55)), 0.02);

    gs_sculpt_hammered_Hammered r = gs_sculpt_hammered_hammered(GlslStudies_Hammered_Dir(c), s);
    float hx = gs_sculpt_hammered_hammered(GlslStudies_Hammered_Dir(c + float2(ex, 0)), s).h;
    float hy = gs_sculpt_hammered_hammered(GlslStudies_Hammered_Dir(c + float2(0, e)), s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    blowId = r.id;
    order = r.order;
    rim = r.rim;
    rho = r.rho;
    edge = r.edge;
    struck = r.struck;
}
