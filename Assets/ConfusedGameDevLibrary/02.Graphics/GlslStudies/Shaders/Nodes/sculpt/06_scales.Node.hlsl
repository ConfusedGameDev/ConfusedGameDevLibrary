// GLSL Studies: Shader Graph node for sculpt/06_scales (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/06_scales.glsl (MIT). See Third Party Notices.md.
// scales(): the imbricated scale lattice with its exponential size gradient (Taper). uv.x runs across
// the rows (1 unit = one column pitch), uv.y toward the head; tips point to -V.
// Left out: scalesLattice() (caller-mapped lattice for arbitrary tube profiles) and scalesBound().
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/06_scales.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_scales_ScalesSpec GlslStudies_Scales_Spec(
    float shape, float aspect, float width, float overlap, float rise, float dome, float keel, float keelWidth,
    float bevel, float undercut, float gap, float rings, float ringDepth, float striae, float striaDepth,
    float jitterSize, float jitterAngle, float raised, float taper, float columns)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes
    // (the candidate loops of the lattice are sized for these ranges).
    return make_gs_sculpt_scales_ScalesSpec(
        clamp(shape, 0.0, 2.0), clamp(aspect, 0.7, 2.0), clamp(width, 0.9, 1.5), clamp(overlap, 0.2, 0.6),
        clamp(rise, 0.0, 0.12), clamp(dome, 0.0, 0.06), clamp(keel, 0.0, 0.05), clamp(keelWidth, 0.0, 0.4),
        clamp(bevel, 0.0, 0.25), clamp(undercut, 0.0, 0.03), clamp(gap, 0.0, 0.15),
        clamp(rings, 0.0, 10.0), clamp(ringDepth, 0.0, 0.006), clamp(striae, 0.0, 40.0), clamp(striaDepth, 0.0, 0.003),
        clamp(jitterSize, 0.0, 0.1), clamp(jitterAngle, 0.0, 0.12), clamp(raised, 0.0, 1.0),
        clamp(taper, -0.05, 0.05), max(round(columns), 0.0));
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.scales</sg:ProviderKey>
///     <sg:DisplayName>Scales</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Scales</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, scales, reptile, fish, snake, dragon, imbricated, roof tile, height, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Imbricated reptile / fish scales: overlapping tilted plates with rounded free edges, keels, growth rings and striae (glsl-studies sculpt/06_scales). One unit of uv * Scale is one column pitch; heights are in column pitches; tips point to -V.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>6</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "shape"><sg:DisplayName>Shape (Round, Pointed, Hex)</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.75</sg:Default></paramhints>
/// <paramhints name = "aspect"><sg:DisplayName>Aspect</sg:DisplayName><sg:Range>0.7, 2</sg:Range><sg:Default>1.5</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Width</sg:DisplayName><sg:Range>0.9, 1.5</sg:Range><sg:Default>1.24</sg:Default></paramhints>
/// <paramhints name = "overlap"><sg:DisplayName>Overlap</sg:DisplayName><sg:Range>0.2, 0.6</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "rise"><sg:DisplayName>Rise</sg:DisplayName><sg:Range>0, 0.12</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "dome"><sg:DisplayName>Dome</sg:DisplayName><sg:Range>0, 0.06</sg:Range><sg:Default>0.022</sg:Default></paramhints>
/// <paramhints name = "keel"><sg:DisplayName>Keel</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "keelWidth"><sg:DisplayName>Keel Width</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.13</sg:Default></paramhints>
/// <paramhints name = "bevel"><sg:DisplayName>Bevel</sg:DisplayName><sg:Range>0, 0.25</sg:Range><sg:Default>0.11</sg:Default></paramhints>
/// <paramhints name = "undercut"><sg:DisplayName>Undercut</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.012</sg:Default></paramhints>
/// <paramhints name = "gap"><sg:DisplayName>Gap</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "rings"><sg:DisplayName>Rings</sg:DisplayName><sg:Range>0, 10</sg:Range><sg:Default>5</sg:Default></paramhints>
/// <paramhints name = "ringDepth"><sg:DisplayName>Ring Depth</sg:DisplayName><sg:Range>0, 0.006</sg:Range><sg:Default>0.003</sg:Default></paramhints>
/// <paramhints name = "striae"><sg:DisplayName>Striae</sg:DisplayName><sg:Range>0, 40</sg:Range><sg:Default>24</sg:Default></paramhints>
/// <paramhints name = "striaDepth"><sg:DisplayName>Stria Depth</sg:DisplayName><sg:Range>0, 0.003</sg:Range><sg:Default>0.0015</sg:Default></paramhints>
/// <paramhints name = "jitterSize"><sg:DisplayName>Size Jitter</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "jitterAngle"><sg:DisplayName>Angle Jitter (rad)</sg:DisplayName><sg:Range>0, 0.12</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "raised"><sg:DisplayName>Raised</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "taper"><sg:DisplayName>Taper</sg:DisplayName><sg:Range>-0.05, 0.05</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "columns"><sg:DisplayName>Columns (Tube Wrap)</sg:DisplayName><sg:Range>0, 64</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "scaleId"><sg:DisplayName>Scale ID</sg:DisplayName></paramhints>
/// <paramhints name = "cell"><sg:DisplayName>Cell (Column, Row)</sg:DisplayName></paramhints>
/// <paramhints name = "local"><sg:DisplayName>Local (Across, Root to Tip)</sg:DisplayName></paramhints>
/// <paramhints name = "edge"><sg:DisplayName>Edge Distance</sg:DisplayName></paramhints>
/// <paramhints name = "ring"><sg:DisplayName>Ring Phase</sg:DisplayName></paramhints>
/// <paramhints name = "overlapMask"><sg:DisplayName>Overlap Slot</sg:DisplayName></paramhints>
/// <paramhints name = "keelMask"><sg:DisplayName>Keel Mask</sg:DisplayName></paramhints>
/// <paramhints name = "size"><sg:DisplayName>Size</sg:DisplayName></paramhints>
/// <paramhints name = "anchor"><sg:DisplayName>Anchor</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Scales(
    float2 uv, float scale, float seed,
    float shape, float aspect, float width, float overlap, float rise, float dome, float keel, float keelWidth,
    float bevel, float undercut, float gap, float rings, float ringDepth, float striae, float striaDepth,
    float jitterSize, float jitterAngle, float raised, float taper, float columns,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float scaleId, out float2 cell, out float2 local, out float edge,
    out float ring, out float overlapMask, out float keelMask, out float size, out float2 anchor)
{
    gs_sculpt_scales_ScalesSpec s = GlslStudies_Scales_Spec(shape, aspect, width, overlap, rise, dome, keel, keelWidth,
        bevel, undercut, gap, rings, ringDepth, striae, striaDepth, jitterSize, jitterAngle, raised, taper, columns);
    float2 p = uv * scale + GlslStudies_SeedOffset(seed);
    float e = max(normalStep, 1e-5);

    gs_sculpt_scales_Scales r = gs_sculpt_scales_scales(p, s);
    float hx = gs_sculpt_scales_scales(p + float2(e, 0), s).h;
    float hy = gs_sculpt_scales_scales(p + float2(0, e), s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    scaleId = r.id;
    cell = r.cell;
    local = r.local;
    edge = r.edge;
    ring = r.ring;
    overlapMask = r.overlap;
    keelMask = r.keel;
    size = r.size;
    anchor = r.anchor;
}
