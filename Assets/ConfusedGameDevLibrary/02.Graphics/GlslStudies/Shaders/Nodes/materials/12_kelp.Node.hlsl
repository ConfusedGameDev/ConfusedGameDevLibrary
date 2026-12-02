// GLSL Studies: Shader Graph node for materials/12_kelp (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/12_kelp.glsl (MIT). See Third Party Notices.md.
// Plan view of the bladderwrack frond. kelpRibbon(p, span, ruffle, tear, spec) is a 3D distance field;
// the node evaluates it on the horizontal section y = slice (lib frame, 0 = mid-plane of the lamina)
// with x across along U and z (growth) along V, centred on the tile: p.xz = (uv - 0.5) * scale.
// Height is upstream's solid thickness `body` (sheet, bladder dome, receptacle) inside the planform
// and 0 outside: the relief of a frond resting flat, seen from above. The planform mask is rebuilt
// from the result fields (inside the band: edge < 1; not inside a tear / hole / fray cut: tear < 1).
// Left out: the margin lift (ruffle, cup, torn-edge curl) and warts, which only move the 3D surface
// (they still act on Section Distance), the hollow bladder cavity, support lift (lift0/1 stay 0) and
// the raymarched solid. Albedo and Transmittance are upstream's kelpTissueAlbedo / kelpTransmittance
// (top-down ray). Bladder / receptacle sizes stay at upstream defaults.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/12_kelp.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_kelp_KelpSpec GlslStudies_Kelp_Spec(
    float mmPerUnit, float forks, float forkAngle, float bendBack, float sweep, float jitter, float stipe,
    float midribWidth, float midribMM, float laminaMM, float marginMM, float wrinkleMM, float bladders,
    float receptacles, float tearDepth, float holes, float fray, float seed)
{
    // Start from the upstream defaults and overwrite the exposed fields, clamped to the documented ranges
    // (Shader Graph does not enforce slider ranges in code).
    gs_materials_kelp_KelpSpec s = gs_materials_kelp_kelpSpec();
    s.mmPerUnit = clamp(mmPerUnit, 10.0, 1000.0);
    s.forks = (int)clamp(floor(forks + 0.5), 0.0, 3.0);
    s.forkAngle = clamp(forkAngle, 0.0, 1.2);
    s.bendBack = clamp(bendBack, 0.0, 1.2);
    s.sweep = clamp(sweep, -1.0, 1.0);
    s.jitter = clamp(jitter, 0.0, 1.0);
    s.stipe = clamp(stipe, 0.0, 0.9);
    s.midribWidth = clamp(midribWidth, 0.05, 0.4);
    s.laminaMM = clamp(laminaMM, 0.05, 1.5);
    s.midribMM = clamp(midribMM, s.laminaMM, 3.0);
    s.marginMM = clamp(marginMM, 0.05, s.laminaMM);
    s.wrinkleMM = clamp(wrinkleMM, 0.0, 0.1);
    s.bladders = clamp(bladders, 0.0, 1.0);
    s.receptacles = clamp(receptacles, 0.0, 1.0);
    s.tearDepth = clamp(tearDepth, 0.0, 1.0);
    s.holes = clamp(holes, 0.0, 2.0);
    s.fray = clamp(fray, 0.0, 1.5);
    s.seed = seed;
    return s;
}

// 1 inside the frond planform: inside a band (edge = q < 1) and not inside a tear / hole / fray cut
// (upstream's tear proximity reaches exactly 1 only inside a cut).
float GlslStudies_Kelp_Mask(gs_materials_kelp_KelpRibbon k)
{
    return (k.edge < 1.0 && k.tear < 1.0) ? 1.0 : 0.0;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.kelp</sg:ProviderKey>
///     <sg:DisplayName>Kelp Frond</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Kelp Frond</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, kelp, seaweed, bladderwrack, fucus, frond, algae, materials</sg:SearchTerms>
///     <sg:Tooltip>Bladderwrack frond in plan: forked strap blades, raised midrib, paired air bladders, receptacles, tears and holes, with tissue albedo and top-down transmittance (glsl-studies materials/12_kelp). Frond centred on the tile, p = (uv - 0.5) * Scale, 1 unit = MM Per Unit mm. Height is the solid thickness of the resting frond inside its outline; margin ruffle / curl lift and the raymarched solid are not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2.2</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice Height</sg:DisplayName><sg:Range>-0.05, 0.05</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "halfWidth"><sg:DisplayName>Blade Half Width</sg:DisplayName><sg:Range>0.01, 0.5</sg:Range><sg:Default>0.065</sg:Default></paramhints>
/// <paramhints name = "halfLength"><sg:DisplayName>Frond Half Length</sg:DisplayName><sg:Range>0.1, 4</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "ruffle"><sg:DisplayName>Ruffle (Section Distance only)</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "tear"><sg:DisplayName>Tear</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "mmPerUnit"><sg:DisplayName>MM Per Unit</sg:DisplayName><sg:Range>10, 1000</sg:Range><sg:Default>100</sg:Default></paramhints>
/// <paramhints name = "forks"><sg:DisplayName>Forks</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "forkAngle"><sg:DisplayName>Fork Angle (rad)</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "bendBack"><sg:DisplayName>Bend Back</sg:DisplayName><sg:Range>0, 1.2</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "sweep"><sg:DisplayName>Sweep</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Jitter</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "stipe"><sg:DisplayName>Stipe</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "midribWidth"><sg:DisplayName>Midrib Width</sg:DisplayName><sg:Range>0.05, 0.4</sg:Range><sg:Default>0.16</sg:Default></paramhints>
/// <paramhints name = "midribMM"><sg:DisplayName>Midrib Thickness (mm)</sg:DisplayName><sg:Range>0.05, 3</sg:Range><sg:Default>1.3</sg:Default></paramhints>
/// <paramhints name = "laminaMM"><sg:DisplayName>Lamina Thickness (mm)</sg:DisplayName><sg:Range>0.05, 1.5</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "marginMM"><sg:DisplayName>Margin Thickness (mm)</sg:DisplayName><sg:Range>0.05, 1.5</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "wrinkleMM"><sg:DisplayName>Wrinkle (mm)</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.015</sg:Default></paramhints>
/// <paramhints name = "bladders"><sg:DisplayName>Bladders</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.85</sg:Default></paramhints>
/// <paramhints name = "receptacles"><sg:DisplayName>Receptacles</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "tearDepth"><sg:DisplayName>Tear Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.85</sg:Default></paramhints>
/// <paramhints name = "holes"><sg:DisplayName>Holes</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "fray"><sg:DisplayName>Fray</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.001</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo</sg:DisplayName></paramhints>
/// <paramhints name = "transmittance"><sg:DisplayName>Transmittance</sg:DisplayName></paramhints>
/// <paramhints name = "frondMask"><sg:DisplayName>Frond Mask</sg:DisplayName></paramhints>
/// <paramhints name = "distance"><sg:DisplayName>Section Distance</sg:DisplayName></paramhints>
/// <paramhints name = "tissueThickness"><sg:DisplayName>Tissue Thickness</sg:DisplayName></paramhints>
/// <paramhints name = "midribMask"><sg:DisplayName>Midrib Mask</sg:DisplayName></paramhints>
/// <paramhints name = "marginMask"><sg:DisplayName>Margin Mask</sg:DisplayName></paramhints>
/// <paramhints name = "bladderMask"><sg:DisplayName>Bladder Mask</sg:DisplayName></paramhints>
/// <paramhints name = "receptacleMask"><sg:DisplayName>Receptacle Mask</sg:DisplayName></paramhints>
/// <paramhints name = "tearMask"><sg:DisplayName>Tear Mask</sg:DisplayName></paramhints>
/// <paramhints name = "poreMask"><sg:DisplayName>Pore Mask</sg:DisplayName></paramhints>
/// <paramhints name = "across"><sg:DisplayName>Midrib To Margin</sg:DisplayName></paramhints>
/// <paramhints name = "bladderRim"><sg:DisplayName>Bladder Rim</sg:DisplayName></paramhints>
/// <paramhints name = "level"><sg:DisplayName>Fork Level</sg:DisplayName></paramhints>
/// <paramhints name = "frondUV"><sg:DisplayName>Frond UV</sg:DisplayName></paramhints>
/// <paramhints name = "growthTangent"><sg:DisplayName>Growth Tangent</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Kelp(
    float2 uv, float scale, float seed, float slice, float halfWidth, float halfLength, float ruffle, float tear,
    float mmPerUnit, float forks, float forkAngle, float bendBack, float sweep, float jitter, float stipe,
    float midribWidth, float midribMM, float laminaMM, float marginMM, float wrinkleMM, float bladders,
    float receptacles, float tearDepth, float holes, float fray,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float3 albedo, out float3 transmittance, out float frondMask,
    out float distance, out float tissueThickness, out float midribMask, out float marginMask,
    out float bladderMask, out float receptacleMask, out float tearMask, out float poreMask, out float across,
    out float bladderRim, out float level, out float2 frondUV, out float2 growthTangent)
{
    gs_materials_kelp_KelpSpec s = GlslStudies_Kelp_Spec(mmPerUnit, forks, forkAngle, bendBack, sweep, jitter,
        stipe, midribWidth, midribMM, laminaMM, marginMM, wrinkleMM, bladders, receptacles, tearDepth, holes, fray,
        seed);
    float2 span = float2(clamp(halfWidth, 0.01, 0.5), clamp(halfLength, 0.1, 4.0));
    float ruf = clamp(ruffle, 0.0, 1.0);
    float tr = clamp(tear, 0.0, 1.0);
    float y = clamp(slice, -0.05, 0.05);
    float2 q = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-6);

    gs_materials_kelp_KelpRibbon k = gs_materials_kelp_kelpRibbon(float3(q.x, y, q.y), span, ruf, tr, s);
    gs_materials_kelp_KelpRibbon kx = gs_materials_kelp_kelpRibbon(float3(q.x + e, y, q.y), span, ruf, tr, s);
    gs_materials_kelp_KelpRibbon ky = gs_materials_kelp_kelpRibbon(float3(q.x, y, q.y + e), span, ruf, tr, s);
    float m = GlslStudies_Kelp_Mask(k);
    float h = k.body * m;
    float hx = kx.body * GlslStudies_Kelp_Mask(kx);
    float hy = ky.body * GlslStudies_Kelp_Mask(ky);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    albedo = GlslStudies_SRGBToLinear(gs_materials_kelp_kelpTissueAlbedo(k, s));
    transmittance = gs_materials_kelp_kelpTransmittance(k, float3(0, 1, 0), float3(0, -1, 0), s);
    frondMask = m;
    distance = k.d;
    tissueThickness = k.thick;
    midribMask = k.midrib;
    marginMask = k.margin;
    bladderMask = k.bladder;
    receptacleMask = k.receptacle;
    tearMask = k.tear;
    poreMask = k.pore;
    across = k.edge;
    bladderRim = k.bladderRim;
    level = k.level;
    frondUV = k.uv;
    growthTangent = k.tangent.xz;
}
