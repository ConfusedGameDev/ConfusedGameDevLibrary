// GLSL Studies: Shader Graph node for sculpt/19_gyroidinfill (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/19_gyroidinfill.glsl (MIT). See Third Party Notices.md.
// The study slices a caller-supplied solid into FDM print beads. The node hosts the exact slicer entry
// (gyroidInfillSliced) on a flat slab seen from above: the part is a rounded-rectangle prism centred on
// uv = 0.5 and printed along the view axis, Part Layers tall. The study is evaluated on the horizontal
// plane at the top of layer round(Section * Part Layers) and Height = max(-(returned distance), -Void
// Depth): Section = 1 shows the finished top skin, lower values a section through perimeters and sparse
// infill. Beads stand slightly proud; in open voids and outside the part the distance keeps growing, so
// the height is floored at Void Depth (one layer by default).
// Left out: the SDF + normal entry (gyroidInfill) for arbitrary solids, the elephant foot amount
// (upstream default) and side views of the layer lines.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/19_gyroidinfill.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_gyroidinfill_GyroidInfillSpec GlslStudies_Gyroidinfill_Spec(
    float layerHeight, float lineWidth, float perimeters, float skinLayers, float infill, float density,
    float fuse, float2 seamCenter, float seamAngle, float seamWidth, float seamBlob, float relief)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    gs_sculpt_gyroidinfill_GyroidInfillSpec s = gs_sculpt_gyroidinfill_gyroidInfillSpec();
    s.layerHeight = max(layerHeight, 1e-4);
    s.lineWidth = max(lineWidth, s.layerHeight);            // upstream: lineWidth must be >= layerHeight
    s.perimeters = (int)clamp(round(perimeters), 0.0, 6.0);
    s.skinLayers = (int)clamp(round(skinLayers), 0.0, 8.0);
    s.infill = (int)clamp(round(infill), 0.0, 3.0);
    s.density = clamp(density, 0.0, 0.6);
    s.fuse = clamp(fuse, 0.0, 0.4);
    s.seamCenter = seamCenter;
    s.seamAngle = seamAngle;
    s.seamWidth = max(seamWidth, 0.0);
    s.seamBlob = max(seamBlob, 0.0);
    s.relief = clamp(relief, 0.0, 1.0);
    return s;
}

// Signed distance to the part outline: a rounded rectangle centred on the origin (negative inside).
float GlslStudies_Gyroidinfill_Outline(float2 pc, float2 halfSize, float radius)
{
    float2 q = abs(pc) - halfSize + radius;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

// pc = point in the section plane relative to the part centre, y = height of the section plane,
// top = part height, so = pattern offset (seed).
gs_sculpt_gyroidinfill_GyroidInfill GlslStudies_Gyroidinfill_At(float2 pc, float y, float top, float2 halfSize,
    float radius, float2 so, gs_sculpt_gyroidinfill_GyroidInfillSpec s)
{
    float dh = GlslStudies_Gyroidinfill_Outline(pc, halfSize, radius);
    return gs_sculpt_gyroidinfill_gyroidInfillSliced(dh, top - y, y, float3(pc.x + so.x, y, pc.y + so.y), s);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.gyroidinfill</sg:ProviderKey>
///     <sg:DisplayName>3D Print Infill</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>3D Print Infill</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, gyroid, infill, 3d print, FDM, layer, perimeter, bead, honeycomb, slicer, sculpt</sg:SearchTerms>
///     <sg:Tooltip>FDM print beads of a rounded-rectangle part centred on uv 0.5, seen from above at a chosen layer: perimeters, raster skins and gyroid, grid, honeycomb or line infill, with part, wall, seam and bead masks; side walls and arbitrary solids are not exposed (glsl-studies sculpt/19_gyroidinfill). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "partHalfSize"><sg:DisplayName>Part Half Size</sg:DisplayName><sg:Default>0.4, 0.3</sg:Default></paramhints>
/// <paramhints name = "partRadius"><sg:DisplayName>Part Corner Radius</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "partLayers"><sg:DisplayName>Part Layers</sg:DisplayName><sg:Range>1, 200</sg:Range><sg:Default>40</sg:Default></paramhints>
/// <paramhints name = "section"><sg:DisplayName>Section</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "voidDepth"><sg:DisplayName>Void Depth</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.0125</sg:Default></paramhints>
/// <paramhints name = "layerHeight"><sg:DisplayName>Layer Height</sg:DisplayName><sg:Range>0.002, 0.05</sg:Range><sg:Default>0.0125</sg:Default></paramhints>
/// <paramhints name = "lineWidth"><sg:DisplayName>Line Width</sg:DisplayName><sg:Range>0.004, 0.1</sg:Range><sg:Default>0.026</sg:Default></paramhints>
/// <paramhints name = "perimeters"><sg:DisplayName>Perimeters</sg:DisplayName><sg:Range>0, 6</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "skinLayers"><sg:DisplayName>Skin Layers</sg:DisplayName><sg:Range>0, 8</sg:Range><sg:Default>4</sg:Default></paramhints>
/// <paramhints name = "infill"><sg:DisplayName>Infill (0 Gyroid, 1 Grid, 2 Honeycomb, 3 Lines)</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "density"><sg:DisplayName>Infill Density</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "fuse"><sg:DisplayName>Fuse</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "relief"><sg:DisplayName>Bead Relief</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "seamAngle"><sg:DisplayName>Seam Angle (rad)</sg:DisplayName><sg:Default>2.4</sg:Default></paramhints>
/// <paramhints name = "seamWidth"><sg:DisplayName>Seam Width</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.018</sg:Default></paramhints>
/// <paramhints name = "seamBlob"><sg:DisplayName>Seam Blob</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.006</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.001</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "part"><sg:DisplayName>Part (0 Perimeter, 1 Skin, 2 Infill)</sg:DisplayName></paramhints>
/// <paramhints name = "wallIndex"><sg:DisplayName>Wall Index</sg:DisplayName></paramhints>
/// <paramhints name = "seamMask"><sg:DisplayName>Seam Mask</sg:DisplayName></paramhints>
/// <paramhints name = "joint"><sg:DisplayName>Bead Joint Distance</sg:DisplayName></paramhints>
/// <paramhints name = "beadId"><sg:DisplayName>Bead ID</sg:DisplayName></paramhints>
/// <paramhints name = "layer"><sg:DisplayName>Layer</sg:DisplayName></paramhints>
/// <paramhints name = "outline"><sg:DisplayName>Outline Distance</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Gyroidinfill(
    float2 uv, float scale, float seed, float2 partHalfSize, float partRadius, float partLayers, float section,
    float voidDepth,
    float layerHeight, float lineWidth, float perimeters, float skinLayers, float infill, float density,
    float fuse, float relief, float seamAngle, float seamWidth, float seamBlob,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float part, out float wallIndex, out float seamMask,
    out float joint, out float beadId, out float layer, out float outline)
{
    // The seed slides the infill and raster patterns under the fixed outline; the seam stays on the part.
    float2 so = GlslStudies_SeedOffset(seed);
    gs_sculpt_gyroidinfill_GyroidInfillSpec s = GlslStudies_Gyroidinfill_Spec(layerHeight, lineWidth, perimeters,
        skinLayers, infill, density, fuse, so, seamAngle, seamWidth, seamBlob, relief);
    float2 hs = max(partHalfSize, 1e-3);
    float rad = clamp(partRadius, 0.0, min(hs.x, hs.y));
    float n = clamp(round(partLayers), 1.0, 200.0);
    float cut = clamp(round(saturate(section) * n), 1.0, n);
    // Just below the layer interface, so the layer index is stable: the top of the beads of layer cut - 1.
    float y = (cut - 0.001) * s.layerHeight;
    float top = n * s.layerHeight;
    float2 pc = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    gs_sculpt_gyroidinfill_GyroidInfill r = GlslStudies_Gyroidinfill_At(pc, y, top, hs, rad, so, s);
    float lo = -max(voidDepth, 0.0);
    float h = max(-r.d, lo);
    float hx = max(-GlslStudies_Gyroidinfill_At(pc + float2(e, 0), y, top, hs, rad, so, s).d, lo);
    float hy = max(-GlslStudies_Gyroidinfill_At(pc + float2(0, e), y, top, hs, rad, so, s).d, lo);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    part = (float)r.part;
    wallIndex = r.wall;
    seamMask = r.seam;
    joint = r.joint;
    beadId = r.id;
    layer = r.layer;
    outline = GlslStudies_Gyroidinfill_Outline(pc, hs, rad);
}
