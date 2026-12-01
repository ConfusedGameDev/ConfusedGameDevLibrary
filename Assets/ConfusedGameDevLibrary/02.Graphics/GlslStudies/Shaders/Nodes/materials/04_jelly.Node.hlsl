// GLSL Studies: Shader Graph node for materials/04_jelly (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/04_jelly.glsl (MIT). See Third Party Notices.md.
// The study is a solid (signed distance of an unmoulded gelatin on a plate), so the node views it
// from straight above: uv maps to the object (x, z) plane, centred, and one upstream gelatinHit()
// trace along -y finds the surface. Height is the hit height above the plate (0 where the ray
// misses), the normal is upstream gelatinNormal() at the hit, the masks are gelatinMould() there, and
// Transmittance is upstream Beer-Lambert gelatinBeer() over the vertical gel thickness (= height).
// Left out: everything that needs a view or light ray through the gel (gelatinTrace, gelatinLight,
// gelatinGlow, Fresnel / refraction), and the spec fields only those read (ior, phaseG).
// Cost: 48 distance evaluations for the trace + 4 for the normal + 1 for the masks.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/04_jelly.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_jelly_GelatinSpec GlslStudies_Jelly_Spec(
    float shoulder, float tierSplit, float taper, float crown, float dimple, float fluteDepth, float fluteFillet,
    float lean, float wobble, float baseFillet, float filmReach, float filmThick, float3 absorb, float scatter)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    gs_materials_jelly_GelatinSpec d = gs_materials_jelly_gelatinSpec();
    return make_gs_materials_jelly_GelatinSpec(
        clamp(shoulder, 0.0, 0.45), clamp(tierSplit, 0.2, 0.9), clamp(taper, 0.0, 0.4), clamp(crown, 0.0, 0.3),
        clamp(dimple, 0.0, 0.06), clamp(fluteDepth, 0.0, 0.2), clamp(fluteFillet, 0.0, 1.0),
        clamp(lean, -0.1, 0.1), clamp(wobble, -0.05, 0.05),
        clamp(baseFillet, 0.0, 0.05), clamp(filmReach, 0.0, 0.1), clamp(filmThick, 0.0, 0.01),
        d.ior, max(absorb, 0.0), clamp(scatter, 0.0, 6.0), d.phaseG);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.jelly</sg:ProviderKey>
///     <sg:DisplayName>Jelly Mould</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Jelly Mould</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, jelly, gelatin, mould, flutes, slump, dessert, materials</sg:SearchTerms>
///     <sg:Tooltip>Unmoulded fluted gelatin seen from straight above (fixed top-down view): height above the plate, normal, flute / crease / wet film masks and Beer-Lambert transmittance over the gel thickness (glsl-studies materials/04_jelly). The jelly is centred in uv; units are world units of uv * Scale (upstream reads 1 unit = 10 cm). Refraction, caustics and interior glow are not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1.3</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Base Radius</sg:DisplayName><sg:Range>0.1, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "bodyHeight"><sg:DisplayName>Body Height</sg:DisplayName><sg:Range>0.1, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "edgeRadius"><sg:DisplayName>Edge Radius</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "flutes"><sg:DisplayName>Flutes</sg:DisplayName><sg:Range>0, 24</sg:Range><sg:Default>12</sg:Default></paramhints>
/// <paramhints name = "slump"><sg:DisplayName>Slump</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "shoulder"><sg:DisplayName>Shoulder</sg:DisplayName><sg:Range>0, 0.45</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "tierSplit"><sg:DisplayName>Tier Split</sg:DisplayName><sg:Range>0.2, 0.9</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "taper"><sg:DisplayName>Taper</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "crown"><sg:DisplayName>Crown</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.16</sg:Default></paramhints>
/// <paramhints name = "dimple"><sg:DisplayName>Dimple</sg:DisplayName><sg:Range>0, 0.06</sg:Range><sg:Default>0.022</sg:Default></paramhints>
/// <paramhints name = "fluteDepth"><sg:DisplayName>Flute Depth</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "fluteFillet"><sg:DisplayName>Flute Fillet</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "lean"><sg:DisplayName>Lean</sg:DisplayName><sg:Range>-0.1, 0.1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "wobble"><sg:DisplayName>Wobble</sg:DisplayName><sg:Range>-0.05, 0.05</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "baseFillet"><sg:DisplayName>Base Fillet</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.025</sg:Default></paramhints>
/// <paramhints name = "filmReach"><sg:DisplayName>Film Reach</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "filmThick"><sg:DisplayName>Film Thickness</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.005</sg:Default></paramhints>
/// <paramhints name = "absorb"><sg:DisplayName>Absorption (linear RGB)</sg:DisplayName><sg:Default>0.25,4.5,7</sg:Default></paramhints>
/// <paramhints name = "scatter"><sg:DisplayName>Scatter</sg:DisplayName><sg:Range>0, 6</sg:Range><sg:Default>1.2</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "coverage"><sg:DisplayName>Coverage</sg:DisplayName></paramhints>
/// <paramhints name = "transmittance"><sg:DisplayName>Transmittance</sg:DisplayName></paramhints>
/// <paramhints name = "flute"><sg:DisplayName>Flute Lobe</sg:DisplayName></paramhints>
/// <paramhints name = "crease"><sg:DisplayName>Crease Mask</sg:DisplayName></paramhints>
/// <paramhints name = "film"><sg:DisplayName>Wet Film Mask</sg:DisplayName></paramhints>
/// <paramhints name = "tier"><sg:DisplayName>Tier</sg:DisplayName></paramhints>
/// <paramhints name = "heightFraction"><sg:DisplayName>Height Fraction</sg:DisplayName></paramhints>
/// <paramhints name = "depthHint"><sg:DisplayName>Radial Depth</sg:DisplayName></paramhints>
/// <paramhints name = "strain"><sg:DisplayName>Slump Strain</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Jelly(
    float2 uv, float scale, float radius, float bodyHeight, float edgeRadius, float flutes, float slump,
    float shoulder, float tierSplit, float taper, float crown, float dimple, float fluteDepth, float fluteFillet,
    float lean, float wobble, float baseFillet, float filmReach, float filmThick, float3 absorb, float scatter,
    float normalStrength,
    out float height, out float3 normalTS, out float coverage, out float3 transmittance, out float flute,
    out float crease, out float film, out float tier, out float heightFraction, out float depthHint, out float strain)
{
    gs_materials_jelly_GelatinSpec s = GlslStudies_Jelly_Spec(shoulder, tierSplit, taper, crown, dimple, fluteDepth,
        fluteFillet, lean, wobble, baseFillet, filmReach, filmThick, absorb, scatter);
    float3 shape = float3(clamp(radius, 0.1, 1.0), clamp(bodyHeight, 0.1, 1.0), clamp(edgeRadius, 0.0, 0.1));
    float fl = clamp(flutes, 0.0, 24.0);
    float sl = clamp(slump, 0.0, 0.3);

    // Fixed top-down view: start just above the mould height, look along -y.
    float2 q = (uv - 0.5) * scale;
    float y0 = shape.y + 0.05;
    float3 ro = float3(q.x, y0, q.y);
    float3 rd = float3(0.0, -1.0, 0.0);
    float pen;
    float t = gs_materials_jelly_gelatinHit(ro, rd, y0, shape, fl, sl, s, pen);
    bool hit = t >= 0.0;
    float3 P = hit ? ro + rd * t : float3(q.x, 0.0, q.y);
    float h = max(P.y, 0.0);

    gs_materials_jelly_Gelatin g = gs_materials_jelly_gelatinMould(P, shape, fl, sl, s);
    // Object frame (x, y up, z) -> tangent space (U = x, V = z, normal = y).
    float3 n = hit ? gs_materials_jelly_gelatinNormal(P, shape, fl, sl, s) : float3(0.0, 1.0, 0.0);

    height = h;
    normalTS = normalize(float3(n.x * normalStrength, n.z * normalStrength, max(n.y, 1e-3)));
    coverage = hit ? 1.0 : 0.0;
    transmittance = gs_materials_jelly_gelatinBeer(h, s);
    flute = g.flute;
    crease = g.crease;
    film = g.film;
    tier = g.tier;
    heightFraction = g.height;
    depthHint = g.depthHint;
    strain = g.strain;
}
