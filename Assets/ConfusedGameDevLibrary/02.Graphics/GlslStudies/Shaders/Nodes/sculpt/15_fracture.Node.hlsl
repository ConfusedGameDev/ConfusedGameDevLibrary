// GLSL Studies: Shader Graph node for sculpt/15_fracture (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/15_fracture.glsl (MIT). See Third Party Notices.md.
// fractureShard() + fractureCut() cut a caller's base SDF into thrown Voronoi shards. The node hosts
// them on a flat slab: the base is the half-space z <= 0, the impact sits on its surface at the
// centre of the uv square (plus Impact X/Y), and the explosion origin lies Cone Radius below the
// impact, so the radial lookup sphere touches the slab there. The operator is evaluated on the
// stock surface (z = 0) and Height = -(returned distance): a first-order displacement, so thrown
// shards read as raised plateaus with bevelled sides and cracks as shallow grooves (no undercuts,
// no true parallax of tilted shards). fractureDebris (loose splinters) is not included.
// Heavy: three evaluations of a multi-level Voronoi search per pixel. Bake it.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/15_fracture.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_fracture_FractureSpec GlslStudies_Fracture_Spec(
    float size, float jitter, float levels, float refine, float refineRadius, float3 impact, float cone,
    float coneRadius, float explode, float falloff, float spin, float gap, float conchoidal, float rough,
    float chip)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    float sizeC = max(size, 0.05);
    float radC = max(coneRadius, 0.1);
    return make_gs_sculpt_fracture_FractureSpec(
        sizeC, clamp(jitter, 0.0, 1.0), (int)clamp(round(levels), 1.0, 3.0), clamp(refine, 0.2, 1.0),
        max(refineRadius, 0.0), impact, impact - float3(0.0, 0.0, radC), step(0.5, cone), radC,
        clamp(explode, 0.0, 0.5 * radC), max(falloff, 1e-3), clamp(spin, 0.0, 1.5),
        clamp(gap, 0.0, 0.25 * sizeC), clamp(conchoidal, 0.0, 0.15), max(rough, 0.0), max(chip, 0.0),
        0.0, 0.022);
}

// Height of the fractured slab over the plane point p (z = 0 is the unbroken skin).
float GlslStudies_Fracture_At(float3 p, gs_sculpt_fracture_FractureSpec s, out gs_sculpt_fracture_Fracture f)
{
    gs_sculpt_fracture_FractureShard sh = gs_sculpt_fracture_fractureShard(p, s);
    float3 q = gs_sculpt_fracture_fractureLocal(p, sh);
    float3 qn = gs_sculpt_fracture_fractureLocalNext(sh);
    f = gs_sculpt_fracture_fractureCut(q.z, qn.z, q, sh, s);
    return -f.d;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.fracture</sg:ProviderKey>
///     <sg:DisplayName>Fracture</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Fracture</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, fracture, voronoi, shatter, shards, crack, impact, broken, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Voronoi fracture of a flat slab hit at the centre of the uv square: graded shards thrown outward, cracks, conchoidal faces and rim chips (glsl-studies sculpt/15_fracture). First-order relief (no undercuts, no debris); lengths in units of uv * Scale. Heavy: bake it.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "impactX"><sg:DisplayName>Impact X</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "impactY"><sg:DisplayName>Impact Y</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "size"><sg:DisplayName>Shard Size</sg:DisplayName><sg:Range>0.05, 2</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Jitter</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.85</sg:Default></paramhints>
/// <paramhints name = "levels"><sg:DisplayName>Levels</sg:DisplayName><sg:Range>1, 3</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "refine"><sg:DisplayName>Refine Ratio</sg:DisplayName><sg:Range>0.2, 1</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "refineRadius"><sg:DisplayName>Refine Radius</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "cone"><sg:DisplayName>Radial Cells</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "coneRadius"><sg:DisplayName>Cone Radius (Origin Depth)</sg:DisplayName><sg:Range>0.1, 8</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "explode"><sg:DisplayName>Explode</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "falloff"><sg:DisplayName>Falloff</sg:DisplayName><sg:Range>0.05, 3</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "spin"><sg:DisplayName>Spin (rad)</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "gap"><sg:DisplayName>Gap</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.018</sg:Default></paramhints>
/// <paramhints name = "conchoidal"><sg:DisplayName>Conchoidal</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "rough"><sg:DisplayName>Roughness Grain</sg:DisplayName><sg:Range>0, 0.02</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "chip"><sg:DisplayName>Rim Chip</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "shardId"><sg:DisplayName>Shard ID</sg:DisplayName></paramhints>
/// <paramhints name = "wall"><sg:DisplayName>Wall Distance</sg:DisplayName></paramhints>
/// <paramhints name = "impactDistance"><sg:DisplayName>Impact Distance</sg:DisplayName></paramhints>
/// <paramhints name = "interior"><sg:DisplayName>Interior Mask</sg:DisplayName></paramhints>
/// <paramhints name = "level"><sg:DisplayName>Level</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Fracture(
    float2 uv, float scale, float seed, float impactX, float impactY,
    float size, float jitter, float levels, float refine, float refineRadius, float cone, float coneRadius,
    float explode, float falloff, float spin, float gap, float conchoidal, float rough, float chip,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float shardId, out float wall, out float impactDistance,
    out float interior, out float level)
{
    // The seed translates the whole set-up (point, impact, origin) through the cell lattice.
    float3 so = float3(GlslStudies_SeedOffset(seed), 0.0);
    gs_sculpt_fracture_FractureSpec s = GlslStudies_Fracture_Spec(size, jitter, levels, refine, refineRadius,
        float3(impactX, impactY, 0.0) + so, cone, coneRadius, explode, falloff, spin, gap, conchoidal, rough, chip);
    float3 p = float3((uv - 0.5) * scale, 0.0) + so;
    float e = max(normalStep, 1e-5);

    gs_sculpt_fracture_Fracture f, fx, fy;
    float h = GlslStudies_Fracture_At(p, s, f);
    float hx = GlslStudies_Fracture_At(p + float3(e, 0, 0), s, fx);
    float hy = GlslStudies_Fracture_At(p + float3(0, e, 0), s, fy);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    shardId = f.id;
    wall = f.wall;
    impactDistance = f.impact;
    interior = f.interior;
    level = f.level;
}
