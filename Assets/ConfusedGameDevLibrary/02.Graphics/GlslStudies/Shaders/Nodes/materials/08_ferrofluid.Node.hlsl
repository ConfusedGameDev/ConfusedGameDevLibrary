// GLSL Studies: Shader Graph node for materials/08_ferrofluid (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/08_ferrofluid.glsl (MIT). See Third Party Notices.md.
// The pool surface as a height field: ferrofluidPeaks(vec2, pitch, field, spec), i.e. the surface height at a
// horizontal position with the field-line lean solved by upstream's 3 fixed-point steps. The magnet axis sits
// at the centre of the tile: p = (uv - 0.5) * scale. Not exposed: the conservative distance (ferrofluidDist)
// for raymarching the true leaning cones (overhangs are not representable in a height field), the dish and
// any shading. Heavy: the radial field table (48 knots) is built per pixel.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/08_ferrofluid.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_ferrofluid_FerrofluidSpec GlslStudies_Ferrofluid_Spec(
    float pitch, float field, float drive, float amp, float ampSat, float sharp, float tipRound, float onset,
    float tangent, float lean, float leanMax, float swirl, float warp, float warpScale, float crowd, float bulge,
    float level, float poolRadius, float contact, float magnetRadius, float magnetThick, float magnetDepth,
    float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    float pitchC = clamp(pitch, 0.05, 0.5);
    return make_gs_materials_ferrofluid_FerrofluidSpec(
        pitchC, clamp(field, 0.0, 2.0), clamp(drive, 0.0, 3.0), clamp(amp, 0.0, 2.0), clamp(ampSat, 0.0, 2.0),
        clamp(sharp, 0.25, 4.0), clamp(tipRound, 0.04, 0.3), clamp(onset, 0.0, 1.0), clamp(tangent, 0.0, 1.0),
        clamp(lean, 0.0, 2.0), clamp(leanMax, 0.0, 0.8), clamp(swirl, 0.0, 1.0), clamp(warp, 0.0, 0.4),
        clamp(warpScale, 1.5, 10.0), clamp(crowd, 0.0, 0.3), clamp(bulge, 0.0, 0.08),
        level, max(poolRadius, 2.0 * pitchC + 1e-3), clamp(contact, 0.0, 90.0),
        clamp(magnetRadius, 0.05, 4.0), clamp(magnetThick, 0.01, 2.0), clamp(magnetDepth, 0.03, 1.0), seed);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.ferrofluid</sg:ProviderKey>
///     <sg:DisplayName>Ferrofluid Peaks</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Ferrofluid Peaks</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, ferrofluid, rosensweig, magnetic, spikes, peaks, hexagonal, materials</sg:SearchTerms>
///     <sg:Tooltip>Rosensweig instability of a ferrofluid pool over a disc magnet as a height field: hexagonal peak lattice, magnetic mound and wall meniscus (glsl-studies materials/08_ferrofluid). Magnet axis at the tile centre, p = (uv - 0.5) * Scale in world units (1 unit = 50 mm); the raymarch distance and shading are not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "pitch"><sg:DisplayName>Pitch</sg:DisplayName><sg:Range>0.05, 0.5</sg:Range><sg:Default>0.182</sg:Default></paramhints>
/// <paramhints name = "field"><sg:DisplayName>Field</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "drive"><sg:DisplayName>Drive</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "amp"><sg:DisplayName>Amplitude</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1.5</sg:Default></paramhints>
/// <paramhints name = "ampSat"><sg:DisplayName>Amplitude Saturation</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "sharp"><sg:DisplayName>Sharpness</sg:DisplayName><sg:Range>0.25, 4</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "tipRound"><sg:DisplayName>Tip Rounding</sg:DisplayName><sg:Range>0.04, 0.3</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "onset"><sg:DisplayName>Onset Smoothing</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "tangent"><sg:DisplayName>Tangential Drive</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "lean"><sg:DisplayName>Lean</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "leanMax"><sg:DisplayName>Lean Max</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "swirl"><sg:DisplayName>Swirl (rad)</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "warp"><sg:DisplayName>Warp</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "warpScale"><sg:DisplayName>Warp Scale</sg:DisplayName><sg:Range>1.5, 10</sg:Range><sg:Default>4</sg:Default></paramhints>
/// <paramhints name = "crowd"><sg:DisplayName>Crowding</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "bulge"><sg:DisplayName>Bulge</sg:DisplayName><sg:Range>0, 0.08</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "level"><sg:DisplayName>Pool Level</sg:DisplayName><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "poolRadius"><sg:DisplayName>Pool Radius</sg:DisplayName><sg:Range>0.2, 4</sg:Range><sg:Default>0.78</sg:Default></paramhints>
/// <paramhints name = "contact"><sg:DisplayName>Contact Angle (deg)</sg:DisplayName><sg:Range>0, 90</sg:Range><sg:Default>35</sg:Default></paramhints>
/// <paramhints name = "magnetRadius"><sg:DisplayName>Magnet Radius</sg:DisplayName><sg:Range>0.05, 4</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "magnetThick"><sg:DisplayName>Magnet Thickness</sg:DisplayName><sg:Range>0.01, 2</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "magnetDepth"><sg:DisplayName>Magnet Depth</sg:DisplayName><sg:Range>0.03, 1</sg:Range><sg:Default>0.095</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "rise"><sg:DisplayName>Rise</sg:DisplayName></paramhints>
/// <paramhints name = "tipMask"><sg:DisplayName>Tip Mask</sg:DisplayName></paramhints>
/// <paramhints name = "ampMask"><sg:DisplayName>Amplitude Mask</sg:DisplayName></paramhints>
/// <paramhints name = "fieldStrength"><sg:DisplayName>Field Strength</sg:DisplayName></paramhints>
/// <paramhints name = "supercritical"><sg:DisplayName>H / Hc</sg:DisplayName></paramhints>
/// <paramhints name = "leanTan"><sg:DisplayName>Lean</sg:DisplayName></paramhints>
/// <paramhints name = "meniscusMask"><sg:DisplayName>Meniscus Mask</sg:DisplayName></paramhints>
/// <paramhints name = "peakId"><sg:DisplayName>Peak ID</sg:DisplayName></paramhints>
/// <paramhints name = "lattice"><sg:DisplayName>Lattice</sg:DisplayName></paramhints>
/// <paramhints name = "fieldDir"><sg:DisplayName>Field Direction</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Ferrofluid(
    float2 uv, float scale, float seed,
    float pitch, float field, float drive, float amp, float ampSat, float sharp, float tipRound, float onset,
    float tangent, float lean, float leanMax, float swirl, float warp, float warpScale, float crowd, float bulge,
    float level, float poolRadius, float contact, float magnetRadius, float magnetThick, float magnetDepth,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float rise, out float tipMask, out float ampMask,
    out float fieldStrength, out float supercritical, out float leanTan, out float meniscusMask,
    out float peakId, out float2 lattice, out float3 fieldDir)
{
    gs_materials_ferrofluid_FerrofluidSpec s = GlslStudies_Ferrofluid_Spec(pitch, field, drive, amp, ampSat, sharp,
        tipRound, onset, tangent, lean, leanMax, swirl, warp, warpScale, crowd, bulge, level, poolRadius, contact,
        magnetRadius, magnetThick, magnetDepth, seed);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    // Build the per-pixel radial table once, as upstream hosts do; the evaluations below reuse it.
    gs_materials_ferrofluid_ferrofluid_prepare(s);
    gs_materials_ferrofluid_FerroPeaks r = gs_materials_ferrofluid_ferrofluidPeaks(p, s.pitch, s.field, s);
    float hx = gs_materials_ferrofluid_ferrofluidPeaks(p + float2(e, 0), s.pitch, s.field, s).h;
    float hy = gs_materials_ferrofluid_ferrofluidPeaks(p + float2(0, e), s.pitch, s.field, s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    rise = r.rise;
    tipMask = r.tip;
    ampMask = r.amp;
    fieldStrength = r.field;
    supercritical = r.hc;
    leanTan = r.lean;
    meniscusMask = r.meniscus;
    peakId = r.id;
    lattice = r.lattice;
    fieldDir = r.fieldDir;
}
