// GLSL Studies: Shader Graph node for materials/06_thinfilm (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/06_thinfilm.glsl (MIT). See Third Party Notices.md.
// The film itself, not the bubbles: the upstream thickness model (soapFilmMake / soapFilmThickness:
// gravity drainage, swirled bands, striations, black film, marginal-regeneration plumes, border
// thickening) on a flat vertical film held in a square frame, and its thin-film interference colour
// (soapFilmInterface -> soapFilmReflectance) at a chosen view cosine. Hosting: the film is the uv
// plane with +V up (drain 0 at the top edge of the frame, 1 at the bottom), normal +Z, the frame
// edges are the Plateau borders, and the "bubble radius" of the upstream scales is half the frame.
// Height is the film thickness in micrometres (nm / 1000); the normal is finite-differenced from it.
// Left out: bubble and cluster geometry (soapFilm sphere, septa, cluster SDF), analytic ray
// crossings and the floor caustic, and the spec fields only those read (shell, meniscus, floorY,
// onFloor).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/06_thinfilm.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_thinfilm_SoapFilmSpec GlslStudies_Thinfilm_Spec(
    float ior, float drainage, float topRatio, float drainPower, float blackCap, float blackNm, float blackEdge,
    float swirl, float swirlScale, float striation, float plumes, float plumeCount, float plumeReach,
    float borderNm, float borderWidth, float borderRadius, float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    gs_materials_thinfilm_SoapFilmSpec d = gs_materials_thinfilm_soapFilmSpec();
    return make_gs_materials_thinfilm_SoapFilmSpec(
        clamp(ior, 1.0, 1.6), clamp(drainage, 0.0, 1.0), clamp(topRatio, 0.02, 1.0), clamp(drainPower, 0.2, 3.0),
        clamp(blackCap, 0.0, 0.7), clamp(blackNm, 0.0, 60.0), clamp(blackEdge, 0.0, 0.1),
        clamp(swirl, 0.0, 2.0), clamp(swirlScale, 0.3, 8.0), clamp(striation, 0.0, 0.9),
        clamp(plumes, 0.0, 1.0), clamp(plumeCount, 1.0, 40.0), clamp(plumeReach, 0.0, 1.0),
        clamp(borderNm, 0.0, 8.0), clamp(borderWidth, 0.0, 0.2), clamp(borderRadius, 0.0, 0.05),
        d.shell, d.meniscus, d.floorY, d.onFloor, seed);
}

// Flat framed film: p in the frame square [0, frame]^2 (world), +y up.
gs_materials_thinfilm_SoapFilm GlslStudies_Thinfilm_At(float2 p, float frame, float thickness,
                                                       gs_materials_thinfilm_SoapFilmSpec s)
{
    float rad = 0.5 * frame;
    float3 q = float3((p - rad) / rad, 0.0);
    float drain = saturate(1.0 - p.y / frame);
    float bd = max(min(min(p.x, frame - p.x), min(p.y, frame - p.y)), 0.0);
    return gs_materials_thinfilm_soapFilmMake(0.0, float3(0.0, 0.0, 1.0), q, drain, bd, rad, thickness, s, 0.0, 0, -1);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.thinfilm</sg:ProviderKey>
///     <sg:DisplayName>Soap Film</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Soap Film</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, soap, film, bubble, thin film, interference, iridescence, materials</sg:SearchTerms>
///     <sg:Tooltip>Draining soap film in a square frame with physical thin-film interference colour: drainage bands, swirls, black film, plumes and border thickening (glsl-studies materials/06_thinfilm). +V is up; Frame Size is in world units of uv * Scale; Height is the film thickness in micrometres and Reflectance / Transmittance are linear RGB at the given view cosine. Bubble and cluster geometry and caustics are not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "frameSize"><sg:DisplayName>Frame Size</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "thickness"><sg:DisplayName>Thickness (nm)</sg:DisplayName><sg:Range>20, 2000</sg:Range><sg:Default>450</sg:Default></paramhints>
/// <paramhints name = "viewCosine"><sg:DisplayName>View Cosine</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "ior"><sg:DisplayName>IOR</sg:DisplayName><sg:Range>1, 1.6</sg:Range><sg:Default>1.33</sg:Default></paramhints>
/// <paramhints name = "drainage"><sg:DisplayName>Drainage</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "topRatio"><sg:DisplayName>Top Ratio</sg:DisplayName><sg:Range>0.02, 1</sg:Range><sg:Default>0.14</sg:Default></paramhints>
/// <paramhints name = "drainPower"><sg:DisplayName>Drain Power</sg:DisplayName><sg:Range>0.2, 3</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "blackCap"><sg:DisplayName>Black Film Extent</sg:DisplayName><sg:Range>0, 0.7</sg:Range><sg:Default>0.085</sg:Default></paramhints>
/// <paramhints name = "blackNm"><sg:DisplayName>Black Film (nm)</sg:DisplayName><sg:Range>0, 60</sg:Range><sg:Default>18</sg:Default></paramhints>
/// <paramhints name = "blackEdge"><sg:DisplayName>Black Edge</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.008</sg:Default></paramhints>
/// <paramhints name = "swirl"><sg:DisplayName>Swirl</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "swirlScale"><sg:DisplayName>Swirl Scale</sg:DisplayName><sg:Range>0.3, 8</sg:Range><sg:Default>2.2</sg:Default></paramhints>
/// <paramhints name = "striation"><sg:DisplayName>Striation</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "plumes"><sg:DisplayName>Plumes</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "plumeCount"><sg:DisplayName>Plume Count</sg:DisplayName><sg:Range>1, 40</sg:Range><sg:Default>9</sg:Default></paramhints>
/// <paramhints name = "plumeReach"><sg:DisplayName>Plume Reach</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "borderNm"><sg:DisplayName>Border Thickening</sg:DisplayName><sg:Range>0, 8</sg:Range><sg:Default>1.5</sg:Default></paramhints>
/// <paramhints name = "borderWidth"><sg:DisplayName>Border Width</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "borderRadius"><sg:DisplayName>Border Radius</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "reflectance"><sg:DisplayName>Reflectance</sg:DisplayName></paramhints>
/// <paramhints name = "transmittance"><sg:DisplayName>Transmittance</sg:DisplayName></paramhints>
/// <paramhints name = "thicknessNm"><sg:DisplayName>Thickness (nm)</sg:DisplayName></paramhints>
/// <paramhints name = "blackMask"><sg:DisplayName>Black Film Mask</sg:DisplayName></paramhints>
/// <paramhints name = "plumeMask"><sg:DisplayName>Plume Mask</sg:DisplayName></paramhints>
/// <paramhints name = "borderMask"><sg:DisplayName>Border Mask</sg:DisplayName></paramhints>
/// <paramhints name = "drain"><sg:DisplayName>Drain</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Thinfilm(
    float2 uv, float scale, float seed, float frameSize, float thickness, float viewCosine,
    float ior, float drainage, float topRatio, float drainPower, float blackCap, float blackNm, float blackEdge,
    float swirl, float swirlScale, float striation, float plumes, float plumeCount, float plumeReach,
    float borderNm, float borderWidth, float borderRadius,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float3 reflectance, out float3 transmittance, out float thicknessNm,
    out float blackMask, out float plumeMask, out float borderMask, out float drain)
{
    gs_materials_thinfilm_SoapFilmSpec s = GlslStudies_Thinfilm_Spec(ior, drainage, topRatio, drainPower, blackCap,
        blackNm, blackEdge, swirl, swirlScale, striation, plumes, plumeCount, plumeReach, borderNm, borderWidth,
        borderRadius, seed);
    float frame = max(frameSize, 1e-3);
    float th = clamp(thickness, 20.0, 2000.0);
    float2 p = uv * scale;
    float e = max(normalStep, 1e-6);

    gs_materials_thinfilm_SoapFilm f = GlslStudies_Thinfilm_At(p, frame, th, s);
    float h = f.nm * 0.001;
    float hx = GlslStudies_Thinfilm_At(p + float2(e, 0), frame, th, s).nm * 0.001;
    float hy = GlslStudies_Thinfilm_At(p + float2(0, e), frame, th, s).nm * 0.001;
    float3 R, T;
    gs_materials_thinfilm_soapFilmInterface(f, clamp(viewCosine, 0.0, 1.0), s, R, T);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    reflectance = R;
    transmittance = T;
    thicknessNm = f.nm;
    blackMask = f.black;
    plumeMask = f.plume;
    borderMask = f.border;
    drain = f.drain;
}
