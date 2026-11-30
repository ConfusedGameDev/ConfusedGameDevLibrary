// GLSL Studies: Shader Graph node for materials/15_leather (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/15_leather.glsl (MIT). See Third Party Notices.md.
// The grain layer only: tooling (cuts, stamps, creases) needs caller-supplied distance fields and
// is not exposed on this node.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/15_leather.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_leather_LeatherSpec GlslStudies_Leather_Spec(
    float directionAngle, float flow, float grain, float valley, float jitter, float dome,
    float zone, float zoneScale, float looseScale, float follicle, float density, float groupSize,
    float poreSize, float slant, float wrinkle, float wrinkleSpacing, float fat, float footprint, float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    return make_gs_materials_leather_LeatherSpec(
        float2(cos(directionAngle), sin(directionAngle)),
        clamp(flow, 0.0, 1.0), clamp(grain, 0.0, 2.0), clamp(valley, 0.08, 0.4), clamp(jitter, 0.0, 0.85),
        clamp(dome, 0.0, 1.0), clamp(zone, 0.0, 1.0), clamp(zoneScale, 10.0, 200.0), clamp(looseScale, 1.0, 2.5),
        clamp(follicle, 0.0, 2.0), clamp(density, 0.0, 1.0), clamp(groupSize, 1.0, 3.0), clamp(poreSize, 0.04, 0.14),
        clamp(slant, 0.0, 1.0),
        clamp(wrinkle, 0.0, 2.0), clamp(wrinkleSpacing, 6.0, 60.0), clamp(fat, 0.0, 2.0),
        max(footprint, 0.0), seed);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.leather</sg:ProviderKey>
///     <sg:DisplayName>Leather Grain</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Leather Grain</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, leather, hide, grain, pebble, follicle, materials</sg:SearchTerms>
///     <sg:Tooltip>Full-grain cowhide: pebbled grain, follicle pits and growth wrinkles (glsl-studies materials/15_leather). Units are world units of uv * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "grainSize"><sg:DisplayName>Grain Size</sg:DisplayName><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "stretch"><sg:DisplayName>Stretch</sg:DisplayName><sg:Range>0.5, 3</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "directionAngle"><sg:DisplayName>Hair Direction (rad)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "flow"><sg:DisplayName>Flow</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "grain"><sg:DisplayName>Grain</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "valley"><sg:DisplayName>Valley</sg:DisplayName><sg:Range>0.08, 0.4</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Jitter</sg:DisplayName><sg:Range>0, 0.85</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "dome"><sg:DisplayName>Dome</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "zone"><sg:DisplayName>Loose Zone</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "zoneScale"><sg:DisplayName>Zone Scale</sg:DisplayName><sg:Range>10, 200</sg:Range><sg:Default>45</sg:Default></paramhints>
/// <paramhints name = "looseScale"><sg:DisplayName>Loose Scale</sg:DisplayName><sg:Range>1, 2.5</sg:Range><sg:Default>1.7</sg:Default></paramhints>
/// <paramhints name = "follicle"><sg:DisplayName>Follicle</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "density"><sg:DisplayName>Follicle Density</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.65</sg:Default></paramhints>
/// <paramhints name = "groupSize"><sg:DisplayName>Group Size</sg:DisplayName><sg:Range>1, 3</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "poreSize"><sg:DisplayName>Pore Size</sg:DisplayName><sg:Range>0.04, 0.14</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "slant"><sg:DisplayName>Slant</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "wrinkle"><sg:DisplayName>Wrinkle</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "wrinkleSpacing"><sg:DisplayName>Wrinkle Spacing</sg:DisplayName><sg:Range>6, 60</sg:Range><sg:Default>16</sg:Default></paramhints>
/// <paramhints name = "fat"><sg:DisplayName>Fat Wrinkles</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "footprint"><sg:DisplayName>Pixel Footprint</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "follicleMask"><sg:DisplayName>Follicle Mask</sg:DisplayName></paramhints>
/// <paramhints name = "grainMask"><sg:DisplayName>Grain Mask</sg:DisplayName></paramhints>
/// <paramhints name = "valleyMask"><sg:DisplayName>Valley Mask</sg:DisplayName></paramhints>
/// <paramhints name = "wrinkleMask"><sg:DisplayName>Wrinkle Mask</sg:DisplayName></paramhints>
/// <paramhints name = "cellId"><sg:DisplayName>Cell ID</sg:DisplayName></paramhints>
/// <paramhints name = "zoneMask"><sg:DisplayName>Zone Mask</sg:DisplayName></paramhints>
/// <paramhints name = "lodRoughness"><sg:DisplayName>LOD Roughness</sg:DisplayName></paramhints>
/// <paramhints name = "hairTangent"><sg:DisplayName>Hair Tangent</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Leather(
    float2 uv, float scale, float seed, float grainSize, float stretch, float directionAngle,
    float flow, float grain, float valley, float jitter, float dome,
    float zone, float zoneScale, float looseScale,
    float follicle, float density, float groupSize, float poreSize, float slant,
    float wrinkle, float wrinkleSpacing, float fat, float footprint,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float follicleMask, out float grainMask, out float valleyMask,
    out float wrinkleMask, out float cellId, out float zoneMask, out float lodRoughness, out float2 hairTangent)
{
    gs_materials_leather_LeatherSpec s = GlslStudies_Leather_Spec(directionAngle, flow, grain, valley, jitter, dome,
        zone, zoneScale, looseScale, follicle, density, groupSize, poreSize, slant, wrinkle, wrinkleSpacing, fat,
        footprint, seed);
    float gs = max(grainSize, 1e-4);
    float st = clamp(stretch, 0.5, 3.0);
    float2 p = uv * scale;
    float e = max(normalStep, 1e-6);

    gs_materials_leather_LeatherGrain g = gs_materials_leather_leatherGrain(p, gs, st, s);
    float hx = gs_materials_leather_leatherGrain(p + float2(e, 0), gs, st, s).h;
    float hy = gs_materials_leather_leatherGrain(p + float2(0, e), gs, st, s).h;

    height = g.h;
    normalTS = GlslStudies_NormalFromHeights(g.h, hx, hy, e, normalStrength);
    follicleMask = g.follicle;
    grainMask = g.grain;
    valleyMask = g.valley;
    wrinkleMask = g.wrinkle;
    cellId = g.cellId;
    zoneMask = g.zone;
    lodRoughness = g.lodRough;
    hairTangent = g.tangent;
}
