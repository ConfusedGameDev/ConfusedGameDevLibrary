// GLSL Studies: Shader Graph node for sculpt/03_crater (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/03_crater.glsl (MIT). See Third Party Notices.md.
// The crater field (craterField): power-law scatter of craters over octaves of halving cells with
// the upstream overwrite rule. Left out: the single-crater entry point crater() and craterStamp().
// Cost: three field evaluations per pixel (height + finite-difference normal), up to 6 octaves each.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/03_crater.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_crater_CraterFieldSpec GlslStudies_Crater_Spec(
    float cell, float octaves, float density, float sfd, float radiusMin, float radiusMax,
    float depth, float complexDepth, float transition, float rim, float floorFrac, float peak, float terraces,
    float scallop, float ejecta, float hummock, float rays, float infill)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    // radius.y <= 0.34 keeps every crater inside the 3x3 cell neighbourhood the field searches.
    float rMax = clamp(radiusMax, 0.02, 0.34);
    float rMin = clamp(radiusMin, 0.01, rMax);
    gs_sculpt_crater_CraterSpec c = make_gs_sculpt_crater_CraterSpec(
        clamp(depth, 0.0, 0.5), clamp(complexDepth, 0.0, 0.4), max(transition, 1e-3), clamp(rim, 0.0, 0.2),
        clamp(floorFrac, 0.0, 0.9), clamp(peak, 0.0, 1.0), clamp(terraces, 0.0, 5.0),
        clamp(scallop, 0.0, 0.15), clamp(ejecta, 1.2, 3.0), clamp(hummock, 0.0, 0.6), clamp(rays, 0.0, 1.0),
        clamp(infill, 0.0, 1.0));
    return make_gs_sculpt_crater_CraterFieldSpec(
        max(cell, 1e-3), (int)clamp(round(octaves), 0.0, 6.0), clamp(density, 0.0, 1.0), clamp(sfd, 1.0, 4.0),
        float2(rMin, rMax), c);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.crater</sg:ProviderKey>
///     <sg:DisplayName>Crater Field</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Crater Field</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, crater, impact, moon, lunar, ejecta, regolith, height, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Impact crater field: simple bowls to terraced complex craters with rims, ejecta blankets and rays, younger craters overwriting older ones (glsl-studies sculpt/03_crater). Lengths and heights are world units of uv * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>6</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "cell"><sg:DisplayName>Cell Size</sg:DisplayName><sg:Range>0.2, 8</sg:Range><sg:Default>2.4</sg:Default></paramhints>
/// <paramhints name = "octaves"><sg:DisplayName>Octaves</sg:DisplayName><sg:Range>0, 6</sg:Range><sg:Default>5</sg:Default></paramhints>
/// <paramhints name = "density"><sg:DisplayName>Density</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "sfd"><sg:DisplayName>Size-Frequency Slope</sg:DisplayName><sg:Range>1, 4</sg:Range><sg:Default>2.2</sg:Default></paramhints>
/// <paramhints name = "radiusMin"><sg:DisplayName>Radius Min</sg:DisplayName><sg:Range>0.01, 0.34</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "radiusMax"><sg:DisplayName>Radius Max</sg:DisplayName><sg:Range>0.02, 0.34</sg:Range><sg:Default>0.34</sg:Default></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Depth</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.36</sg:Default></paramhints>
/// <paramhints name = "complexDepth"><sg:DisplayName>Complex Depth</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.24</sg:Default></paramhints>
/// <paramhints name = "transition"><sg:DisplayName>Transition Radius</sg:DisplayName><sg:Range>0.05, 4</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "rim"><sg:DisplayName>Rim</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.085</sg:Default></paramhints>
/// <paramhints name = "floorFrac"><sg:DisplayName>Floor Fraction</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.42</sg:Default></paramhints>
/// <paramhints name = "peak"><sg:DisplayName>Central Peak</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "terraces"><sg:DisplayName>Terraces</sg:DisplayName><sg:Range>0, 5</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "scallop"><sg:DisplayName>Scallop</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "ejecta"><sg:DisplayName>Ejecta Reach</sg:DisplayName><sg:Range>1.2, 3</sg:Range><sg:Default>2.6</sg:Default></paramhints>
/// <paramhints name = "hummock"><sg:DisplayName>Hummock</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "rays"><sg:DisplayName>Rays</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "infill"><sg:DisplayName>Infill</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.003</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "cover"><sg:DisplayName>Cover</sg:DisplayName></paramhints>
/// <paramhints name = "interior"><sg:DisplayName>Interior</sg:DisplayName></paramhints>
/// <paramhints name = "rimMask"><sg:DisplayName>Rim Mask</sg:DisplayName></paramhints>
/// <paramhints name = "ejectaMask"><sg:DisplayName>Ejecta Mask</sg:DisplayName></paramhints>
/// <paramhints name = "raysMask"><sg:DisplayName>Rays Mask</sg:DisplayName></paramhints>
/// <paramhints name = "fresh"><sg:DisplayName>Fresh</sg:DisplayName></paramhints>
/// <paramhints name = "zone"><sg:DisplayName>Zone Distance</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Crater(
    float2 uv, float scale, float seed,
    float cell, float octaves, float density, float sfd, float radiusMin, float radiusMax,
    float depth, float complexDepth, float transition, float rim, float floorFrac, float peak, float terraces,
    float scallop, float ejecta, float hummock, float rays, float infill,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float cover, out float interior, out float rimMask,
    out float ejectaMask, out float raysMask, out float fresh, out float zone)
{
    gs_sculpt_crater_CraterFieldSpec s = GlslStudies_Crater_Spec(cell, octaves, density, sfd, radiusMin, radiusMax,
        depth, complexDepth, transition, rim, floorFrac, peak, terraces, scallop, ejecta, hummock, rays, infill);
    float2 p = uv * scale + GlslStudies_SeedOffset(seed);
    float e = max(normalStep, 1e-5);

    gs_sculpt_crater_Crater r = gs_sculpt_crater_craterField(p, s);
    float hx = gs_sculpt_crater_craterField(p + float2(e, 0), s).h;
    float hy = gs_sculpt_crater_craterField(p + float2(0, e), s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    cover = r.cover;
    interior = r.interior;
    rimMask = r.rim;
    ejectaMask = r.ejecta;
    raysMask = r.rays;
    fresh = r.fresh;
    zone = r.zone;
}
