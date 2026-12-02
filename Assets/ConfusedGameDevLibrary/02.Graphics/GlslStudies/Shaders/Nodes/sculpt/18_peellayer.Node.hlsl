// GLSL Studies: Shader Graph node for sculpt/18_peellayer (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/18_peellayer.glsl (MIT). See Third Party Notices.md.
// The study coats a caller-supplied solid with a failing two-coat paint film. The node hosts it on a
// flat slab: base distance 0 on the plane float3(uv * Scale, Slice), Height = -(returned distance).
// The returned distance is a slope-bounded field, so Height is a conservative (slightly flattened)
// version of the true coat steps. Blisters live in 3D cells 3 x Blister Size wide, so Slice defaults to
// the middle of a cell (0.045); Exposure defaults to 0.5 so the default Amount shows failure.
// Left out: the exposure-gradient argument (taken as 0, so feed a slowly varying Exposure mask) and
// peelLayerStain (run-off streaks, three more field evaluations).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/18_peellayer.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_peellayer_PeelLayerSpec GlslStudies_Peellayer_Spec(
    float primer, float topcoat, float fieldScale, float amount, float band, float exposureWeight,
    float curl, float curlWidth, float crack, float crackScale, float blister, float blisterSize, float burst,
    float pit, float creep, float seed)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    float pr = clamp(primer, 0.0, 0.01);
    float tc = clamp(topcoat, 0.0, 0.01);
    float cu = clamp(curl, 0.0, 2.0 * (pr + tc));
    return make_gs_sculpt_peellayer_PeelLayerSpec(
        pr, tc, max(fieldScale, 1e-3), clamp(amount, 0.0, 1.0), clamp(band, 0.0, 1.0),
        clamp(exposureWeight, 0.0, 1.0),
        cu, max(curlWidth, max(cu / 0.3, 1e-3)),            // upstream: keep curl / curlWidth <= 0.3
        max(crack, 0.0), max(crackScale, 1e-3), clamp(blister, 0.0, 1.0), max(blisterSize, 1e-3),
        clamp(burst, 0.0, 1.0), max(pit, 0.0), max(creep, 0.0), seed);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.peellayer</sg:ProviderKey>
///     <sg:DisplayName>Peeling Paint</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Peeling Paint</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, peel, paint, flake, rust, primer, blister, craquelure, corrosion, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Two-coat paint failing over rusting steel on a flat slab: flaked fronts, curled edges, craquelure, blisters and pitted rust, with coat and rust masks; run-off stains are not included (glsl-studies sculpt/18_peellayer). Units are uv * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice</sg:DisplayName><sg:Default>0.045</sg:Default></paramhints>
/// <paramhints name = "exposure"><sg:DisplayName>Exposure Mask</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "primer"><sg:DisplayName>Primer Thickness</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "topcoat"><sg:DisplayName>Topcoat Thickness</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.003</sg:Default></paramhints>
/// <paramhints name = "fieldScale"><sg:DisplayName>Flake Frequency</sg:DisplayName><sg:Range>0.5, 8</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "amount"><sg:DisplayName>Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "band"><sg:DisplayName>Primer Band</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "exposureWeight"><sg:DisplayName>Exposure Weight</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "curl"><sg:DisplayName>Curl</sg:DisplayName><sg:Range>0, 0.04</sg:Range><sg:Default>0.006</sg:Default></paramhints>
/// <paramhints name = "curlWidth"><sg:DisplayName>Curl Width</sg:DisplayName><sg:Range>0.005, 0.2</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "crack"><sg:DisplayName>Craquelure Zone</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "crackScale"><sg:DisplayName>Craquelure Cell</sg:DisplayName><sg:Range>0.005, 0.1</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "blister"><sg:DisplayName>Blister Density</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "blisterSize"><sg:DisplayName>Blister Size</sg:DisplayName><sg:Range>0.005, 0.1</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "burst"><sg:DisplayName>Burst Share</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "pit"><sg:DisplayName>Rust Relief</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.003</sg:Default></paramhints>
/// <paramhints name = "creep"><sg:DisplayName>Rust Creep</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "coat"><sg:DisplayName>Coat (0 Rust, 1 Primer, 2 Topcoat)</sg:DisplayName></paramhints>
/// <paramhints name = "edgeDistance"><sg:DisplayName>Edge Distance</sg:DisplayName></paramhints>
/// <paramhints name = "crackMask"><sg:DisplayName>Crack Mask</sg:DisplayName></paramhints>
/// <paramhints name = "blisterMask"><sg:DisplayName>Blister Mask</sg:DisplayName></paramhints>
/// <paramhints name = "creepMask"><sg:DisplayName>Creep Mask</sg:DisplayName></paramhints>
/// <paramhints name = "lift"><sg:DisplayName>Film Lift</sg:DisplayName></paramhints>
/// <paramhints name = "rustMask"><sg:DisplayName>Rust Mask</sg:DisplayName></paramhints>
/// <paramhints name = "pitMask"><sg:DisplayName>Pit Mask</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Peellayer(
    float2 uv, float scale, float seed, float slice, float exposure,
    float primer, float topcoat, float fieldScale, float amount, float band, float exposureWeight,
    float curl, float curlWidth, float crack, float crackScale, float blister, float blisterSize, float burst,
    float pit, float creep, float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float coat, out float edgeDistance, out float crackMask,
    out float blisterMask, out float creepMask, out float lift, out float rustMask, out float pitMask)
{
    gs_sculpt_peellayer_PeelLayerSpec s = GlslStudies_Peellayer_Spec(primer, topcoat, fieldScale, amount, band,
        exposureWeight, curl, curlWidth, crack, crackScale, blister, blisterSize, burst, pit, creep, seed);
    float3 p = float3(uv * scale, slice);
    float ex = saturate(exposure);
    float e = max(normalStep, 1e-6);

    // Flat slab: the bare object's distance is 0 on the plane; the film and the rust relief sit on it.
    gs_sculpt_peellayer_PeelLayer r = gs_sculpt_peellayer_peelLayer(0.0, p, ex, s);
    float h = -r.d;
    float hx = -gs_sculpt_peellayer_peelLayer(0.0, p + float3(e, 0, 0), ex, s).d;
    float hy = -gs_sculpt_peellayer_peelLayer(0.0, p + float3(0, e, 0), ex, s).d;

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    coat = r.coat;
    edgeDistance = r.edge;
    crackMask = r.crack;
    blisterMask = r.blister;
    creepMask = r.creep;
    lift = r.lift;
    rustMask = r.rust;
    pitMask = r.pit;
}
