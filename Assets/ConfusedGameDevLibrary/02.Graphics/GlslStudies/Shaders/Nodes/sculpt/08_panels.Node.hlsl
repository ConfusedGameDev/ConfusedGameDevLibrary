// GLSL Studies: Shader Graph node for sculpt/08_panels (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/08_panels.glsl (MIT). See Third Party Notices.md.
// The height field + masks entry point panels(): k-d plate breakup, seams, edge breaks, the six
// plate constructions and fastener rows. Left out: panelsDist() (the 3D distance bound that renders
// vertical walls and the solid louvre slats; the height here is the opening floor under the slats)
// and panelsMaxHeight(). Not exposed (kept at upstream defaults): maxAspect, recessBorder,
// hatchRadius, ventPitch, ribPitch, fastenerInset, insetMinSize / insetWidth / insetDepth,
// ventClear / ventAngle / ventMax.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/08_panels.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_panels_PanelsSpec GlslStudies_Panels_Spec(
    float seed, float cellSize, float maxDepth, float minSize, float stopChance, float splitJitter, float snap,
    float gapWidth, float gapDepth, float edgeWidth, float fillet, float cornerRadius,
    float weightFlush, float weightRaised, float weightTray, float weightHatch, float weightVent, float weightRibbed,
    float raiseHeight, float trayDepth, float ventDepth, float ribHeight,
    float fastenerPitch, float fastenerRadius, float rivetChance)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    gs_sculpt_panels_PanelsSpec s = gs_sculpt_panels_panelsSpec();
    s.seed = seed;
    s.cellSize = max(cellSize, 0.05);
    s.maxDepth = (int)clamp(round(maxDepth), 0.0, 8.0);
    s.minSize = clamp(minSize, 0.02, s.cellSize);
    s.stopChance = clamp(stopChance, 0.0, 1.0);
    s.splitJitter = clamp(splitJitter, 0.0, 0.4);
    s.snap = max(snap, 0.0);
    s.gapWidth = clamp(gapWidth, 0.0, 0.02);
    s.gapDepth = clamp(gapDepth, 0.0, 0.02);
    s.edgeWidth = clamp(edgeWidth, 0.0, min(s.gapDepth, 0.01));
    s.fillet = clamp(fillet, 0.0, 1.0);
    s.cornerRadius = clamp(cornerRadius, 0.0, 0.05);
    // Type weights: >= 0 and not all zero (all zero falls back to plain FLUSH plates).
    float wF = max(weightFlush, 0.0), wR = max(weightRaised, 0.0), wT = max(weightTray, 0.0);
    float wH = max(weightHatch, 0.0), wV = max(weightVent, 0.0), wB = max(weightRibbed, 0.0);
    if (wF + wR + wT + wH + wV + wB <= 0.0) wF = 1.0;
    s.typeWeight[0] = wF;
    s.typeWeight[1] = wR;
    s.typeWeight[2] = wT;
    s.typeWeight[3] = wH;
    s.typeWeight[4] = wV;
    s.typeWeight[5] = wB;
    s.raiseHeight = clamp(raiseHeight, 0.0, 0.01);
    s.trayDepth = clamp(trayDepth, 0.0, 0.02);
    s.ventDepth = clamp(ventDepth, 0.0, 0.03);
    s.ribHeight = clamp(ribHeight, 0.0, 0.4 * s.ribPitch);
    s.fastenerPitch = max(fastenerPitch, 0.005);
    s.fastenerRadius = clamp(fastenerRadius, 0.0, 0.008);
    s.rivetChance = clamp(rivetChance, 0.0, 1.0);
    return s;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.panels</sg:ProviderKey>
///     <sg:DisplayName>Hull Panels</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Hull Panels</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, panels, hull, plating, sci-fi, hard surface, greeble, rivets, seams, hatch, vent, height, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Hard-surface hull plating: recursive panel breakup with sealed seams, edge breaks, six plate constructions and fastener rows (glsl-studies sculpt/08_panels). Lengths and heights are world units of uv * Scale (1 unit = 1 m at the defaults); louvre slats are not in the height field.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "cellSize"><sg:DisplayName>Frame Size</sg:DisplayName><sg:Range>0.2, 8</sg:Range><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "maxDepth"><sg:DisplayName>Split Levels</sg:DisplayName><sg:Range>0, 8</sg:Range><sg:Default>5</sg:Default></paramhints>
/// <paramhints name = "minSize"><sg:DisplayName>Min Plate Size</sg:DisplayName><sg:Range>0.02, 2</sg:Range><sg:Default>0.16</sg:Default></paramhints>
/// <paramhints name = "stopChance"><sg:DisplayName>Stop Chance</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "splitJitter"><sg:DisplayName>Split Jitter</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "snap"><sg:DisplayName>Snap Grid</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "gapWidth"><sg:DisplayName>Gap Width</sg:DisplayName><sg:Range>0, 0.02</sg:Range><sg:Default>0.003</sg:Default></paramhints>
/// <paramhints name = "gapDepth"><sg:DisplayName>Gap Depth</sg:DisplayName><sg:Range>0, 0.02</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "edgeWidth"><sg:DisplayName>Edge Break</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.0012</sg:Default></paramhints>
/// <paramhints name = "fillet"><sg:DisplayName>Fillet (Chamfer to Round)</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "cornerRadius"><sg:DisplayName>Corner Radius</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.008</sg:Default></paramhints>
/// <paramhints name = "weightFlush"><sg:DisplayName>Weight Flush</sg:DisplayName><sg:Range>0, 5</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "weightRaised"><sg:DisplayName>Weight Raised</sg:DisplayName><sg:Range>0, 5</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "weightTray"><sg:DisplayName>Weight Tray</sg:DisplayName><sg:Range>0, 5</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "weightHatch"><sg:DisplayName>Weight Hatch</sg:DisplayName><sg:Range>0, 5</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "weightVent"><sg:DisplayName>Weight Vent</sg:DisplayName><sg:Range>0, 5</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "weightRibbed"><sg:DisplayName>Weight Ribbed</sg:DisplayName><sg:Range>0, 5</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "raiseHeight"><sg:DisplayName>Raise Height</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.0025</sg:Default></paramhints>
/// <paramhints name = "trayDepth"><sg:DisplayName>Tray Depth</sg:DisplayName><sg:Range>0, 0.02</sg:Range><sg:Default>0.006</sg:Default></paramhints>
/// <paramhints name = "ventDepth"><sg:DisplayName>Vent Depth</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.014</sg:Default></paramhints>
/// <paramhints name = "ribHeight"><sg:DisplayName>Rib Height</sg:DisplayName><sg:Range>0, 0.018</sg:Range><sg:Default>0.0035</sg:Default></paramhints>
/// <paramhints name = "fastenerPitch"><sg:DisplayName>Fastener Pitch</sg:DisplayName><sg:Range>0.005, 0.2</sg:Range><sg:Default>0.035</sg:Default></paramhints>
/// <paramhints name = "fastenerRadius"><sg:DisplayName>Fastener Radius</sg:DisplayName><sg:Range>0, 0.008</sg:Range><sg:Default>0.0032</sg:Default></paramhints>
/// <paramhints name = "rivetChance"><sg:DisplayName>Rivet Chance</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "seam"><sg:DisplayName>Seam Distance</sg:DisplayName></paramhints>
/// <paramhints name = "plateId"><sg:DisplayName>Plate ID</sg:DisplayName></paramhints>
/// <paramhints name = "plateType"><sg:DisplayName>Plate Type (0-5)</sg:DisplayName></paramhints>
/// <paramhints name = "local"><sg:DisplayName>Plate UV</sg:DisplayName></paramhints>
/// <paramhints name = "plateSize"><sg:DisplayName>Plate Size</sg:DisplayName></paramhints>
/// <paramhints name = "fastener"><sg:DisplayName>Fastener</sg:DisplayName></paramhints>
/// <paramhints name = "rivet"><sg:DisplayName>Rivet</sg:DisplayName></paramhints>
/// <paramhints name = "cavity"><sg:DisplayName>Cavity</sg:DisplayName></paramhints>
/// <paramhints name = "wear"><sg:DisplayName>Wear</sg:DisplayName></paramhints>
/// <paramhints name = "edge"><sg:DisplayName>Edge Break</sg:DisplayName></paramhints>
/// <paramhints name = "gapMask"><sg:DisplayName>Gap Mask</sg:DisplayName></paramhints>
/// <paramhints name = "border"><sg:DisplayName>Border Width</sg:DisplayName></paramhints>
/// <paramhints name = "hatchBand"><sg:DisplayName>Hatch Band</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Panels(
    float2 uv, float scale, float seed,
    float cellSize, float maxDepth, float minSize, float stopChance, float splitJitter, float snap,
    float gapWidth, float gapDepth, float edgeWidth, float fillet, float cornerRadius,
    float weightFlush, float weightRaised, float weightTray, float weightHatch, float weightVent, float weightRibbed,
    float raiseHeight, float trayDepth, float ventDepth, float ribHeight,
    float fastenerPitch, float fastenerRadius, float rivetChance,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float seam, out float plateId, out float plateType,
    out float2 local, out float2 plateSize, out float fastener, out float rivet, out float cavity, out float wear,
    out float edge, out float gapMask, out float border, out float hatchBand)
{
    gs_sculpt_panels_PanelsSpec s = GlslStudies_Panels_Spec(seed, cellSize, maxDepth, minSize, stopChance, splitJitter,
        snap, gapWidth, gapDepth, edgeWidth, fillet, cornerRadius,
        weightFlush, weightRaised, weightTray, weightHatch, weightVent, weightRibbed,
        raiseHeight, trayDepth, ventDepth, ribHeight, fastenerPitch, fastenerRadius, rivetChance);
    float2 p = uv * scale;
    float e = max(normalStep, 1e-6);

    gs_sculpt_panels_Panels r = gs_sculpt_panels_panels(p, s);
    float hx = gs_sculpt_panels_panels(p + float2(e, 0), s).h;
    float hy = gs_sculpt_panels_panels(p + float2(0, e), s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    seam = r.seam;
    plateId = r.id;
    plateType = (float)r.type;
    local = r.local;
    plateSize = r.size;
    fastener = r.fastener;
    rivet = r.rivet;
    cavity = r.cavity;
    wear = r.wear;
    edge = r.edge;
    gapMask = r.gap;
    border = r.border;
    hatchBand = r.hatchBand;
}
