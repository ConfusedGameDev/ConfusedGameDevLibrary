// GLSL Studies: Shader Graph node for sculpt/21_edge_finish (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/21_edge_finish.glsl (MIT). See Third Party Notices.md.
// The study replaces the sharp intersection of supporting planes by a chamfer or a fillet. The node
// hosts it on a flat slab seen from above: a rectangular block centred on uv = 0.5 whose top face is the
// slab surface, all edges finished with edgeFinishCorner, standing Block Height above a bed plane.
// Height = -(distance) evaluated on the top face plane (a first-order relief: the finished edges fall
// away from the top, outside the block the height runs down to the bed).
// Raw operator: with Use Custom Planes on, Plane A / Plane B / Cos Angle feed edgeFinishPair directly and
// Height = -(its result); the built-in normal is then flat, derive it from Height (Normal From Height).
// Left out: edgeFinishInside (it is -edgeFinishPair(-a, -b, ...), wire it that way).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/21_edge_finish.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

// Returns the scene distance on the top face plane; sharp = the unfinished field at the same point.
float GlslStudies_EdgeFinish_At(float2 p, bool customPlanes, float planeA, float planeB, float cosAngle,
                                float2 halfSize, float blockHeight, float width, float roundness, out float sharp)
{
    if (customPlanes)
    {
        sharp = max(planeA, planeB);
        return gs_sculpt_edge_finish_edgeFinishPair(planeA, planeB, cosAngle, width, roundness);
    }
    float3 face = float3(abs(p) - halfSize, 0.0);
    sharp = min(max(face.x, max(face.y, face.z)), blockHeight);
    // Union with the bed plane blockHeight below the top face.
    return min(gs_sculpt_edge_finish_edgeFinishCorner(face, width, roundness), blockHeight);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.edge_finish</sg:ProviderKey>
///     <sg:DisplayName>Edge Finish</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Edge Finish</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, chamfer, fillet, bevel, edge, round, machined, block, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Machined chamfer (Roundness 0) or tangent fillet (Roundness 1) on every edge of a rectangular block centred on uv 0.5, seen from above; Use Custom Planes feeds two plane distances to the raw pair operator instead, then take the normal from Height (glsl-studies sculpt/21_edge_finish). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "blockHalfSize"><sg:DisplayName>Block Half Size</sg:DisplayName><sg:Default>0.7, 0.45</sg:Default></paramhints>
/// <paramhints name = "blockHeight"><sg:DisplayName>Block Height</sg:DisplayName><sg:Range>0.01, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Setback / Radius</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.18</sg:Default></paramhints>
/// <paramhints name = "roundness"><sg:DisplayName>Roundness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "customPlanes"><sg:DisplayName>Use Custom Planes</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "planeA"><sg:DisplayName>Plane A Distance</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "planeB"><sg:DisplayName>Plane B Distance</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "cosAngle"><sg:DisplayName>Cos Angle (normal dot)</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distanceField"><sg:DisplayName>Distance</sg:DisplayName></paramhints>
/// <paramhints name = "removed"><sg:DisplayName>Removed Depth</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_EdgeFinish(
    float2 uv, float scale, float2 blockHalfSize, float blockHeight, float width, float roundness,
    bool customPlanes, float planeA, float planeB, float cosAngle,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distanceField, out float removed)
{
    // Shader Graph does not enforce slider ranges in code. Upstream: keep the tool smaller than the
    // adjacent features, so the built-in block limits the setback to its smallest dimension.
    float2 hs = max(blockHalfSize, 1e-3);
    float bh = max(blockHeight, 1e-3);
    float w = customPlanes ? max(width, 0.0) : clamp(width, 0.0, min(min(hs.x, hs.y), bh));
    float ro = clamp(roundness, 0.0, 1.0);
    float ca = clamp(cosAngle, -1.0, 1.0);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    float sharp, sx, sy;
    float d = GlslStudies_EdgeFinish_At(p, customPlanes, planeA, planeB, ca, hs, bh, w, ro, sharp);
    float dx = GlslStudies_EdgeFinish_At(p + float2(e, 0), customPlanes, planeA, planeB, ca, hs, bh, w, ro, sx);
    float dy = GlslStudies_EdgeFinish_At(p + float2(0, e), customPlanes, planeA, planeB, ca, hs, bh, w, ro, sy);

    height = -d;
    normalTS = GlslStudies_NormalFromHeights(-d, -dx, -dy, e, normalStrength);
    distanceField = d;
    removed = max(d - sharp, 0.0);
}
