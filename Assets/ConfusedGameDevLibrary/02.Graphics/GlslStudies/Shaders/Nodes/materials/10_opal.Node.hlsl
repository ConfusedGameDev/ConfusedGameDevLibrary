// GLSL Studies: Shader Graph node for materials/10_opal (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/10_opal.glsl (MIT). See Third Party Notices.md.
// opalDomains(p, normal, view, size, light, spec) on a flat polished slab. The study is a material
// function (no relief): Height is 0 and the normal is flat. The slab is hosted in upstream's y-up frame
// (bedding axis = surface normal): p = (uv.x * scale, slice, uv.y * scale), tangent-space vectors map
// (x, y, z) -> (x, z, y). View and light are tangent-space directions; left unconnected (zero) the node
// uses a fixed top-down view and upstream's default key light. Spec: opalSpec() + host preset + pattern
// preset, then the sliders overwrite the fields the presets do not touch; body/tint/matrix colours, sun
// and sky radiance, stretch, bedding axis and exit path stay at upstream values.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/10_opal.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_opal_OpalSpec GlslStudies_Opal_Spec(
    float host, float pattern, float fire, float spacingMin, float spacingMax, float hueBias, float gradient,
    float width, float lamFreq, float depth, float layers, float band, float peak, float families, float shimmer,
    float polish, float ior, float seed)
{
    gs_materials_opal_OpalSpec s = gs_materials_opal_opalSpec();
    s = gs_materials_opal_opalSpecHost(s, (int)clamp(floor(host + 0.5), 0.0, 4.0));
    s = gs_materials_opal_opalSpecPattern(s, (int)clamp(floor(pattern + 0.5), 0.0, 4.0));
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    float dMin = clamp(spacingMin, 120.0, 320.0);
    s.fire = clamp(fire, 0.0, 3.0);
    s.spacing = float2(dMin, clamp(spacingMax, dMin, 320.0));
    s.hueBias = clamp(hueBias, -1.0, 1.0);
    s.gradient = clamp(gradient, 0.0, 0.2);
    s.width = clamp(width, 0.0, 0.5);
    s.lamFreq = clamp(lamFreq, 0.0, 12.0);
    s.depth = clamp(depth, 0.0, 1.0);
    s.layers = (int)clamp(floor(layers + 0.5), 1.0, 8.0);
    s.band = clamp(band, 0.0, 0.2);
    s.peak = clamp(peak, 0.0, 0.95);
    s.families = clamp(families, 0.0, 1.0);
    s.shimmer = clamp(shimmer, 0.0, 1.0);
    s.polish = clamp(polish, 0.0, 1.0);
    s.ior = clamp(ior, 1.01, 1.8);
    s.seed = seed;
    return s;
}

// Tangent space (z = surface normal) <-> upstream slab frame (y = surface normal).
float3 GlslStudies_Opal_Swap(float3 v)
{
    return float3(v.x, v.z, v.y);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.opal</sg:ProviderKey>
///     <sg:DisplayName>Opal Play Of Colour</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Opal Play Of Colour</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, opal, gemstone, iridescence, bragg, play of colour, fire, materials</sg:SearchTerms>
///     <sg:Tooltip>Precious opal: Bragg-diffracting domains sampled at depth inside a polished flat slab, with host body and presets (glsl-studies materials/10_opal). Emission is linear emit-ready radiance for upstream's built-in sun and sky; View and Light are tangent-space directions (unconnected = fixed top-down view and the default key light). No relief: Height is 0. Domain Size and Bar Depth are in units of uv * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "viewTS"><sg:DisplayName>View (Tangent)</sg:DisplayName><sg:Default>0, 0, 1</sg:Default></paramhints>
/// <paramhints name = "lightTS"><sg:DisplayName>Light (Tangent)</sg:DisplayName><sg:Default>-0.55, 0.4, 0.8</sg:Default></paramhints>
/// <paramhints name = "size"><sg:DisplayName>Domain Size</sg:DisplayName><sg:Range>0.01, 1</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "host"><sg:DisplayName>Host (0 Black, 1 White, 2 Crystal, 3 Boulder, 4 Jelly)</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "pattern"><sg:DisplayName>Pattern (0 Cellular, 1 Harlequin, 2 Ribbon, 3 Pinfire, 4 Broad)</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "fire"><sg:DisplayName>Fire</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "spacingMin"><sg:DisplayName>Spacing Min (nm)</sg:DisplayName><sg:Range>120, 320</sg:Range><sg:Default>150</sg:Default></paramhints>
/// <paramhints name = "spacingMax"><sg:DisplayName>Spacing Max (nm)</sg:DisplayName><sg:Range>120, 320</sg:Range><sg:Default>215</sg:Default></paramhints>
/// <paramhints name = "hueBias"><sg:DisplayName>Hue Bias</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>-0.25</sg:Default></paramhints>
/// <paramhints name = "gradient"><sg:DisplayName>Colour Roll</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Flash Width (rad)</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.13</sg:Default></paramhints>
/// <paramhints name = "lamFreq"><sg:DisplayName>Lamellae Frequency</sg:DisplayName><sg:Range>0, 12</sg:Range><sg:Default>9</sg:Default></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Bar Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "layers"><sg:DisplayName>Layers</sg:DisplayName><sg:Range>1, 8</sg:Range><sg:Default>5</sg:Default></paramhints>
/// <paramhints name = "band"><sg:DisplayName>Bandwidth</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "peak"><sg:DisplayName>Peak Reflectance</sg:DisplayName><sg:Range>0, 0.95</sg:Range><sg:Default>0.75</sg:Default></paramhints>
/// <paramhints name = "families"><sg:DisplayName>Oblique Families</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "shimmer"><sg:DisplayName>Shimmer</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "polish"><sg:DisplayName>Polish</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.95</sg:Default></paramhints>
/// <paramhints name = "ior"><sg:DisplayName>IOR</sg:DisplayName><sg:Range>1.01, 1.8</sg:Range><sg:Default>1.45</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "emission"><sg:DisplayName>Emission (Fire + Body)</sg:DisplayName></paramhints>
/// <paramhints name = "fireColor"><sg:DisplayName>Fire</sg:DisplayName></paramhints>
/// <paramhints name = "bodyColor"><sg:DisplayName>Body</sg:DisplayName></paramhints>
/// <paramhints name = "transmit"><sg:DisplayName>Transmittance</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo (Ironstone)</sg:DisplayName></paramhints>
/// <paramhints name = "smoothness"><sg:DisplayName>Smoothness</sg:DisplayName></paramhints>
/// <paramhints name = "matrixMask"><sg:DisplayName>Ironstone Mask</sg:DisplayName></paramhints>
/// <paramhints name = "potchMask"><sg:DisplayName>Potch Mask</sg:DisplayName></paramhints>
/// <paramhints name = "seamDistance"><sg:DisplayName>Seam Distance</sg:DisplayName></paramhints>
/// <paramhints name = "braggMask"><sg:DisplayName>Bragg Mask</sg:DisplayName></paramhints>
/// <paramhints name = "domainId"><sg:DisplayName>Domain ID</sg:DisplayName></paramhints>
/// <paramhints name = "wavelength"><sg:DisplayName>Wavelength (nm)</sg:DisplayName></paramhints>
/// <paramhints name = "layerDepth"><sg:DisplayName>Layer Depth</sg:DisplayName></paramhints>
/// <paramhints name = "planeTS"><sg:DisplayName>Lattice Plane (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Opal(
    float2 uv, float scale, float seed, float slice, float3 viewTS, float3 lightTS, float size,
    float host, float pattern, float fire, float spacingMin, float spacingMax, float hueBias, float gradient,
    float width, float lamFreq, float depth, float layers, float band, float peak, float families, float shimmer,
    float polish, float ior,
    out float height, out float3 normalTS, out float3 emission, out float3 fireColor, out float3 bodyColor,
    out float3 transmit, out float3 albedo, out float smoothness, out float matrixMask, out float potchMask,
    out float seamDistance, out float braggMask, out float domainId, out float wavelength, out float layerDepth,
    out float3 planeTS)
{
    gs_materials_opal_OpalSpec s = GlslStudies_Opal_Spec(host, pattern, fire, spacingMin, spacingMax, hueBias,
        gradient, width, lamFreq, depth, layers, band, peak, families, shimmer, polish, ior, seed);

    // Unconnected (zero) directions fall back to the top-down view and upstream's default key light.
    float3 v = dot(viewTS, viewTS) > 1e-8 ? normalize(viewTS) : float3(0, 0, 1);
    float3 l = dot(lightTS, lightTS) > 1e-8 ? normalize(lightTS) : normalize(float3(-0.55, 0.4, 0.8));
    float2 q = uv * scale;
    float3 p = float3(q.x, slice, q.y);

    gs_materials_opal_OpalDomain r = gs_materials_opal_opalDomains(p, float3(0, 1, 0), GlslStudies_Opal_Swap(v),
        max(size, 1e-4), GlslStudies_Opal_Swap(l), s);

    height = 0.0;
    normalTS = float3(0, 0, 1);
    emission = r.color;
    fireColor = r.fire;
    bodyColor = r.body;
    transmit = r.transmit;
    albedo = GlslStudies_SRGBToLinear(s.matrixCol) * r.matrix_g;
    smoothness = 1.0 - r.rough;
    matrixMask = r.matrix_g;
    potchMask = r.potch;
    seamDistance = r.seam;
    braggMask = r.bragg;
    domainId = r.id;
    wavelength = r.lambda;
    layerDepth = r.depth;
    planeTS = GlslStudies_Opal_Swap(r.plane);
}
