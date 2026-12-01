// GLSL Studies: Shader Graph node for materials/11_honeycomb (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/11_honeycomb.glsl (MIT). See Third Party Notices.md.
// Plan view of the expanded paper honeycomb block: paperCell(p, spec) is a 3D distance field, evaluated
// here on the horizontal section y = slice * block height with x (ribbon direction) along U and z (pull
// direction) along V, the block centred on the tile: p.xz = (uv - 0.5) * scale + block centre.
// Height is the knife-cut top height on the paper walls and 0 in the open cells (a top-down height
// field of the block); Section Distance is the raw field for custom profiles. Not exposed: the side /
// end faces of the block, the draft entry points and paperCellTransmit (needs the caller's albedo/light).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/11_honeycomb.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_honeycomb_PaperCellSpec GlslStudies_Honeycomb_Spec(
    float glue, float freeRatio, float thick, float glueFilm, float bend, float fillet, float pull,
    float endStart, float endEnd, float decay, float strips, float periods, float cutPhase, float blockHeight,
    float cutVar, float burr, float buckle, float lean, float seed)
{
    // Clamp to the upstream supported ranges (Shader Graph does not enforce slider ranges in code).
    float g = clamp(glue, 0.005, 1.0);
    return make_gs_materials_honeycomb_PaperCellSpec(
        g, clamp(freeRatio, 0.3, 2.0), clamp(thick, 1e-4, 0.2 * g), clamp(glueFilm, 0.0, 1.0),
        clamp(bend, 0.0, 0.45), clamp(fillet, 0.0, 2.0),
        clamp(pull, 0.0, 1.0), float2(clamp(endStart, 0.0, 1.0), clamp(endEnd, 0.0, 1.0)), clamp(decay, 1.0, 10.0),
        clamp(floor(strips + 0.5), 1.0, 64.0), clamp(periods, 0.25, 32.0), cutPhase, max(blockHeight, 1e-3),
        clamp(cutVar, 0.0, 0.005), clamp(burr, 0.0, 0.6), clamp(buckle, 0.0, 0.3), clamp(lean, 0.0, 0.2), seed);
}

// Top-down height of the block section: cut height on paper, 0 in the open cells.
float GlslStudies_Honeycomb_Surface(gs_materials_honeycomb_PaperCell c)
{
    return c.d <= 0.0 ? c.h : 0.0;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.honeycomb</sg:ProviderKey>
///     <sg:DisplayName>Paper Honeycomb</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Paper Honeycomb</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, honeycomb, paper, kraft, cells, hexagon, expanded, materials</sg:SearchTerms>
///     <sg:Tooltip>Expanded paper honeycomb seen from above: glued kraft strips pulled open into cells, double glued walls, bowed free walls, knife-cut ends (glsl-studies materials/11_honeycomb). Horizontal section of the block at Slice (0 bottom .. 1 top), block centred on the tile; lengths in units of uv * Scale. Height is the cut height on the walls and 0 in the cells; the block's side faces and light transmission are not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1.3</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "glue"><sg:DisplayName>Glue Length</sg:DisplayName><sg:Range>0.005, 0.3</sg:Range><sg:Default>0.055</sg:Default></paramhints>
/// <paramhints name = "freeRatio"><sg:DisplayName>Free Wall Ratio</sg:DisplayName><sg:Range>0.3, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "thick"><sg:DisplayName>Paper Thickness</sg:DisplayName><sg:Range>0.0001, 0.02</sg:Range><sg:Default>0.0028</sg:Default></paramhints>
/// <paramhints name = "glueFilm"><sg:DisplayName>Glue Film</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "bend"><sg:DisplayName>Bend Radius</sg:DisplayName><sg:Range>0, 0.45</sg:Range><sg:Default>0.14</sg:Default></paramhints>
/// <paramhints name = "fillet"><sg:DisplayName>Glue Fillet</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "pull"><sg:DisplayName>Pull</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6667</sg:Default></paramhints>
/// <paramhints name = "endStart"><sg:DisplayName>End Restraint Start</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "endEnd"><sg:DisplayName>End Restraint End</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "decay"><sg:DisplayName>Restraint Decay</sg:DisplayName><sg:Range>1, 10</sg:Range><sg:Default>4</sg:Default></paramhints>
/// <paramhints name = "strips"><sg:DisplayName>Strips</sg:DisplayName><sg:Range>1, 64</sg:Range><sg:Default>12</sg:Default></paramhints>
/// <paramhints name = "periods"><sg:DisplayName>Periods</sg:DisplayName><sg:Range>0.25, 32</sg:Range><sg:Default>7</sg:Default></paramhints>
/// <paramhints name = "cutPhase"><sg:DisplayName>Cut Phase</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "blockHeight"><sg:DisplayName>Block Height</sg:DisplayName><sg:Range>0.001, 2</sg:Range><sg:Default>0.23</sg:Default></paramhints>
/// <paramhints name = "cutVar"><sg:DisplayName>Cut Wander</sg:DisplayName><sg:Range>0, 0.005</sg:Range><sg:Default>0.0015</sg:Default></paramhints>
/// <paramhints name = "burr"><sg:DisplayName>Burr</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "buckle"><sg:DisplayName>Buckle</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "lean"><sg:DisplayName>Lean (rad)</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distance"><sg:DisplayName>Section Distance</sg:DisplayName></paramhints>
/// <paramhints name = "wallMask"><sg:DisplayName>Wall Mask</sg:DisplayName></paramhints>
/// <paramhints name = "fibre"><sg:DisplayName>Fibre</sg:DisplayName></paramhints>
/// <paramhints name = "glueMask"><sg:DisplayName>Glued Wall Mask</sg:DisplayName></paramhints>
/// <paramhints name = "glueLine"><sg:DisplayName>Glue Line</sg:DisplayName></paramhints>
/// <paramhints name = "plies"><sg:DisplayName>Plies</sg:DisplayName></paramhints>
/// <paramhints name = "edgeMask"><sg:DisplayName>Cut Edge Mask</sg:DisplayName></paramhints>
/// <paramhints name = "cellId"><sg:DisplayName>Cell ID</sg:DisplayName></paramhints>
/// <paramhints name = "stripIndex"><sg:DisplayName>Strip Index</sg:DisplayName></paramhints>
/// <paramhints name = "row"><sg:DisplayName>Cell Row</sg:DisplayName></paramhints>
/// <paramhints name = "arc"><sg:DisplayName>Strip Arc Coordinate</sg:DisplayName></paramhints>
/// <paramhints name = "opening"><sg:DisplayName>Opening</sg:DisplayName></paramhints>
/// <paramhints name = "side"><sg:DisplayName>Side</sg:DisplayName></paramhints>
/// <paramhints name = "centreDistance"><sg:DisplayName>Centre Surface Distance</sg:DisplayName></paramhints>
/// <paramhints name = "wallTangent"><sg:DisplayName>Wall Tangent</sg:DisplayName></paramhints>
/// <paramhints name = "wallNormal"><sg:DisplayName>Wall Normal</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Honeycomb(
    float2 uv, float scale, float seed, float slice,
    float glue, float freeRatio, float thick, float glueFilm, float bend, float fillet, float pull,
    float endStart, float endEnd, float decay, float strips, float periods, float cutPhase, float blockHeight,
    float cutVar, float burr, float buckle, float lean,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distance, out float wallMask, out float fibre,
    out float glueMask, out float glueLine, out float plies, out float edgeMask, out float cellId,
    out float stripIndex, out float row, out float arc, out float opening, out float side,
    out float centreDistance, out float2 wallTangent, out float2 wallNormal)
{
    gs_materials_honeycomb_PaperCellSpec s = GlslStudies_Honeycomb_Spec(glue, freeRatio, thick, glueFilm, bend,
        fillet, pull, endStart, endEnd, decay, strips, periods, cutPhase, blockHeight, cutVar, burr, buckle, lean,
        seed);
    float xc;
    float4 frame = gs_materials_honeycomb_paperCellFrame(s, xc);
    float2 q = (uv - 0.5) * scale + float2(xc, 0.5 * (frame.x + frame.y));
    float y = clamp(slice, 0.0, 1.0) * s.height;
    float e = max(normalStep, 1e-6);

    gs_materials_honeycomb_PaperCell c = gs_materials_honeycomb_paperCell(float3(q.x, y, q.y), s);
    float h = GlslStudies_Honeycomb_Surface(c);
    float hx = GlslStudies_Honeycomb_Surface(gs_materials_honeycomb_paperCell(float3(q.x + e, y, q.y), s));
    float hy = GlslStudies_Honeycomb_Surface(gs_materials_honeycomb_paperCell(float3(q.x, y, q.y + e), s));

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    distance = c.d;
    wallMask = c.d <= 0.0 ? 1.0 : 0.0;
    fibre = c.fibre;
    glueMask = c.glue;
    glueLine = c.glueLine;
    plies = c.plies;
    edgeMask = c.edge;
    cellId = c.cell;
    stripIndex = c.strip;
    row = c.row;
    arc = c.s;
    opening = c.open;
    side = c.side;
    centreDistance = c.sd;
    wallTangent = c.tangent.xz;
    wallNormal = c.normal.xz;
}
