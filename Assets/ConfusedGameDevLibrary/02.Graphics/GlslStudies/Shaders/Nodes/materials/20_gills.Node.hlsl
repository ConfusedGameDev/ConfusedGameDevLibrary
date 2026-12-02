// GLSL Studies: Shader Graph node for materials/20_gills (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/20_gills.glsl (MIT). See Third Party Notices.md.
// The study is a 3D distance field of a whole gilled mushroom. This node shows the underside of
// the cap in plan (looking up the stem axis, cap axis at the uv centre): the field is sampled on a
// surface parallel to the hymenophore (upstream's mushroomGills_under), Cut Depth below it, so it
// cuts through the hanging gill plates, and height = -distance: plates stand up as thin radial
// ridges with the lamellula tiers between them, the stem is the solid disc in the middle.
// Left out: the cap dome and cuticle, the stem body, ring and base (their spec fields stay at the
// upstream defaults), the full gill depth profile below the cut and the translucency helper.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/20_gills.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_gills_MushroomGillsSpec GlslStudies_Gills_Spec(
    float tiers, float shortFrac, float depth, float thickRoot, float thickEdge,
    float attach, float freeGap, float decurrence, float wave, float waveLen,
    float erose, float jitter, float fork, float forkLen, float arch, float inroll,
    float rimThick, float rimRound, float stemRadius, float stemFlare, float fillet)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    gs_materials_gills_MushroomGillsSpec s = gs_materials_gills_mushroomGillsSpec();
    s.tiers = clamp(round(tiers), 0.0, 3.0);
    s.shortFrac = clamp(shortFrac, 0.2, 0.8);
    s.depth = clamp(depth, 0.0, 0.3);
    s.thickRoot = clamp(thickRoot, 0.0, 0.025);
    s.thickEdge = clamp(thickEdge, 0.0, 0.025);
    s.attach = clamp(attach, 0.0, 2.0);
    s.freeGap = clamp(freeGap, 0.0, 0.15);
    s.decurrence = clamp(decurrence, 0.0, 0.8);
    s.wave = clamp(wave, 0.0, 0.015);
    s.waveLen = clamp(waveLen, 0.1, 1.0);
    s.erose = clamp(erose, 0.0, 0.015);
    s.jitter = clamp(jitter, 0.0, 2.0);
    s.fork = clamp(fork, 0.0, 1.0);
    s.forkLen = clamp(forkLen, 0.05, 0.4);
    s.arch = clamp(arch, 0.0, 0.4);
    s.inroll = clamp(inroll, 0.0, 0.15);
    s.rimThick = clamp(rimThick, 0.02, 0.15);
    s.rimRound = clamp(rimRound, 0.0, 0.1);
    s.stemRadius = clamp(stemRadius, 0.06, 0.3);
    s.stemFlare = clamp(stemFlare, 0.0, 0.6);
    s.fillet = clamp(fillet, 0.0, 0.15);
    return s;
}

// Cap-frame point under plan position q: on the surface cut (R units) below the hymenophore.
// Beyond the margin the surface continues level with the margin.
float3 GlslStudies_Gills_CutPoint(float2 q, float R, float cut, gs_materials_gills_MushroomGillsSpec s)
{
    float x = min(length(q) / R, 1.0);
    float y = (gs_materials_gills_mushroomGills_under(x, s).x - cut) * R;
    return float3(q.x, y, q.y);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.gills</sg:ProviderKey>
///     <sg:DisplayName>Mushroom Gills (Underside)</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Mushroom Gills (Underside)</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, mushroom, gills, lamellae, agaric, fungus, radial, hymenophore, materials</sg:SearchTerms>
///     <sg:Tooltip>Underside of a gilled mushroom cap in plan, cap axis at the uv centre: radial gill plates with lamellula tiers as relief on a cut just below the hymenophore, plus gill masks and IDs (glsl-studies materials/20_gills). Cap Radius and Crown are in uv * Scale units, the other lengths in cap radii. The cap dome, stem body, ring and translucency are not covered.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2.1</sg:Default></paramhints>
/// <paramhints name = "capRadius"><sg:DisplayName>Cap Radius</sg:DisplayName><sg:Range>0.1, 4</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "crown"><sg:DisplayName>Crown</sg:DisplayName><sg:Range>0.05, 2</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "count"><sg:DisplayName>Gill Count</sg:DisplayName><sg:Range>3, 128</sg:Range><sg:Default>48</sg:Default></paramhints>
/// <paramhints name = "lamellae"><sg:DisplayName>Lamellula Length</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "cutDepth"><sg:DisplayName>Cut Depth</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "tiers"><sg:DisplayName>Tiers</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "shortFrac"><sg:DisplayName>Short Fraction</sg:DisplayName><sg:Range>0.2, 0.8</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Gill Depth</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.18</sg:Default></paramhints>
/// <paramhints name = "thickRoot"><sg:DisplayName>Root Thickness</sg:DisplayName><sg:Range>0, 0.025</sg:Range><sg:Default>0.016</sg:Default></paramhints>
/// <paramhints name = "thickEdge"><sg:DisplayName>Edge Thickness</sg:DisplayName><sg:Range>0, 0.025</sg:Range><sg:Default>0.008</sg:Default></paramhints>
/// <paramhints name = "attach"><sg:DisplayName>Attachment</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "freeGap"><sg:DisplayName>Free Gap</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.025</sg:Default></paramhints>
/// <paramhints name = "decurrence"><sg:DisplayName>Decurrence</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "wave"><sg:DisplayName>Wave</sg:DisplayName><sg:Range>0, 0.015</sg:Range><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "waveLen"><sg:DisplayName>Wave Length</sg:DisplayName><sg:Range>0.1, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "erose"><sg:DisplayName>Erose Edge</sg:DisplayName><sg:Range>0, 0.015</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Jitter</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "fork"><sg:DisplayName>Fork</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "forkLen"><sg:DisplayName>Fork Length</sg:DisplayName><sg:Range>0.05, 0.4</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "arch"><sg:DisplayName>Arch</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.26</sg:Default></paramhints>
/// <paramhints name = "inroll"><sg:DisplayName>Inroll</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "rimThick"><sg:DisplayName>Rim Thickness</sg:DisplayName><sg:Range>0.02, 0.15</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "rimRound"><sg:DisplayName>Rim Rounding</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "stemRadius"><sg:DisplayName>Stem Radius</sg:DisplayName><sg:Range>0.06, 0.3</sg:Range><sg:Default>0.17</sg:Default></paramhints>
/// <paramhints name = "stemFlare"><sg:DisplayName>Stem Flare</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "fillet"><sg:DisplayName>Fillet</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.001</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "gillMask"><sg:DisplayName>Hymenium Mask</sg:DisplayName></paramhints>
/// <paramhints name = "plateMask"><sg:DisplayName>Plate Mask</sg:DisplayName></paramhints>
/// <paramhints name = "edgeMask"><sg:DisplayName>Free Edge Mask</sg:DisplayName></paramhints>
/// <paramhints name = "stemMask"><sg:DisplayName>Stem Mask</sg:DisplayName></paramhints>
/// <paramhints name = "collarMask"><sg:DisplayName>Collar Mask</sg:DisplayName></paramhints>
/// <paramhints name = "part"><sg:DisplayName>Part</sg:DisplayName></paramhints>
/// <paramhints name = "gillId"><sg:DisplayName>Gill ID</sg:DisplayName></paramhints>
/// <paramhints name = "slot"><sg:DisplayName>Slot</sg:DisplayName></paramhints>
/// <paramhints name = "tier"><sg:DisplayName>Tier</sg:DisplayName></paramhints>
/// <paramhints name = "gillUV"><sg:DisplayName>Gill UV</sg:DisplayName></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Radius (0..1)</sg:DisplayName></paramhints>
/// <paramhints name = "plateThickness"><sg:DisplayName>Plate Thickness</sg:DisplayName></paramhints>
/// <paramhints name = "stria"><sg:DisplayName>Striation Phase</sg:DisplayName></paramhints>
/// <paramhints name = "radialDir"><sg:DisplayName>Radial Direction</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Gills(
    float2 uv, float scale, float capRadius, float crown, float count, float lamellae, float cutDepth,
    float tiers, float shortFrac, float depth, float thickRoot, float thickEdge,
    float attach, float freeGap, float decurrence, float wave, float waveLen,
    float erose, float jitter, float fork, float forkLen, float arch, float inroll,
    float rimThick, float rimRound, float stemRadius, float stemFlare, float fillet,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float gillMask, out float plateMask, out float edgeMask,
    out float stemMask, out float collarMask, out float part, out float gillId, out float slot, out float tier,
    out float2 gillUV, out float radius, out float plateThickness, out float stria, out float2 radialDir)
{
    gs_materials_gills_MushroomGillsSpec s = GlslStudies_Gills_Spec(tiers, shortFrac, depth, thickRoot, thickEdge,
        attach, freeGap, decurrence, wave, waveLen, erose, jitter, fork, forkLen, arch, inroll,
        rimThick, rimRound, stemRadius, stemFlare, fillet);
    float R = clamp(capRadius, 0.1, 4.0);
    float2 cap = float2(R, clamp(crown, 0.05, 2.0));
    float n = clamp(count, 3.0, 128.0);
    float lam = clamp(lamellae, 0.0, 1.5);
    float cut = clamp(cutDepth, 0.0, 0.3);
    float e = max(normalStep, 1e-5);

    // Plan view from below: uv centre on the cap axis.
    float2 q = (uv - 0.5) * scale;

    gs_materials_gills_MushroomGills r = gs_materials_gills_mushroomGills(GlslStudies_Gills_CutPoint(q, R, cut, s), cap, n, lam, s);
    float hx = -gs_materials_gills_mushroomGills(GlslStudies_Gills_CutPoint(q + float2(e, 0), R, cut, s), cap, n, lam, s).d;
    float hy = -gs_materials_gills_mushroomGills(GlslStudies_Gills_CutPoint(q + float2(0, e), R, cut, s), cap, n, lam, s).d;

    height = -r.d;
    normalTS = GlslStudies_NormalFromHeights(height, hx, hy, e, normalStrength);
    gillMask = r.gill;
    plateMask = r.rib;
    edgeMask = r.edge;
    stemMask = r.stem;
    collarMask = r.collar;
    part = r.part;
    gillId = r.id;
    slot = r.slot;
    tier = r.tier;
    gillUV = r.gillUV;
    radius = r.capX;
    plateThickness = r.thickness;
    stria = r.stria;
    radialDir = r.radial.xz;
}
