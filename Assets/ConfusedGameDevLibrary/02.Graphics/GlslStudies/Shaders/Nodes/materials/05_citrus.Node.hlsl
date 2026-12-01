// GLSL Studies: Shader Graph node for materials/05_citrus (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/05_citrus.glsl (MIT). See Third Party Notices.md.
// The cut face only: citrusCut() relief and masks, centred in uv, plus the upstream look
// citrusLook() (albedo converted from sRGB to linear, roughness as smoothness, translucent glow).
// Left out: the 3D outer peel citrusPeel() (and its spec fields poreSpacing / poreDepth / peelBump),
// citrusTranslucency() (needs n.l and a shadow term), and the minor spec fields coreIrreg,
// glandSize, vesicleGap, glandRelief, seedRelief and soft, which stay at upstream defaults.
// Outside the fruit outline the masks continue as flavedo: use Coverage to cut the disc out.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/05_citrus.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_citrus_CitrusSpec GlslStudies_Citrus_Spec(
    float segJitter, float wallBend, float wallWave, float seam, float membrane, float corner,
    float core, float coreOpen, float flavedo, float albedoWidth, float albedoVar, float glands,
    float vesicleSize, float vesicleElong, float vesicleGrow, float vesicleWiden, float vesicleWarp, float domeBias,
    float seeds, float lobing, float vesicleRelief, float membraneRelief, float pithRelief, float segmentLevel,
    float sag, float holeDepth)
{
    // Start from the upstream defaults and overwrite the exposed fields, clamped to the documented ranges
    // (Shader Graph does not enforce slider ranges in code).
    gs_materials_citrus_CitrusSpec s = gs_materials_citrus_citrusSpec();
    s.segJitter = clamp(segJitter, 0.0, 0.5);
    s.wallBend = clamp(wallBend, 0.0, 0.4);
    s.wallWave = clamp(wallWave, 0.0, 1.0);
    s.seam = clamp(seam, 0.0, 0.01);
    s.membrane = clamp(membrane, 0.0, 0.015);
    s.corner = clamp(corner, 0.0, 0.15);
    s.core = clamp(core, 0.0, 0.2);
    s.coreOpen = clamp(coreOpen, 0.0, 0.9);
    s.flavedo = clamp(flavedo, 0.0, 0.08);
    s.albedo = clamp(albedoWidth, 0.0, 0.2);
    s.albedoVar = clamp(albedoVar, 0.0, 0.9);
    s.glands = clamp(glands, 0.0, 1.0);
    s.vesicleSize = clamp(vesicleSize, 0.008, 0.06);
    s.vesicleElong = clamp(vesicleElong, 1.0, 5.0);
    s.vesicleGrow = clamp(vesicleGrow, 0.0, 3.0);
    s.vesicleWiden = clamp(vesicleWiden, 0.0, 2.0);
    s.vesicleWarp = clamp(vesicleWarp, 0.0, 1.0);
    s.domeBias = clamp(domeBias, -1.0, 1.0);
    s.seeds = clamp(seeds, 0.0, 1.0);
    s.lobing = clamp(lobing, 0.0, 0.05);
    s.vesicleRelief = clamp(vesicleRelief, 0.0, 0.004);
    s.membraneRelief = clamp(membraneRelief, 0.0, 0.003);
    s.pithRelief = clamp(pithRelief, 0.0, 0.004);
    s.segmentLevel = clamp(segmentLevel, 0.0, 0.008);
    s.sag = clamp(sag, 0.0, 0.006);
    s.holeDepth = clamp(holeDepth, 0.0, 0.008);
    return s;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.citrus</sg:ProviderKey>
///     <sg:DisplayName>Citrus Cut</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Citrus Cut</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, citrus, orange, lemon, grapefruit, fruit, segments, pulp, rind, materials</sg:SearchTerms>
///     <sg:Tooltip>Cut face of a citrus fruit: rind with oil glands, pith, unequal segments, packed juice sacs, core and seeds, with the upstream albedo (linear), smoothness and translucent glow (glsl-studies materials/05_citrus). The fruit is centred in uv; Radius is in world units of uv * Scale and spec lengths are fractions of it. Pulp and peel colours are sRGB values. The outer peel skin is not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Radius</sg:DisplayName><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "slices"><sg:DisplayName>Segments</sg:DisplayName><sg:Range>3, 24</sg:Range><sg:Default>10</sg:Default></paramhints>
/// <paramhints name = "pulpColor"><sg:DisplayName>Pulp Colour (sRGB)</sg:DisplayName><sg:Default>1,0.55,0.1</sg:Default></paramhints>
/// <paramhints name = "peelColor"><sg:DisplayName>Peel Colour (sRGB)</sg:DisplayName><sg:Default>0.95,0.5,0.08</sg:Default></paramhints>
/// <paramhints name = "segJitter"><sg:DisplayName>Segment Jitter</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.38</sg:Default></paramhints>
/// <paramhints name = "wallBend"><sg:DisplayName>Wall Bend</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.38</sg:Default></paramhints>
/// <paramhints name = "wallWave"><sg:DisplayName>Wall Wave</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "seam"><sg:DisplayName>Seam</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.0028</sg:Default></paramhints>
/// <paramhints name = "membrane"><sg:DisplayName>Membrane</sg:DisplayName><sg:Range>0, 0.015</sg:Range><sg:Default>0.0055</sg:Default></paramhints>
/// <paramhints name = "corner"><sg:DisplayName>Corner</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "core"><sg:DisplayName>Core</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.075</sg:Default></paramhints>
/// <paramhints name = "coreOpen"><sg:DisplayName>Core Hollow</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "flavedo"><sg:DisplayName>Flavedo</sg:DisplayName><sg:Range>0, 0.08</sg:Range><sg:Default>0.032</sg:Default></paramhints>
/// <paramhints name = "albedoWidth"><sg:DisplayName>Pith Thickness</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.075</sg:Default></paramhints>
/// <paramhints name = "albedoVar"><sg:DisplayName>Pith Variation</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "glands"><sg:DisplayName>Oil Glands</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.85</sg:Default></paramhints>
/// <paramhints name = "vesicleSize"><sg:DisplayName>Sac Size</sg:DisplayName><sg:Range>0.008, 0.06</sg:Range><sg:Default>0.021</sg:Default></paramhints>
/// <paramhints name = "vesicleElong"><sg:DisplayName>Sac Elongation</sg:DisplayName><sg:Range>1, 5</sg:Range><sg:Default>2.6</sg:Default></paramhints>
/// <paramhints name = "vesicleGrow"><sg:DisplayName>Sac Growth</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "vesicleWiden"><sg:DisplayName>Sac Widening</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "vesicleWarp"><sg:DisplayName>Sac Warp</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "domeBias"><sg:DisplayName>Dome Bias</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "seeds"><sg:DisplayName>Seeds</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "lobing"><sg:DisplayName>Lobing</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.018</sg:Default></paramhints>
/// <paramhints name = "vesicleRelief"><sg:DisplayName>Sac Relief</sg:DisplayName><sg:Range>0, 0.004</sg:Range><sg:Default>0.0018</sg:Default></paramhints>
/// <paramhints name = "membraneRelief"><sg:DisplayName>Membrane Relief</sg:DisplayName><sg:Range>0, 0.003</sg:Range><sg:Default>0.0008</sg:Default></paramhints>
/// <paramhints name = "pithRelief"><sg:DisplayName>Pith Relief</sg:DisplayName><sg:Range>0, 0.004</sg:Range><sg:Default>0.0012</sg:Default></paramhints>
/// <paramhints name = "segmentLevel"><sg:DisplayName>Segment Level</sg:DisplayName><sg:Range>0, 0.008</sg:Range><sg:Default>0.0035</sg:Default></paramhints>
/// <paramhints name = "sag"><sg:DisplayName>Pulp Sag</sg:DisplayName><sg:Range>0, 0.006</sg:Range><sg:Default>0.0025</sg:Default></paramhints>
/// <paramhints name = "holeDepth"><sg:DisplayName>Hollow Depth</sg:DisplayName><sg:Range>0, 0.008</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo</sg:DisplayName></paramhints>
/// <paramhints name = "smoothness"><sg:DisplayName>Smoothness</sg:DisplayName></paramhints>
/// <paramhints name = "glow"><sg:DisplayName>Translucent Glow</sg:DisplayName></paramhints>
/// <paramhints name = "coverage"><sg:DisplayName>Coverage</sg:DisplayName></paramhints>
/// <paramhints name = "fleshMask"><sg:DisplayName>Flesh Mask</sg:DisplayName></paramhints>
/// <paramhints name = "pithMask"><sg:DisplayName>Pith Mask</sg:DisplayName></paramhints>
/// <paramhints name = "flavedoMask"><sg:DisplayName>Flavedo Mask</sg:DisplayName></paramhints>
/// <paramhints name = "sacMask"><sg:DisplayName>Sac Mask</sg:DisplayName></paramhints>
/// <paramhints name = "sacDome"><sg:DisplayName>Sac Dome</sg:DisplayName></paramhints>
/// <paramhints name = "sacWall"><sg:DisplayName>Sac Wall</sg:DisplayName></paramhints>
/// <paramhints name = "membraneMask"><sg:DisplayName>Membrane Mask</sg:DisplayName></paramhints>
/// <paramhints name = "glandMask"><sg:DisplayName>Gland Mask</sg:DisplayName></paramhints>
/// <paramhints name = "coreMask"><sg:DisplayName>Core Mask</sg:DisplayName></paramhints>
/// <paramhints name = "holeMask"><sg:DisplayName>Hollow Mask</sg:DisplayName></paramhints>
/// <paramhints name = "seedMask"><sg:DisplayName>Seed Mask</sg:DisplayName></paramhints>
/// <paramhints name = "bleed"><sg:DisplayName>Pith Bleed</sg:DisplayName></paramhints>
/// <paramhints name = "sacId"><sg:DisplayName>Sac ID</sg:DisplayName></paramhints>
/// <paramhints name = "segmentId"><sg:DisplayName>Segment ID</sg:DisplayName></paramhints>
/// <paramhints name = "segmentRandom"><sg:DisplayName>Segment Random</sg:DisplayName></paramhints>
/// <paramhints name = "segmentUV"><sg:DisplayName>Segment UV</sg:DisplayName></paramhints>
/// <paramhints name = "segmentDistance"><sg:DisplayName>Segment Distance</sg:DisplayName></paramhints>
/// <paramhints name = "rindDepth"><sg:DisplayName>Rind Depth</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Citrus(
    float2 uv, float scale, float seed, float radius, float slices, float3 pulpColor, float3 peelColor,
    float segJitter, float wallBend, float wallWave, float seam, float membrane, float corner,
    float core, float coreOpen, float flavedo, float albedoWidth, float albedoVar, float glands,
    float vesicleSize, float vesicleElong, float vesicleGrow, float vesicleWiden, float vesicleWarp, float domeBias,
    float seeds, float lobing, float vesicleRelief, float membraneRelief, float pithRelief, float segmentLevel,
    float sag, float holeDepth,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float3 albedo, out float smoothness, out float3 glow,
    out float coverage, out float fleshMask, out float pithMask, out float flavedoMask, out float sacMask,
    out float sacDome, out float sacWall, out float membraneMask, out float glandMask, out float coreMask,
    out float holeMask, out float seedMask, out float bleed, out float sacId, out float segmentId,
    out float segmentRandom, out float2 segmentUV, out float segmentDistance, out float rindDepth)
{
    gs_materials_citrus_CitrusSpec s = GlslStudies_Citrus_Spec(segJitter, wallBend, wallWave, seam, membrane, corner,
        core, coreOpen, flavedo, albedoWidth, albedoVar, glands, vesicleSize, vesicleElong, vesicleGrow, vesicleWiden,
        vesicleWarp, domeBias, seeds, lobing, vesicleRelief, membraneRelief, pithRelief, segmentLevel, sag, holeDepth);
    float R = max(radius, 1e-3);
    float n = clamp(slices, 3.0, 24.0);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-6);

    gs_materials_citrus_CitrusCut c = gs_materials_citrus_citrusCut(p, R, n, seed, s);
    float hx = gs_materials_citrus_citrusCut(p + float2(e, 0), R, n, seed, s).h;
    float hy = gs_materials_citrus_citrusCut(p + float2(0, e), R, n, seed, s).h;
    gs_materials_citrus_CitrusLook look = gs_materials_citrus_citrusLook(c, saturate(pulpColor), saturate(peelColor));

    height = c.h;
    normalTS = GlslStudies_NormalFromHeights(c.h, hx, hy, e, normalStrength);
    albedo = GlslStudies_SRGBToLinear(look.albedo);
    smoothness = saturate(1.0 - look.rough);
    glow = look.glow;
    coverage = c.rind > 0.0 ? 1.0 : 0.0;
    fleshMask = c.flesh;
    pithMask = c.pith;
    flavedoMask = c.flavedo;
    sacMask = c.vesMask;
    sacDome = c.vesicle;
    sacWall = c.sacWall;
    membraneMask = c.membrane;
    glandMask = c.gland;
    coreMask = c.core;
    holeMask = c.hole;
    seedMask = c.seed;
    bleed = c.bleed;
    sacId = c.vesId;
    segmentId = c.segment;
    segmentRandom = c.sector;
    segmentUV = c.seg;
    segmentDistance = c.segDist;
    rindDepth = c.rind;
}
