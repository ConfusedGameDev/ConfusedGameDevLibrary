// GLSL Studies: Shader Graph node for sculpt/12_facetnoise (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/12_facetnoise.glsl (MIT). See Third Party Notices.md.
// facetNoise() is a 3D field: the node evaluates it on the plane float3(uv * Scale, Slice) and passes
// the plane normal (+Z) as the spec's `slice`, so crease distances are measured in the plane. The
// spec's own `scale` stays 1 (the node's Scale is the lattice frequency). Upstream's h is 0..1;
// Amplitude converts it to units of uv * Scale, and the normal comes from the exact facet gradient
// (one evaluation, truly flat facets).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/12_facetnoise.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_facetnoise_FacetNoiseSpec GlslStudies_FacetNoise_Spec(
    float octaves, float lacunarity, float gain, float fold, float seed)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    return make_gs_sculpt_facetnoise_FacetNoiseSpec(
        1.0, (int)clamp(round(octaves), 1.0, 4.0), clamp(lacunarity, 1.7, 3.0), clamp(gain, 0.0, 0.7),
        clamp(fold, 0.0, 1.0), float3(0.0, 0.0, 1.0), seed);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.facetnoise</sg:ProviderKey>
///     <sg:DisplayName>Facet Noise</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Facet Noise</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, facet, noise, low poly, crumple, foil, paper, crease, fold, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Piecewise-linear low-poly noise with exactly flat facets and crisp creases: crumpled foil, paper, sheet metal (glsl-studies sculpt/12_facetnoise). Evaluated on the plane (uv * Scale, Slice); Height = Amplitude * h, crease distance in units of uv * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>4</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice (Depth)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "amplitude"><sg:DisplayName>Amplitude</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "octaves"><sg:DisplayName>Octaves</sg:DisplayName><sg:Range>1, 4</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "lacunarity"><sg:DisplayName>Lacunarity</sg:DisplayName><sg:Range>1.7, 3</sg:Range><sg:Default>2.31</sg:Default></paramhints>
/// <paramhints name = "gain"><sg:DisplayName>Gain</sg:DisplayName><sg:Range>0, 0.7</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "fold"><sg:DisplayName>Fold</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "value"><sg:DisplayName>Value (0..1)</sg:DisplayName></paramhints>
/// <paramhints name = "gradient"><sg:DisplayName>Gradient</sg:DisplayName></paramhints>
/// <paramhints name = "facetId"><sg:DisplayName>Facet ID</sg:DisplayName></paramhints>
/// <paramhints name = "crease"><sg:DisplayName>Crease Distance</sg:DisplayName></paramhints>
/// <paramhints name = "sharp"><sg:DisplayName>Crease Sharpness</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_FacetNoise(
    float2 uv, float scale, float seed, float slice, float amplitude,
    float octaves, float lacunarity, float gain, float fold,
    float normalStrength,
    out float height, out float3 normalTS, out float value, out float3 gradient, out float facetId,
    out float crease, out float sharp)
{
    gs_sculpt_facetnoise_FacetNoiseSpec s = GlslStudies_FacetNoise_Spec(octaves, lacunarity, gain, fold, seed);
    float3 p = float3(uv * scale, slice);
    float a = max(amplitude, 0.0);

    gs_sculpt_facetnoise_FacetNoise r = gs_sculpt_facetnoise_facetNoise(p, s);

    height = a * r.h;
    // Exact gradient of the height in the plane (piecewise constant per facet).
    normalTS = normalize(float3(-a * r.grad.xy * normalStrength, 1.0));
    value = r.h;
    gradient = r.grad;
    facetId = r.id;
    crease = r.crease;
    sharp = r.sharp;
}
