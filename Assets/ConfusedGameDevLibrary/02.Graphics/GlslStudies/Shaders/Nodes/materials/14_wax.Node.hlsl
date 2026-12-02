// GLSL Studies: Shader Graph node for materials/14_wax (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/14_wax.glsl (MIT). See Third Party Notices.md.
// The study is a 3D distance field of a whole burning pillar candle. This node unwraps the candle's
// side wall: U is the azimuth (one full turn per uv * Scale unit, so it tiles in U), V is the height
// (0 = base, 1 = the original top). The field is sampled on the stock cylinder r = Radius and
// height = -distance, i.e. the first-order relief of the drips, beads, rim and spout notches over
// the wall. Left out: the crater interior (melt pool, bowl), the wick, the flame, the puddle beyond
// the candle foot and the translucency helpers (they need a 3D view or a ray).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/14_wax.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_wax_WaxRunoffSpec GlslStudies_Wax_Spec(
    float burn, float poolDepth, float wall, float wallVar, float rise, float riseVar, float curl,
    float spouts, float passes, float reach, float width, float thick, float bead, float meander,
    float puddle, float puddleThick, float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    // Wick, flame and extinction keep the upstream defaults: they are not visible on the wall.
    gs_materials_wax_WaxRunoffSpec s = gs_materials_wax_waxRunoffSpec();
    s.burn = clamp(burn, 0.0, 2.0);
    s.poolDepth = clamp(poolDepth, 0.0, 0.4);
    s.wall = clamp(wall, 0.03, 0.3);
    s.wallVar = clamp(wallVar, 0.0, 0.8);
    s.rise = clamp(rise, 0.0, 0.8);
    s.riseVar = clamp(riseVar, 0.0, 1.0);
    s.curl = clamp(curl, 0.0, 1.0);
    s.spouts = clamp(spouts, 0.0, 6.0);
    s.passes = clamp(passes, 0.0, 3.0);
    s.reach = clamp(reach, 0.0, 1.5);
    s.width = clamp(width, 0.0, 0.15);
    s.thick = clamp(thick, 0.0, 0.1);
    s.bead = clamp(bead, 0.0, 0.2);
    s.meander = clamp(meander, 0.0, 0.15);
    s.puddle = clamp(puddle, 0.0, 2.0);
    s.puddleThick = clamp(puddleThick, 0.0, 0.1);
    s.seed = seed;
    return s;
}

// Candle-space point on the stock cylinder for unwrapped wall coordinates (arc length a, height y).
float3 GlslStudies_Wax_WallPoint(float a, float y, float R)
{
    float th = a / R;
    return float3(R * cos(th), y, R * sin(th));
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.wax</sg:ProviderKey>
///     <sg:DisplayName>Wax Runoff (Candle Wall)</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Wax Runoff (Candle Wall)</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, wax, candle, drip, runoff, bead, paraffin, melt, materials</sg:SearchTerms>
///     <sg:Tooltip>Unwrapped side wall of a burning pillar candle: drips, terminal beads, eroded rim and spout notches as relief over the stock cylinder (glsl-studies materials/14_wax). U is one turn of azimuth, V is base to original top; lengths are in Radius units. Pool interior, wick, flame and translucency are not covered.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "run"><sg:DisplayName>Burn Time</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Radius</sg:DisplayName><sg:Range>0.05, 2</sg:Range><sg:Default>0.36</sg:Default></paramhints>
/// <paramhints name = "candleHeight"><sg:DisplayName>Candle Height</sg:DisplayName><sg:Range>0.1, 6</sg:Range><sg:Default>1.15</sg:Default></paramhints>
/// <paramhints name = "burn"><sg:DisplayName>Burn Drop</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "poolDepth"><sg:DisplayName>Pool Depth</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.16</sg:Default></paramhints>
/// <paramhints name = "wall"><sg:DisplayName>Rim Wall</sg:DisplayName><sg:Range>0.03, 0.3</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "wallVar"><sg:DisplayName>Wall Variation</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "rise"><sg:DisplayName>Rim Rise</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.36</sg:Default></paramhints>
/// <paramhints name = "riseVar"><sg:DisplayName>Rise Variation</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "curl"><sg:DisplayName>Rim Curl</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "spouts"><sg:DisplayName>Spouts</sg:DisplayName><sg:Range>0, 6</sg:Range><sg:Default>5</sg:Default></paramhints>
/// <paramhints name = "passes"><sg:DisplayName>Passes</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "reach"><sg:DisplayName>Reach</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Track Width</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.09</sg:Default></paramhints>
/// <paramhints name = "thick"><sg:DisplayName>Track Thickness</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "bead"><sg:DisplayName>Bead</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "meander"><sg:DisplayName>Meander</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "puddle"><sg:DisplayName>Puddle Spread</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>1.1</sg:Default></paramhints>
/// <paramhints name = "puddleThick"><sg:DisplayName>Puddle Thickness</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.045</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "drip"><sg:DisplayName>Drip Relief</sg:DisplayName></paramhints>
/// <paramhints name = "beadMask"><sg:DisplayName>Bead Mask</sg:DisplayName></paramhints>
/// <paramhints name = "rimMask"><sg:DisplayName>Rim Mask</sg:DisplayName></paramhints>
/// <paramhints name = "puddleMask"><sg:DisplayName>Puddle Mask</sg:DisplayName></paramhints>
/// <paramhints name = "poolMask"><sg:DisplayName>Liquid Mask</sg:DisplayName></paramhints>
/// <paramhints name = "age"><sg:DisplayName>Age</sg:DisplayName></paramhints>
/// <paramhints name = "dripId"><sg:DisplayName>Drip ID</sg:DisplayName></paramhints>
/// <paramhints name = "dripLength"><sg:DisplayName>Drip Arc Length</sg:DisplayName></paramhints>
/// <paramhints name = "thickness"><sg:DisplayName>Thickness</sg:DisplayName></paramhints>
/// <paramhints name = "flowDir"><sg:DisplayName>Flow Direction</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Wax(
    float2 uv, float scale, float seed, float run, float radius, float candleHeight,
    float burn, float poolDepth, float wall, float wallVar, float rise, float riseVar, float curl,
    float spouts, float passes, float reach, float width, float thick, float bead, float meander,
    float puddle, float puddleThick,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float drip, out float beadMask, out float rimMask,
    out float puddleMask, out float poolMask, out float age, out float dripId, out float dripLength,
    out float thickness, out float2 flowDir)
{
    gs_materials_wax_WaxRunoffSpec s = GlslStudies_Wax_Spec(burn, poolDepth, wall, wallVar, rise, riseVar, curl,
        spouts, passes, reach, width, thick, bead, meander, puddle, puddleThick, seed);
    float R = clamp(radius, 0.05, 2.0);
    float H = clamp(candleHeight, 0.1, 6.0);
    float t = clamp(run, 0.0, 1.0);
    float e = max(normalStep, 1e-5);

    // Unwrapped wall: a = arc length round the candle (one turn per unit of uv * scale), y = height.
    float2 q = uv * scale;
    float a = q.x * 6.28318530718 * R;
    float y = q.y * H;

    gs_materials_wax_WaxRunoff r = gs_materials_wax_waxRunoff(GlslStudies_Wax_WallPoint(a, y, R), R, H, t, s);
    float hx = -gs_materials_wax_waxRunoff(GlslStudies_Wax_WallPoint(a + e, y, R), R, H, t, s).d;
    float hy = -gs_materials_wax_waxRunoff(GlslStudies_Wax_WallPoint(a, y + e, R), R, H, t, s).d;

    height = -r.d;
    normalTS = GlslStudies_NormalFromHeights(height, hx, hy, e, normalStrength);
    drip = r.drip;
    beadMask = r.bead;
    rimMask = r.rim;
    puddleMask = r.puddle;
    poolMask = r.pool;
    age = r.age;
    dripId = r.dripId;
    dripLength = r.dripS;
    thickness = r.thick;
    // Candle-space flow tangent expressed in the unwrapped wall frame (U = azimuth, V = up).
    float th = a / R;
    flowDir = float2(dot(r.flow.xz, float2(-sin(th), cos(th))), r.flow.y);
}
