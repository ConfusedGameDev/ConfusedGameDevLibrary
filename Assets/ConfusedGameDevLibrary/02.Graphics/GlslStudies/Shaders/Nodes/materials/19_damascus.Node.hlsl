// GLSL Studies: Shader Graph node for materials/19_damascus (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/19_damascus.glsl (MIT). See Third Party Notices.md.
// The study is a 3D layer volume of pattern-welded steel. This node shows one ground flat of the
// billet: the face parallel to the long (x) and width (z) axes at depth y = Grind Depth, with U
// along the bar and V across it (bars centred on V = 0.5). It outputs the etch relief, the layer
// masks and upstream's etched-and-buffed finish (albedo, metal, roughness).
// Left out: bevels, chamfers and end faces (other cuts through the same volume) and the fields
// diffuse, soften and seamWidth, which stay at the upstream defaults.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/19_damascus.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_damascus_DamascusEtchSpec GlslStudies_Damascus_Spec(
    float layer, float nickel, float jitter, float wave, float waveScale,
    float twist, float twistVar, float bars, float barWidth, float flatten, float alternate, float stretch,
    float drawVar, float flattenVar, float seamVar, float forgeScale,
    float ladder, float ladderPeriod, float raindrop, float dropSpacing,
    float etch, float contrast, float polish, float decarb, float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    gs_materials_damascus_DamascusEtchSpec s = gs_materials_damascus_damascusEtchSpec();
    s.layer = clamp(layer, 0.002, 0.1);
    s.nickel = clamp(nickel, 0.05, 0.95);
    s.jitter = clamp(jitter, 0.0, 0.8);
    s.wave = clamp(wave, 0.0, 4.0);
    s.waveScale = clamp(waveScale, 0.01, 1.0);
    s.twist = clamp(twist, 0.0, 40.0);
    s.twistVar = clamp(twistVar, 0.0, 1.3);
    s.bars = clamp(round(bars), 1.0, 8.0);
    s.barWidth = clamp(barWidth, 0.02, 10.0);
    s.flatten = clamp(flatten, 0.25, 1.0);
    s.alternate = step(0.5, alternate);
    s.stretch = clamp(stretch, 1.0, 8.0);
    s.drawVar = clamp(drawVar, 0.0, 0.3);
    s.flattenVar = clamp(flattenVar, 0.0, 0.3);
    s.seamVar = clamp(seamVar, 0.0, 0.25);
    s.forgeScale = clamp(forgeScale, 0.03, 1.0);
    s.ladder = clamp(ladder, 0.0, 0.8);
    s.ladderPeriod = clamp(ladderPeriod, 0.02, 1.0);
    s.raindrop = clamp(raindrop, 0.0, 0.8);
    s.dropSpacing = clamp(dropSpacing, 0.03, 1.0);
    s.etch = clamp(etch, 0.0, 0.0008);
    s.contrast = clamp(contrast, 0.0, 1.0);
    s.polish = clamp(polish, 0.0, 1.0);
    s.decarb = clamp(decarb, 0.0, 1.0);
    s.seed = seed;
    return s;
}

// The ground flat: billet point for face coordinates q (x along the bar, z across, bars centred on z = 0).
gs_materials_damascus_DamascusEtch GlslStudies_Damascus_At(float2 q, float depth, float footprint,
                                                           gs_materials_damascus_DamascusEtchSpec s)
{
    return gs_materials_damascus_damascusEtchVolume(float3(q.x, depth, q.y), float3(0, 1, 0), float3(0, 1, 0),
                                                    footprint, s);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.damascus</sg:ProviderKey>
///     <sg:DisplayName>Damascus Etch</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Damascus Etch</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, damascus, pattern welded, steel, etch, blade, twist, ladder, raindrop, materials</sg:SearchTerms>
///     <sg:Tooltip>Pattern-welded steel on a flat ground through the 3D layer volume at Grind Depth: etch relief, layer masks and the etched-and-buffed finish (glsl-studies materials/19_damascus). U runs along the bar, V across it; world units of uv * Scale, upstream reads 1 unit = 100 mm. Bevels and end faces are not covered.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "grindDepth"><sg:DisplayName>Grind Depth</sg:DisplayName><sg:Range>-0.5, 0.5</sg:Range><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "layer"><sg:DisplayName>Layer Pair Thickness</sg:DisplayName><sg:Range>0.002, 0.1</sg:Range><sg:Default>0.012</sg:Default></paramhints>
/// <paramhints name = "nickel"><sg:DisplayName>Nickel Fraction</sg:DisplayName><sg:Range>0.05, 0.95</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Jitter</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "wave"><sg:DisplayName>Wave</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "waveScale"><sg:DisplayName>Wave Scale</sg:DisplayName><sg:Range>0.01, 1</sg:Range><sg:Default>0.035</sg:Default></paramhints>
/// <paramhints name = "twist"><sg:DisplayName>Twist (turns per unit)</sg:DisplayName><sg:Range>0, 40</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "twistVar"><sg:DisplayName>Twist Variation</sg:DisplayName><sg:Range>0, 1.3</sg:Range><sg:Default>1.1</sg:Default></paramhints>
/// <paramhints name = "bars"><sg:DisplayName>Bars</sg:DisplayName><sg:Range>1, 8</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "barWidth"><sg:DisplayName>Bar Width</sg:DisplayName><sg:Range>0.02, 10</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "flatten"><sg:DisplayName>Flatten</sg:DisplayName><sg:Range>0.25, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "alternate"><sg:DisplayName>Alternate Twist</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "stretch"><sg:DisplayName>Stretch</sg:DisplayName><sg:Range>1, 8</sg:Range><sg:Default>1.5</sg:Default></paramhints>
/// <paramhints name = "drawVar"><sg:DisplayName>Draw Variation</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "flattenVar"><sg:DisplayName>Flatten Variation</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "seamVar"><sg:DisplayName>Seam Variation</sg:DisplayName><sg:Range>0, 0.25</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "forgeScale"><sg:DisplayName>Forge Scale</sg:DisplayName><sg:Range>0.03, 1</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "ladder"><sg:DisplayName>Ladder</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "ladderPeriod"><sg:DisplayName>Ladder Period</sg:DisplayName><sg:Range>0.02, 1</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "raindrop"><sg:DisplayName>Raindrop</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "dropSpacing"><sg:DisplayName>Drop Spacing</sg:DisplayName><sg:Range>0.03, 1</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "etch"><sg:DisplayName>Etch Depth</sg:DisplayName><sg:Range>0, 0.0008</sg:Range><sg:Default>0.00018</sg:Default></paramhints>
/// <paramhints name = "contrast"><sg:DisplayName>Contrast</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.85</sg:Default></paramhints>
/// <paramhints name = "polish"><sg:DisplayName>Polish</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "decarb"><sg:DisplayName>Decarb Lines</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "footprint"><sg:DisplayName>Pixel Footprint</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0003</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo</sg:DisplayName></paramhints>
/// <paramhints name = "smoothness"><sg:DisplayName>Smoothness</sg:DisplayName></paramhints>
/// <paramhints name = "metallic"><sg:DisplayName>Metallic</sg:DisplayName></paramhints>
/// <paramhints name = "alloy"><sg:DisplayName>Nickel Mask</sg:DisplayName></paramhints>
/// <paramhints name = "seamMask"><sg:DisplayName>Layer Seam Mask</sg:DisplayName></paramhints>
/// <paramhints name = "weldMask"><sg:DisplayName>Bar Weld Mask</sg:DisplayName></paramhints>
/// <paramhints name = "decarbMask"><sg:DisplayName>Decarb Mask</sg:DisplayName></paramhints>
/// <paramhints name = "layerId"><sg:DisplayName>Layer ID</sg:DisplayName></paramhints>
/// <paramhints name = "layerDistance"><sg:DisplayName>Layer Distance</sg:DisplayName></paramhints>
/// <paramhints name = "barId"><sg:DisplayName>Bar ID</sg:DisplayName></paramhints>
/// <paramhints name = "orientation"><sg:DisplayName>Twist Angle (rad)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Damascus(
    float2 uv, float scale, float seed, float grindDepth,
    float layer, float nickel, float jitter, float wave, float waveScale,
    float twist, float twistVar, float bars, float barWidth, float flatten, float alternate, float stretch,
    float drawVar, float flattenVar, float seamVar, float forgeScale,
    float ladder, float ladderPeriod, float raindrop, float dropSpacing,
    float etch, float contrast, float polish, float decarb, float footprint,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float3 albedo, out float smoothness, out float metallic,
    out float alloy, out float seamMask, out float weldMask, out float decarbMask, out float layerId,
    out float layerDistance, out float barId, out float orientation)
{
    gs_materials_damascus_DamascusEtchSpec s = GlslStudies_Damascus_Spec(layer, nickel, jitter, wave, waveScale,
        twist, twistVar, bars, barWidth, flatten, alternate, stretch, drawVar, flattenVar, seamVar, forgeScale,
        ladder, ladderPeriod, raindrop, dropSpacing, etch, contrast, polish, decarb, seed);
    float2 q = float2(uv.x, uv.y - 0.5) * scale;
    float fp = max(footprint, 0.0);
    float e = max(normalStep, 1e-6);

    gs_materials_damascus_DamascusEtch r = GlslStudies_Damascus_At(q, grindDepth, fp, s);
    float hx = GlslStudies_Damascus_At(q + float2(e, 0), grindDepth, fp, s).h;
    float hy = GlslStudies_Damascus_At(q + float2(0, e), grindDepth, fp, s).h;
    gs_materials_damascus_DamascusEtchFinish f = gs_materials_damascus_damascusEtchFinish(r, s);

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    albedo = f.albedo;
    smoothness = 1.0 - saturate(f.rough);
    metallic = saturate(f.metal);
    alloy = r.alloy;
    seamMask = r.seam;
    weldMask = r.weld;
    decarbMask = r.decarb;
    layerId = r.id;
    layerDistance = r.layer;
    barId = r.bar;
    orientation = r.orientation;
}
