// GLSL Studies: Shader Graph node for sculpt/13_chiseledge (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/13_chiseledge.glsl (MIT). See Third Party Notices.md.
// The face dressing only (chiselFace): drafted margin, claw-tooled or point-dressed field, bedding
// seams. Each uv tile (0..1) is one square dressed face of side Face Size (scene units), with its
// own seed; the rim distances chiselFace needs are the distances to the tile border. The arris
// spalling (chiselEdge) and the full block (chiselBox) are SDF operators on a 3D block and are not
// exposed on this node.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/13_chiseledge.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_chiseledge_ChiselFaceSpec GlslStudies_ChiselFace_Spec(
    float draft, float recess, float pitch, float tooth, float stroke, float angle, float claw, float pock,
    float flaw, float seed)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes
    // (tooth <= .3 pitch, recess <= .5 draft; pitch and stroke must be > 0).
    float draftC = max(draft, 0.0);
    float pitchC = max(pitch, 1e-4);
    return make_gs_sculpt_chiseledge_ChiselFaceSpec(
        draftC, clamp(recess, 0.0, 0.5 * draftC), pitchC, clamp(tooth, 0.0, 0.3 * pitchC),
        max(stroke, 1e-3), angle, clamp(claw, 0.0, 1.0), max(pock, 0.0), clamp(flaw, 0.0, 1.0), seed);
}

// One dressed face per uv tile: q = position on the face (0..size), rim = distance to its border.
gs_sculpt_chiseledge_ChiselFace GlslStudies_ChiselFace_At(float2 uv, float size,
                                                          gs_sculpt_chiseledge_ChiselFaceSpec s)
{
    float2 tile = floor(uv);
    float2 q = (uv - tile) * size;
    s.seed += 7.0 * (tile.x + 13.0 * tile.y);
    return gs_sculpt_chiseledge_chiselFace(q, min(q, size - q), s);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.chiseledge</sg:ProviderKey>
///     <sg:DisplayName>Chisel Face</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Chisel Face</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, chisel, stone, ashlar, masonry, claw, tooling, dressed, margin, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Dressed ashlar face: drafted margin round a claw-tooled or point-dressed field with bedding seams, one square face of side Face Size per uv tile (glsl-studies sculpt/13_chiseledge, chiselFace). Height is the cut depth (0 or below) in scene units; arris spalling and the 3D block are not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Face Size</sg:DisplayName><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "draft"><sg:DisplayName>Margin Width</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "recess"><sg:DisplayName>Margin Recess</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "pitch"><sg:DisplayName>Tooth Pitch</sg:DisplayName><sg:Range>0.002, 0.03</sg:Range><sg:Default>0.006</sg:Default></paramhints>
/// <paramhints name = "tooth"><sg:DisplayName>Tooth Depth</sg:DisplayName><sg:Range>0, 0.005</sg:Range><sg:Default>0.0009</sg:Default></paramhints>
/// <paramhints name = "stroke"><sg:DisplayName>Stroke Length</sg:DisplayName><sg:Range>0.02, 0.3</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "angle"><sg:DisplayName>Stroke Angle (rad)</sg:DisplayName><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "claw"><sg:DisplayName>Claw (vs Point)</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "pock"><sg:DisplayName>Pock Depth</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "flaw"><sg:DisplayName>Seam Probability</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "tool"><sg:DisplayName>Tool Phase</sg:DisplayName></paramhints>
/// <paramhints name = "cavity"><sg:DisplayName>Cavity</sg:DisplayName></paramhints>
/// <paramhints name = "margin"><sg:DisplayName>Margin Mask</sg:DisplayName></paramhints>
/// <paramhints name = "flawMask"><sg:DisplayName>Seam Mask</sg:DisplayName></paramhints>
/// <paramhints name = "strokeId"><sg:DisplayName>Stroke ID</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_ChiselEdge(
    float2 uv, float scale, float seed,
    float draft, float recess, float pitch, float tooth, float stroke, float angle, float claw, float pock,
    float flaw,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float tool, out float cavity, out float margin,
    out float flawMask, out float strokeId)
{
    gs_sculpt_chiseledge_ChiselFaceSpec s = GlslStudies_ChiselFace_Spec(draft, recess, pitch, tooth, stroke,
        angle, claw, pock, flaw, seed);
    float size = max(scale, 1e-4);
    float e = max(normalStep, 1e-6);
    float eu = e / size;                 // the same step in uv

    gs_sculpt_chiseledge_ChiselFace f = GlslStudies_ChiselFace_At(uv, size, s);
    float hx = GlslStudies_ChiselFace_At(uv + float2(eu, 0), size, s).h;
    float hy = GlslStudies_ChiselFace_At(uv + float2(0, eu), size, s).h;

    height = f.h;
    normalTS = GlslStudies_NormalFromHeights(f.h, hx, hy, e, normalStrength);
    tool = f.tool;
    cavity = f.cavity;
    margin = f.margin;
    flawMask = f.flaw;
    strokeId = f.id;
}
