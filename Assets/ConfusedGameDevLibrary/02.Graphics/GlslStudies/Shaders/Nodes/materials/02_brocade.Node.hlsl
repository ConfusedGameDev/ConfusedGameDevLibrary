// GLSL Studies: Shader Graph node for materials/02_brocade (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/02_brocade.glsl (MIT). See Third Party Notices.md.
// The cloth height field silkBrocade() and its diffuse colour silkBrocadeAlbedo() (converted from
// the upstream sRGB to linear). Left out: the fibre highlight helpers (silkBrocadeSheen / Lobes / Fibre),
// which need light and view vectors, and the spec field `sheen` that only they read.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/02_brocade.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_brocade_SilkBrocadeSpec GlslStudies_Brocade_Spec(
    float warps, float pickRatio, float satinEnds, float satinStep, float groundRelief, float bindDepth,
    float brocadePicks, float tieEvery, float tieStep, float tieDepth, float doubled, float helixAngle,
    float helixRelief, float turnIn, float pucker, float latticeAmp, float latticePeriod, float wander,
    float footprint, float motifOn, float3 groundColor, float3 weftColor, float3 goldColor, float3 flossColor)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    // Counts are taken as floats and rounded here.
    float n = clamp(floor(satinEnds + 0.5), 4.0, 12.0);
    float te = clamp(floor(tieEvery + 0.5), 2.0, 16.0);
    return make_gs_materials_brocade_SilkBrocadeSpec(
        clamp(warps, 48.0, 800.0), clamp(pickRatio, 0.6, 2.5), n, clamp(floor(satinStep + 0.5), 1.0, n - 1.0),
        clamp(groundRelief, 0.0, 0.3), clamp(bindDepth, 0.0, 1.0),
        clamp(floor(brocadePicks + 0.5), 1.0, 4.0), te, clamp(floor(tieStep + 0.5), 0.0, te - 1.0),
        clamp(tieDepth, 0.0, 1.0), clamp(doubled, 0.0, 0.6), clamp(helixAngle, 0.0, 1.1),
        clamp(helixRelief, 0.0, 0.15), clamp(turnIn, 0.5, 4.0), clamp(pucker, 0.0, 0.6),
        clamp(latticeAmp, 0.0, 0.8), clamp(latticePeriod, 1.5, 6.0), clamp(wander, 0.0, 1.0),
        max(footprint, 0.0), clamp(motifOn, 0.0, 1.0),
        saturate(groundColor), saturate(weftColor), saturate(goldColor), saturate(flossColor),
        1.0);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.brocade</sg:ProviderKey>
///     <sg:DisplayName>Silk Brocade</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Silk Brocade</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, brocade, silk, satin, weave, cloth, gold, textile, materials</sg:SearchTerms>
///     <sg:Tooltip>Satin-ground silk brocade with tied gold and floss weft floats in an ogival pomegranate design: thread-level height, masks and upstream albedo in linear colour (glsl-studies materials/02_brocade). U is the weft, V the warp; units are world units of uv * Scale. The four colours are sRGB values. Fibre sheen is not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "repeat"><sg:DisplayName>Repeat</sg:DisplayName><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "loft"><sg:DisplayName>Loft</sg:DisplayName><sg:Range>0, 0.002</sg:Range><sg:Default>0.00045</sg:Default></paramhints>
/// <paramhints name = "warps"><sg:DisplayName>Warps Per Repeat</sg:DisplayName><sg:Range>48, 800</sg:Range><sg:Default>240</sg:Default></paramhints>
/// <paramhints name = "pickRatio"><sg:DisplayName>Pick Ratio</sg:DisplayName><sg:Range>0.6, 2.5</sg:Range><sg:Default>1.25</sg:Default></paramhints>
/// <paramhints name = "satinEnds"><sg:DisplayName>Satin Ends</sg:DisplayName><sg:Range>4, 12</sg:Range><sg:Default>8</sg:Default></paramhints>
/// <paramhints name = "satinStep"><sg:DisplayName>Satin Step</sg:DisplayName><sg:Range>1, 11</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "groundRelief"><sg:DisplayName>Ground Relief</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.13</sg:Default></paramhints>
/// <paramhints name = "bindDepth"><sg:DisplayName>Bind Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "brocadePicks"><sg:DisplayName>Brocade Picks</sg:DisplayName><sg:Range>1, 4</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "tieEvery"><sg:DisplayName>Tie Every</sg:DisplayName><sg:Range>2, 16</sg:Range><sg:Default>6</sg:Default></paramhints>
/// <paramhints name = "tieStep"><sg:DisplayName>Tie Step</sg:DisplayName><sg:Range>0, 15</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "tieDepth"><sg:DisplayName>Tie Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "doubled"><sg:DisplayName>Doubled Groove</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "helixAngle"><sg:DisplayName>Helix Angle (rad)</sg:DisplayName><sg:Range>0, 1.1</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "helixRelief"><sg:DisplayName>Helix Relief</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "turnIn"><sg:DisplayName>Turn In</sg:DisplayName><sg:Range>0.5, 4</sg:Range><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "pucker"><sg:DisplayName>Pucker</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "latticeAmp"><sg:DisplayName>Lattice Sway</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "latticePeriod"><sg:DisplayName>Lattice Period</sg:DisplayName><sg:Range>1.5, 6</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "wander"><sg:DisplayName>Thread Wander</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "footprint"><sg:DisplayName>Pixel Footprint</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "motifOn"><sg:DisplayName>Motif</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "groundColor"><sg:DisplayName>Ground Colour (sRGB)</sg:DisplayName><sg:Default>0.30,0.018,0.035</sg:Default></paramhints>
/// <paramhints name = "weftColor"><sg:DisplayName>Weft Colour (sRGB)</sg:DisplayName><sg:Default>0.22,0.02,0.03</sg:Default></paramhints>
/// <paramhints name = "goldColor"><sg:DisplayName>Gold Colour (sRGB)</sg:DisplayName><sg:Default>0.78,0.56,0.26</sg:Default></paramhints>
/// <paramhints name = "flossColor"><sg:DisplayName>Floss Colour (sRGB)</sg:DisplayName><sg:Default>0.52,0.62,0.47</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo</sg:DisplayName></paramhints>
/// <paramhints name = "motifMask"><sg:DisplayName>Motif Mask</sg:DisplayName></paramhints>
/// <paramhints name = "goldMask"><sg:DisplayName>Gold Mask</sg:DisplayName></paramhints>
/// <paramhints name = "flossMask"><sg:DisplayName>Floss Mask</sg:DisplayName></paramhints>
/// <paramhints name = "weftMask"><sg:DisplayName>Weft Mask</sg:DisplayName></paramhints>
/// <paramhints name = "tieMask"><sg:DisplayName>Tie Mask</sg:DisplayName></paramhints>
/// <paramhints name = "thread"><sg:DisplayName>Thread Crown</sg:DisplayName></paramhints>
/// <paramhints name = "threadTangent"><sg:DisplayName>Thread Tangent</sg:DisplayName></paramhints>
/// <paramhints name = "motifDistance"><sg:DisplayName>Motif Distance</sg:DisplayName></paramhints>
/// <paramhints name = "region"><sg:DisplayName>Region</sg:DisplayName></paramhints>
/// <paramhints name = "topThread"><sg:DisplayName>Top Thread</sg:DisplayName></paramhints>
/// <paramhints name = "helix"><sg:DisplayName>Helix Phase</sg:DisplayName></paramhints>
/// <paramhints name = "filament"><sg:DisplayName>Filament</sg:DisplayName></paramhints>
/// <paramhints name = "threadIds"><sg:DisplayName>Thread IDs</sg:DisplayName></paramhints>
/// <paramhints name = "rowId"><sg:DisplayName>Row ID</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Brocade(
    float2 uv, float scale, float seed, float repeat, float loft,
    float warps, float pickRatio, float satinEnds, float satinStep, float groundRelief, float bindDepth,
    float brocadePicks, float tieEvery, float tieStep, float tieDepth, float doubled, float helixAngle,
    float helixRelief, float turnIn, float pucker, float latticeAmp, float latticePeriod, float wander,
    float footprint, float motifOn, float3 groundColor, float3 weftColor, float3 goldColor, float3 flossColor,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float3 albedo, out float motifMask, out float goldMask,
    out float flossMask, out float weftMask, out float tieMask, out float thread, out float2 threadTangent,
    out float motifDistance, out float region, out float topThread, out float helix, out float filament,
    out float2 threadIds, out float rowId)
{
    gs_materials_brocade_SilkBrocadeSpec s = GlslStudies_Brocade_Spec(warps, pickRatio, satinEnds, satinStep,
        groundRelief, bindDepth, brocadePicks, tieEvery, tieStep, tieDepth, doubled, helixAngle, helixRelief, turnIn,
        pucker, latticeAmp, latticePeriod, wander, footprint, motifOn, groundColor, weftColor, goldColor, flossColor);
    float rep = max(repeat, 1e-3);
    float lo = max(loft, 0.0);
    float2 p = uv * scale + GlslStudies_SeedOffset(seed);
    float e = max(normalStep, 1e-7);

    gs_materials_brocade_Brocade b = gs_materials_brocade_silkBrocade(p, rep, lo, s);
    float hx = gs_materials_brocade_silkBrocade(p + float2(e, 0), rep, lo, s).h;
    float hy = gs_materials_brocade_silkBrocade(p + float2(0, e), rep, lo, s).h;

    height = b.h;
    normalTS = GlslStudies_NormalFromHeights(b.h, hx, hy, e, normalStrength);
    albedo = GlslStudies_SRGBToLinear(gs_materials_brocade_silkBrocadeAlbedo(b, s));
    motifMask = b.motif;
    goldMask = b.gold;
    flossMask = b.floss;
    weftMask = b.weft;
    tieMask = b.tie;
    thread = b.thread;
    threadTangent = b.tangent;
    motifDistance = b.sdf;
    region = b.region;
    topThread = b.top;
    helix = b.helix;
    filament = b.filament;
    threadIds = b.ids;
    rowId = b.row;
}
