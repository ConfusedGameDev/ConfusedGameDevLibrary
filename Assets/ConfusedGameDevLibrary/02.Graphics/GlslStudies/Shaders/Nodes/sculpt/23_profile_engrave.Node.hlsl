// GLSL Studies: Shader Graph node for sculpt/23_profile_engrave (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/23_profile_engrave.glsl (MIT). See Third Party Notices.md.
// The study sweeps a V, ball or flat cutter along a caller-supplied centreline distance. The node hosts
// it on a flat slab with a built-in centreline centred on uv = 0.5: a ring plus one straight stroke
// across it (closest path, one cutter setting). Height = -(returned distance) evaluated on the face
// (a first-order relief: widths are exact, a V floor comes out at depth * sin(half angle)).
// Raw operator: Stock In is the stock distance at the surface (0 = the untouched slab; wire the Distance
// of a previous sculpt operator to compose). With Use Custom Centreline on, Centreline Distance replaces
// the built-in path; the built-in normal then ignores it, derive the normal from Height.
// Left out: the cylinder / enamel operators of sculpt/operators (cylinder_coating.glsl).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/23_profile_engrave.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

// Unsigned distance to the built-in path: a ring of radius ringRadius and the segment -lineEnd .. lineEnd.
float GlslStudies_ProfileEngrave_Path(float2 p, float ringRadius, float2 lineEnd)
{
    float ring = abs(length(p) - ringRadius);
    float t = clamp(dot(p, lineEnd) / max(dot(lineEnd, lineEnd), 1e-8), -1.0, 1.0);
    return min(ring, length(p - lineEnd * t));
}

float GlslStudies_ProfileEngrave_At(float2 p, float stock, bool customPath, float radial, float ringRadius,
                                    float2 lineEnd, float depth, int profile, float radius, float halfAngle,
                                    out float pathDistance)
{
    pathDistance = customPath ? radial : GlslStudies_ProfileEngrave_Path(p, ringRadius, lineEnd);
    return gs_sculpt_profile_engrave_profileEngrave(stock, pathDistance, 0.0, depth, profile, radius, halfAngle);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.profile_engrave</sg:ProviderKey>
///     <sg:DisplayName>Profile Engrave</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Profile Engrave</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, engrave, v-cut, ball nose, flat cutter, groove, carve, line, sculpt</sg:SearchTerms>
///     <sg:Tooltip>V, ball or flat cutter swept along a centreline in a flat slab, with a built-in ring plus straight stroke centred on uv 0.5; Stock In composes with a previous operator and Use Custom Centreline feeds your own path distance, then take the normal from Height (glsl-studies sculpt/23_profile_engrave). Units are (uv - 0.5) * Scale, angles in radians.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "stock"><sg:DisplayName>Stock In</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "ringRadius"><sg:DisplayName>Ring Radius</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "lineHalfLength"><sg:DisplayName>Line Half Length</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "lineAngle"><sg:DisplayName>Line Angle (rad)</sg:DisplayName><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Depth</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "profile"><sg:DisplayName>Profile (0 V, 1 Ball, 2 Flat)</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Cutter Radius (Ball, Flat)</sg:DisplayName><sg:Range>0.005, 0.5</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "halfAngle"><sg:DisplayName>Half Angle (V, rad)</sg:DisplayName><sg:Range>0.05, 1.5</sg:Range><sg:Default>0.57</sg:Default></paramhints>
/// <paramhints name = "customPath"><sg:DisplayName>Use Custom Centreline</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "radial"><sg:DisplayName>Centreline Distance</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distanceField"><sg:DisplayName>Distance</sg:DisplayName></paramhints>
/// <paramhints name = "cutDepth"><sg:DisplayName>Cut Depth</sg:DisplayName></paramhints>
/// <paramhints name = "pathDistance"><sg:DisplayName>Path Distance</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_ProfileEngrave(
    float2 uv, float scale, float stock, float ringRadius, float lineHalfLength, float lineAngle,
    float depth, float profile, float radius, float halfAngle, bool customPath, float radial,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distanceField, out float cutDepth, out float pathDistance)
{
    // Shader Graph does not enforce slider ranges in code: clamp to what the operator supports.
    float de = max(depth, 0.0);
    int pr = (int)clamp(round(profile), 0.0, 2.0);
    float ra = max(radius, 1e-4);
    float ha = clamp(halfAngle, 0.05, 1.5);
    float rr = max(ringRadius, 0.0);
    float2 le = max(lineHalfLength, 0.0) * float2(cos(lineAngle), sin(lineAngle));
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    float pd, px, py;
    float d = GlslStudies_ProfileEngrave_At(p, stock, customPath, radial, rr, le, de, pr, ra, ha, pd);
    float dx = GlslStudies_ProfileEngrave_At(p + float2(e, 0), stock, customPath, radial, rr, le, de, pr, ra, ha, px);
    float dy = GlslStudies_ProfileEngrave_At(p + float2(0, e), stock, customPath, radial, rr, le, de, pr, ra, ha, py);

    height = -d;
    normalTS = GlslStudies_NormalFromHeights(-d, -dx, -dy, e, normalStrength);
    distanceField = d;
    cutDepth = d - stock;
    pathDistance = pd;
}
