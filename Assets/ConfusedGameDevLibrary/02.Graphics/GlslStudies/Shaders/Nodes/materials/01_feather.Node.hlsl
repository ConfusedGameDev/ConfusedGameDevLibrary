// GLSL Studies: Shader Graph node for materials/01_feather (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/01_feather.glsl (MIT). See Third Party Notices.md.
// The implicit field featherVane() in plan view: uv maps to the lib (x, z) plane, centred, and the
// field is sampled ON the vane's cambered mid-surface (upstream featherVaneMid), so the relief is the
// interior distance of the slab: height = max(-d, 0). That is upstream's conservative distance (the
// barb relief is scaled by its local slope bound), not the exact dorsal surface.
// Left out: the explicit strand / curve pass (featherBarb, featherBarbule), featherVaneSheen (needs
// light and view vectors), the support mode, and the arch / camber / ventral shape, which a plan
// view cannot show (kept at upstream defaults).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/01_feather.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_feather_FeatherVaneSpec GlslStudies_Feather_Spec(
    float bow, float leadWidth, float trailAngleBase, float trailAngleTip, float leadAngleBase, float leadAngleTip,
    float barbCurve, float barbWidth, float barbHeight, float sheet, float barbule, float barbuleSpacing,
    float serration, float rachisWidth, float rachisHeight, float calamus, float down, float downLength,
    float splitStart, float splitWidth, float bunch, float footprint, float seed)
{
    // Start from the upstream defaults and overwrite the exposed fields, clamped to the documented ranges
    // (Shader Graph does not enforce slider ranges in code).
    gs_materials_feather_FeatherVaneSpec s = gs_materials_feather_featherVaneSpec();
    s.bow = clamp(bow, 0.0, 0.4);
    s.leadWidth = clamp(leadWidth, 0.0, 1.0);
    s.trailAngle = clamp(float2(trailAngleBase, trailAngleTip), 5.0, 89.0);
    s.leadAngle = clamp(float2(leadAngleBase, leadAngleTip), 5.0, 89.0);
    s.barbCurve = clamp(barbCurve, 0.0, 3.0);
    s.barbWidth = clamp(barbWidth, 0.05, 0.49);
    s.barbHeight = clamp(barbHeight, 0.0, 0.004);
    s.sheet = clamp(sheet, 0.0, 0.002);
    s.barbule = clamp(barbule, 0.0, 2.0);
    s.barbuleSpacing = clamp(barbuleSpacing, 0.02, 0.5);
    s.serration = clamp(serration, 0.0, 1.0);
    s.rachisWidth = clamp(rachisWidth, 0.001, 0.015);
    s.rachisHeight = clamp(rachisHeight, 0.001, 0.015);
    s.calamus = clamp(calamus, 0.0, 0.5);
    s.down = clamp(down, 0.0, 1.0);
    s.downLength = clamp(downLength, 0.0, 0.5);
    s.splitStart = clamp(splitStart, 0.0, 0.95);
    s.splitWidth = clamp(splitWidth, 0.0, 4.0);
    s.bunch = clamp(bunch, 0.5, 8.0);
    s.footprint = max(footprint, 0.0);
    s.seed = seed;
    return s;
}

// Plan-view sample: q = lib (x, z); the lib y is the vane mid-surface under q.
gs_materials_feather_FeatherVane GlslStudies_Feather_At(float2 q, float2 span, float pitch, float split,
                                                        gs_materials_feather_FeatherVaneSpec s)
{
    float3 p = float3(q.x, 0.0, q.y);
    p.y = gs_materials_feather_featherVaneMid(p, span, pitch, split, s);
    return gs_materials_feather_featherVane(p, span, pitch, split, s);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.feather</sg:ProviderKey>
///     <sg:DisplayName>Feather Vane</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Feather Vane</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, feather, vane, barb, barbule, rachis, quill, plumage, materials</sg:SearchTerms>
///     <sg:Tooltip>Contour feather in plan view: rachis and calamus, two vanes of barbs with barbule lattice, splits and downy base, sampled on the vane mid-surface (glsl-studies materials/01_feather). The feather is centred in uv, tip toward +V; units are world units of uv * Scale. Height is the interior distance of the field, not an exact surface; strand pass and sheen are not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2.5</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "halfWidth"><sg:DisplayName>Vane Half Width</sg:DisplayName><sg:Range>0.05, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "halfLength"><sg:DisplayName>Vane Half Length</sg:DisplayName><sg:Range>0.1, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "pitch"><sg:DisplayName>Barb Pitch</sg:DisplayName><sg:Range>0.002, 0.05</sg:Range><sg:Default>0.008</sg:Default></paramhints>
/// <paramhints name = "split"><sg:DisplayName>Split</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.88</sg:Default></paramhints>
/// <paramhints name = "bow"><sg:DisplayName>Bow</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.14</sg:Default></paramhints>
/// <paramhints name = "leadWidth"><sg:DisplayName>Leading Vane Width</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "trailAngleBase"><sg:DisplayName>Trailing Angle Base (deg)</sg:DisplayName><sg:Range>5, 89</sg:Range><sg:Default>70</sg:Default></paramhints>
/// <paramhints name = "trailAngleTip"><sg:DisplayName>Trailing Angle Tip (deg)</sg:DisplayName><sg:Range>5, 89</sg:Range><sg:Default>48</sg:Default></paramhints>
/// <paramhints name = "leadAngleBase"><sg:DisplayName>Leading Angle Base (deg)</sg:DisplayName><sg:Range>5, 89</sg:Range><sg:Default>38</sg:Default></paramhints>
/// <paramhints name = "leadAngleTip"><sg:DisplayName>Leading Angle Tip (deg)</sg:DisplayName><sg:Range>5, 89</sg:Range><sg:Default>26</sg:Default></paramhints>
/// <paramhints name = "barbCurve"><sg:DisplayName>Barb Curve</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "barbWidth"><sg:DisplayName>Barb Width</sg:DisplayName><sg:Range>0.05, 0.49</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "barbHeight"><sg:DisplayName>Barb Height</sg:DisplayName><sg:Range>0, 0.004</sg:Range><sg:Default>0.0014</sg:Default></paramhints>
/// <paramhints name = "sheet"><sg:DisplayName>Barbule Sheet</sg:DisplayName><sg:Range>0, 0.002</sg:Range><sg:Default>0.0006</sg:Default></paramhints>
/// <paramhints name = "barbule"><sg:DisplayName>Barbule Relief</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "barbuleSpacing"><sg:DisplayName>Barbule Spacing</sg:DisplayName><sg:Range>0.02, 0.5</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "serration"><sg:DisplayName>Serration</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "rachisWidth"><sg:DisplayName>Rachis Width</sg:DisplayName><sg:Range>0.001, 0.015</sg:Range><sg:Default>0.0055</sg:Default></paramhints>
/// <paramhints name = "rachisHeight"><sg:DisplayName>Rachis Height</sg:DisplayName><sg:Range>0.001, 0.015</sg:Range><sg:Default>0.009</sg:Default></paramhints>
/// <paramhints name = "calamus"><sg:DisplayName>Calamus Length</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "down"><sg:DisplayName>Down</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "downLength"><sg:DisplayName>Down Length</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "splitStart"><sg:DisplayName>Split Start</sg:DisplayName><sg:Range>0, 0.95</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "splitWidth"><sg:DisplayName>Split Width</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>3.2</sg:Default></paramhints>
/// <paramhints name = "bunch"><sg:DisplayName>Bunch</sg:DisplayName><sg:Range>0.5, 8</sg:Range><sg:Default>3.5</sg:Default></paramhints>
/// <paramhints name = "footprint"><sg:DisplayName>Pixel Footprint</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>4</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0004</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distance"><sg:DisplayName>Signed Distance</sg:DisplayName></paramhints>
/// <paramhints name = "coverage"><sg:DisplayName>Coverage</sg:DisplayName></paramhints>
/// <paramhints name = "rachisMask"><sg:DisplayName>Rachis Mask</sg:DisplayName></paramhints>
/// <paramhints name = "calamusMask"><sg:DisplayName>Calamus Mask</sg:DisplayName></paramhints>
/// <paramhints name = "ridge"><sg:DisplayName>Barb Ridge</sg:DisplayName></paramhints>
/// <paramhints name = "valley"><sg:DisplayName>Barbule Valley</sg:DisplayName></paramhints>
/// <paramhints name = "barbuleTex"><sg:DisplayName>Barbule Lattice</sg:DisplayName></paramhints>
/// <paramhints name = "splitMask"><sg:DisplayName>Split Bunching</sg:DisplayName></paramhints>
/// <paramhints name = "gapMask"><sg:DisplayName>Gap Mask</sg:DisplayName></paramhints>
/// <paramhints name = "zip"><sg:DisplayName>Zip</sg:DisplayName></paramhints>
/// <paramhints name = "tip"><sg:DisplayName>Barb Tip</sg:DisplayName></paramhints>
/// <paramhints name = "edge"><sg:DisplayName>Margin</sg:DisplayName></paramhints>
/// <paramhints name = "side"><sg:DisplayName>Side</sg:DisplayName></paramhints>
/// <paramhints name = "barbId"><sg:DisplayName>Barb ID</sg:DisplayName></paramhints>
/// <paramhints name = "barbUV"><sg:DisplayName>Barb UV</sg:DisplayName></paramhints>
/// <paramhints name = "along"><sg:DisplayName>Along</sg:DisplayName></paramhints>
/// <paramhints name = "thickness"><sg:DisplayName>Thickness</sg:DisplayName></paramhints>
/// <paramhints name = "barbTangent"><sg:DisplayName>Barb Tangent</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Feather(
    float2 uv, float scale, float seed, float halfWidth, float halfLength, float pitch, float split,
    float bow, float leadWidth, float trailAngleBase, float trailAngleTip, float leadAngleBase, float leadAngleTip,
    float barbCurve, float barbWidth, float barbHeight, float sheet, float barbule, float barbuleSpacing,
    float serration, float rachisWidth, float rachisHeight, float calamus, float down, float downLength,
    float splitStart, float splitWidth, float bunch, float footprint,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distance, out float coverage, out float rachisMask,
    out float calamusMask, out float ridge, out float valley, out float barbuleTex, out float splitMask,
    out float gapMask, out float zip, out float tip, out float edge, out float side, out float barbId,
    out float2 barbUV, out float along, out float thickness, out float2 barbTangent)
{
    gs_materials_feather_FeatherVaneSpec s = GlslStudies_Feather_Spec(bow, leadWidth, trailAngleBase, trailAngleTip,
        leadAngleBase, leadAngleTip, barbCurve, barbWidth, barbHeight, sheet, barbule, barbuleSpacing, serration,
        rachisWidth, rachisHeight, calamus, down, downLength, splitStart, splitWidth, bunch, footprint, seed);
    float2 span = float2(clamp(halfWidth, 0.05, 1.0), clamp(halfLength, 0.1, 2.0));
    float pt = clamp(pitch, 0.002, 0.05);
    float sp = clamp(split, 0.0, 1.0);
    float2 q = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-6);

    gs_materials_feather_FeatherVane f = GlslStudies_Feather_At(q, span, pt, sp, s);
    float h = max(-f.d, 0.0);
    float hx = max(-GlslStudies_Feather_At(q + float2(e, 0), span, pt, sp, s).d, 0.0);
    float hy = max(-GlslStudies_Feather_At(q + float2(0, e), span, pt, sp, s).d, 0.0);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    distance = f.d;
    coverage = step(f.d, 0.0);
    rachisMask = f.rachis;
    calamusMask = f.calamus;
    ridge = f.ridge;
    valley = f.valley;
    barbuleTex = f.barbuleTex;
    splitMask = f.split;
    gapMask = f.gap;
    zip = f.zip;
    tip = f.tip;
    edge = f.edge;
    side = f.side;
    barbId = f.barbId;
    barbUV = float2(f.barbU, f.barbS);
    along = f.along;
    thickness = f.thick;
    barbTangent = f.tangent.xz;
}
