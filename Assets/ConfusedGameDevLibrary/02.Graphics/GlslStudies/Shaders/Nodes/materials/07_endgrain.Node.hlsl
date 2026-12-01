// GLSL Studies: Shader Graph node for materials/07_endgrain (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/07_endgrain.glsl (MIT). See Third Party Notices.md.
// The 3D wood volume woodEndgrainVolume() cut by a plane through the pith: uv (centred) spans the
// wood x axis and an in-plane axis tilted from wood y toward the stem axis z by Cut Tilt, and Slice
// offsets the plane along its normal. Tilt 0 is the end-grain cut (Slice = z along the stem);
// tilt pi/2 is a side-grain face (Slice 0 quartersawn through the pith, larger = flatsawn).
// Albedo / smoothness are upstream woodEndgrainLook() for that face normal (sRGB converted to linear).
// Left out: woodEndgrainSheen (needs light and view vectors) and the spec fields axisTilt, axisBend,
// vesselJitter, vesselWander, rayHeight and rayDeflect, which stay at upstream defaults.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/07_endgrain.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_endgrain_WoodEndgrainSpec GlslStudies_Endgrain_Spec(
    float ringPitch, float ringVar, float eccentric, float wobble, float ringNoise, float earlyWidth, float transition,
    float vesselRadius, float vesselDensity, float tyloses, float lateVessel, float flameDensity, float flameSpacing,
    float parenchyma, float rays, float raySpacing, float rayWidth, float broadSpacing, float broadWidth,
    float broadHeight, float rayDip, float poreDepth, float proud, float heartRadius, float seed)
{
    // Start from the upstream defaults and overwrite the exposed fields, clamped to the documented ranges
    // (Shader Graph does not enforce slider ranges in code).
    gs_materials_endgrain_WoodEndgrainSpec s = gs_materials_endgrain_woodEndgrainSpec();
    s.ringPitch = clamp(ringPitch, 0.008, 0.2);
    s.ringVar = clamp(ringVar, 0.0, 0.8);
    s.eccentric = clamp(eccentric, 0.0, 0.4);
    s.wobble = clamp(wobble, 0.0, 0.25);
    s.ringNoise = clamp(ringNoise, 0.0, 0.5);
    s.earlyWidth = clamp(earlyWidth, 0.0, 0.03);
    s.transition = clamp(transition, 0.0, 0.01);
    s.vesselRadius = clamp(vesselRadius, 0.0, 0.004);
    s.vesselDensity = clamp(vesselDensity, 0.0, 1.0);
    s.tyloses = clamp(tyloses, 0.0, 1.0);
    s.lateVessel = clamp(lateVessel, 0.0, 0.001);
    s.flameDensity = clamp(flameDensity, 0.0, 1.0);
    s.flameSpacing = clamp(flameSpacing, 0.002, 0.02);
    s.parenchyma = clamp(parenchyma, 0.0, 1.0);
    s.rays = clamp(rays, 0.0, 1.0);
    s.raySpacing = clamp(raySpacing, 0.001, 0.01);
    s.rayWidth = clamp(rayWidth, 0.0, 0.001);
    s.broadSpacing = clamp(broadSpacing, 0.003, 0.05);
    s.broadWidth = clamp(broadWidth, 0.0, 0.008);
    s.broadHeight = clamp(broadHeight, 0.01, 0.3);
    s.rayDip = clamp(rayDip, 0.0, 0.2);
    s.poreDepth = clamp(poreDepth, 0.0, 0.0015);
    s.proud = clamp(proud, 0.0, 0.0005);
    s.heartRadius = max(heartRadius, 1e-3);
    s.seed = seed;
    return s;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.endgrain</sg:ProviderKey>
///     <sg:DisplayName>Wood Endgrain</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Wood Endgrain</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, wood, oak, endgrain, growth rings, pores, medullary rays, timber, materials</sg:SearchTerms>
///     <sg:Tooltip>Ring-porous oak as a 3D anatomy volume cut by a plane through the pith: growth rings, earlywood pores, latewood flames, medullary rays, with micro-relief and the upstream albedo (linear) and smoothness for that face (glsl-studies materials/07_endgrain). The pith is centred in uv; units are world units of uv * Scale (upstream reads 1 unit = 10 cm). Cut Tilt 0 is end grain, pi/2 is side grain; Slice offsets the cut along its normal. The silver-grain sheen lobe is not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "cutTilt"><sg:DisplayName>Cut Tilt (rad)</sg:DisplayName><sg:Range>0, 1.5708</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "footprint"><sg:DisplayName>Pixel Footprint</sg:DisplayName><sg:Range>0, 0.005</sg:Range><sg:Default>0.0008</sg:Default></paramhints>
/// <paramhints name = "ringPitch"><sg:DisplayName>Ring Pitch</sg:DisplayName><sg:Range>0.008, 0.2</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "ringVar"><sg:DisplayName>Ring Variation</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "eccentric"><sg:DisplayName>Eccentricity</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "wobble"><sg:DisplayName>Wobble</sg:DisplayName><sg:Range>0, 0.25</sg:Range><sg:Default>0.09</sg:Default></paramhints>
/// <paramhints name = "ringNoise"><sg:DisplayName>Ring Noise</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "earlyWidth"><sg:DisplayName>Earlywood Width</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.0075</sg:Default></paramhints>
/// <paramhints name = "transition"><sg:DisplayName>Transition</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.003</sg:Default></paramhints>
/// <paramhints name = "vesselRadius"><sg:DisplayName>Vessel Radius</sg:DisplayName><sg:Range>0, 0.004</sg:Range><sg:Default>0.0016</sg:Default></paramhints>
/// <paramhints name = "vesselDensity"><sg:DisplayName>Vessel Density</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.92</sg:Default></paramhints>
/// <paramhints name = "tyloses"><sg:DisplayName>Tyloses</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "lateVessel"><sg:DisplayName>Latewood Vessel Radius</sg:DisplayName><sg:Range>0, 0.001</sg:Range><sg:Default>0.00045</sg:Default></paramhints>
/// <paramhints name = "flameDensity"><sg:DisplayName>Flame Density</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.75</sg:Default></paramhints>
/// <paramhints name = "flameSpacing"><sg:DisplayName>Flame Spacing</sg:DisplayName><sg:Range>0.002, 0.02</sg:Range><sg:Default>0.006</sg:Default></paramhints>
/// <paramhints name = "parenchyma"><sg:DisplayName>Parenchyma</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "rays"><sg:DisplayName>Rays</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "raySpacing"><sg:DisplayName>Ray Spacing</sg:DisplayName><sg:Range>0.001, 0.01</sg:Range><sg:Default>0.0025</sg:Default></paramhints>
/// <paramhints name = "rayWidth"><sg:DisplayName>Ray Width</sg:DisplayName><sg:Range>0, 0.001</sg:Range><sg:Default>0.00025</sg:Default></paramhints>
/// <paramhints name = "broadSpacing"><sg:DisplayName>Broad Ray Spacing</sg:DisplayName><sg:Range>0.003, 0.05</sg:Range><sg:Default>0.009</sg:Default></paramhints>
/// <paramhints name = "broadWidth"><sg:DisplayName>Broad Ray Width</sg:DisplayName><sg:Range>0, 0.008</sg:Range><sg:Default>0.0042</sg:Default></paramhints>
/// <paramhints name = "broadHeight"><sg:DisplayName>Broad Ray Height</sg:DisplayName><sg:Range>0.01, 0.3</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "rayDip"><sg:DisplayName>Ray Dip</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "poreDepth"><sg:DisplayName>Pore Depth</sg:DisplayName><sg:Range>0, 0.0015</sg:Range><sg:Default>0.0007</sg:Default></paramhints>
/// <paramhints name = "proud"><sg:DisplayName>Latewood Proud</sg:DisplayName><sg:Range>0, 0.0005</sg:Range><sg:Default>0.00004</sg:Default></paramhints>
/// <paramhints name = "heartRadius"><sg:DisplayName>Heartwood Radius</sg:DisplayName><sg:Default>1000</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo</sg:DisplayName></paramhints>
/// <paramhints name = "smoothness"><sg:DisplayName>Smoothness</sg:DisplayName></paramhints>
/// <paramhints name = "poreMask"><sg:DisplayName>Pore Mask</sg:DisplayName></paramhints>
/// <paramhints name = "rayMask"><sg:DisplayName>Ray Mask</sg:DisplayName></paramhints>
/// <paramhints name = "broadRayMask"><sg:DisplayName>Broad Ray Mask</sg:DisplayName></paramhints>
/// <paramhints name = "earlyMask"><sg:DisplayName>Earlywood Mask</sg:DisplayName></paramhints>
/// <paramhints name = "density"><sg:DisplayName>Density</sg:DisplayName></paramhints>
/// <paramhints name = "tone"><sg:DisplayName>Tone</sg:DisplayName></paramhints>
/// <paramhints name = "ringId"><sg:DisplayName>Ring ID</sg:DisplayName></paramhints>
/// <paramhints name = "ringPhase"><sg:DisplayName>Ring Phase</sg:DisplayName></paramhints>
/// <paramhints name = "vesselMask"><sg:DisplayName>Vessel Mask</sg:DisplayName></paramhints>
/// <paramhints name = "latePoreMask"><sg:DisplayName>Latewood Pore Mask</sg:DisplayName></paramhints>
/// <paramhints name = "tyloseMask"><sg:DisplayName>Tylose Mask</sg:DisplayName></paramhints>
/// <paramhints name = "parenchymaMask"><sg:DisplayName>Parenchyma Mask</sg:DisplayName></paramhints>
/// <paramhints name = "flameMask"><sg:DisplayName>Flame Mask</sg:DisplayName></paramhints>
/// <paramhints name = "heartMask"><sg:DisplayName>Heartwood Mask</sg:DisplayName></paramhints>
/// <paramhints name = "grain"><sg:DisplayName>Fibre Grain</sg:DisplayName></paramhints>
/// <paramhints name = "pithDistance"><sg:DisplayName>Pith Distance</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Endgrain(
    float2 uv, float scale, float seed, float slice, float cutTilt, float footprint,
    float ringPitch, float ringVar, float eccentric, float wobble, float ringNoise, float earlyWidth, float transition,
    float vesselRadius, float vesselDensity, float tyloses, float lateVessel, float flameDensity, float flameSpacing,
    float parenchyma, float rays, float raySpacing, float rayWidth, float broadSpacing, float broadWidth,
    float broadHeight, float rayDip, float poreDepth, float proud, float heartRadius,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float3 albedo, out float smoothness, out float poreMask,
    out float rayMask, out float broadRayMask, out float earlyMask, out float density, out float tone,
    out float ringId, out float ringPhase, out float vesselMask, out float latePoreMask, out float tyloseMask,
    out float parenchymaMask, out float flameMask, out float heartMask, out float grain, out float pithDistance)
{
    gs_materials_endgrain_WoodEndgrainSpec s = GlslStudies_Endgrain_Spec(ringPitch, ringVar, eccentric, wobble,
        ringNoise, earlyWidth, transition, vesselRadius, vesselDensity, tyloses, lateVessel, flameDensity, flameSpacing,
        parenchyma, rays, raySpacing, rayWidth, broadSpacing, broadWidth, broadHeight, rayDip, poreDepth, proud,
        heartRadius, seed);
    // fxc workaround: with vesselRadius a compile-time constant (an unconnected slider), fxc aborts with
    // "internal error: compilation aborted unexpectedly" in the earlywood vessel loop of the generated
    // woodEndgrain_eval (rowFill / nearest-vessel tracking). Adding a per-pixel term far below float
    // precision (1e-12 against 1.6e-3: rounds away at run time) keeps it from being folded. It must be
    // the raw uv.x: a bounded form such as frac(uv.x) * 1e-12 still triggers the abort. Radius 0 stays 0.
    s.vesselRadius += s.vesselRadius > 1e-6 ? uv.x * 1e-12 : 0.0;
    float px = clamp(footprint, 0.0, 0.005);
    float tilt = clamp(cutTilt, 0.0, 1.5707963);
    float e = max(normalStep, 1e-6);

    // Cut plane in wood coordinates: U = +x, V tilted from +y toward the stem axis +z, N = U x V.
    float3 U = float3(1.0, 0.0, 0.0);
    float3 V = float3(0.0, cos(tilt), sin(tilt));
    float3 N = float3(0.0, -sin(tilt), cos(tilt));
    float2 q = (uv - 0.5) * scale;
    float3 p = U * q.x + V * q.y + N * slice;

    gs_materials_endgrain_Endgrain g = gs_materials_endgrain_woodEndgrainVolume(p, px, s);
    float hx = gs_materials_endgrain_woodEndgrainHeight(p + U * e, px, s);
    float hy = gs_materials_endgrain_woodEndgrainHeight(p + V * e, px, s);
    gs_materials_endgrain_WoodEndgrainLook look = gs_materials_endgrain_woodEndgrainLook(g, N);

    height = g.height;
    normalTS = GlslStudies_NormalFromHeights(g.height, hx, hy, e, normalStrength);
    albedo = GlslStudies_SRGBToLinear(look.albedo);
    smoothness = saturate(1.0 - look.rough);
    poreMask = g.pore;
    rayMask = g.ray;
    broadRayMask = g.rayBroad;
    earlyMask = g.early;
    density = g.density;
    tone = g.tone;
    ringId = g.ring;
    ringPhase = g.phase;
    vesselMask = g.vessel;
    latePoreMask = g.latePore;
    tyloseMask = g.tylose;
    parenchymaMask = g.parenchyma;
    flameMask = g.flame;
    heartMask = g.heart;
    grain = g.grain;
    pithDistance = g.radius;
}
