// GLSL Studies: Shader Graph node for materials/18_dew (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/18_dew.glsl (MIT). See Third Party Notices.md.
// One scatter layer of sessile drops on a flat leaf (the uv plane, attachment normal = +Z of the
// tangent frame), built with upstream's dewScatter* placement and dewShape geometry. Height is the
// top of the drop above the leaf, read from upstream's section profile (disc of radius c swept by
// a circle of radius rho centred at height zc) at upstream's wobble-scaled radius. The lens optics
// use upstream's dewTrace with a fixed top-down view (rd = straight down) and dewCaustic with a
// directional light given by two angles.
// Left out: curved / tilted leaves (caller frames, downhill roll, boundary and vein attraction),
// sag, sink, multiple size layers with clash rejection, and the raymarched 3D drop.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/18_dew.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_dew_DewScatterSpec GlslStudies_Dew_Spec(
    float cell, float rMin, float rMax, float sizeSkew, float density, float theta, float thetaVar,
    float capLength, float hysteresis, float gap, float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    // veinBias, roll, sag and margin keep the upstream defaults (they need caller fields or a tilt).
    gs_materials_dew_DewScatterSpec s = gs_materials_dew_dewScatterSpec();
    s.cell = max(cell, 1e-3);
    s.rMin = clamp(rMin, 0.0, 1.0);
    s.rMax = clamp(rMax, s.rMin, 1.0);
    s.sizeSkew = clamp(sizeSkew, 0.2, 6.0);
    s.density = clamp(density, 0.0, 1.0);
    s.theta = clamp(theta, 0.05, 3.09);
    s.thetaVar = clamp(thetaVar, 0.0, 0.5);
    s.capLength = max(capLength, 0.0);
    s.hysteresis = clamp(hysteresis, 0.0, 0.3);
    s.gap = max(gap, 0.0);
    s.seed = seed;
    return s;
}

// The drop of the scatter cell containing leaf point x (drops never leave their cell, so it is the
// only candidate). exists = 0 when the cell is empty.
gs_materials_dew_DewShape GlslStudies_Dew_ShapeAt(float2 x, gs_materials_dew_DewScatterSpec ss,
                                                  out float exists, out float id, out float sphereRadius,
                                                  out gs_materials_dew_DewSpec ds)
{
    gs_materials_dew_DewCell cell = gs_materials_dew_dewScatterCell(x, ss);
    gs_materials_dew_DewSeed k = gs_materials_dew_dewScatterSeed(cell, ss);
    gs_materials_dew_dewScatterPlace(k, cell, float2(0, 0), 0.0, ss);
    // Flat unbounded leaf: boundary far inside, attraction 1.
    gs_materials_dew_dewScatterAccept(k, -1e3, 1.0, ss);
    exists = k.keep;
    id = k.id;
    sphereRadius = gs_materials_dew_dewSphereRadius(max(k.a, 1e-5), k.theta);
    ds = make_gs_materials_dew_DewSpec(float3(k.c.x, 0.0, k.c.y), float3(0, 1, 0), float3(1, 0, 0),
                                       ss.capLength, ss.hysteresis, 0.0, 0.0, k.id);
    return gs_materials_dew_dewShape(sphereRadius, k.theta, ds);
}

// Top of the drop above leaf point x (0 off the drop), from upstream's section profile.
float GlslStudies_Dew_Top(gs_materials_dew_DewShape sh, float exists, float2 x)
{
    float3 q;
    float r;
    gs_materials_dew_dewShapeDist(sh, float3(x.x, 0.0, x.y), q, r);
    float rMaxPlan = sh.theta > 1.57079632679 ? sh.c + sh.rho : sh.a;   // beads overhang their contact line
    float dr = max(r - sh.c, 0.0);
    float z = sh.zc + sqrt(max(sh.rho * sh.rho - dr * dr, 0.0));
    return exists * step(r, rMaxPlan) * max(z, 0.0);
}

float GlslStudies_Dew_TopAt(float2 x, gs_materials_dew_DewScatterSpec ss)
{
    float exists, id, sr;
    gs_materials_dew_DewSpec ds;
    gs_materials_dew_DewShape sh = GlslStudies_Dew_ShapeAt(x, ss, exists, id, sr, ds);
    return GlslStudies_Dew_Top(sh, exists, x);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.dew</sg:ProviderKey>
///     <sg:DisplayName>Dew Drops</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Dew Drops</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, dew, drop, droplet, water, sessile, lens, caustic, refraction, materials</sg:SearchTerms>
///     <sg:Tooltip>One layer of sessile water drops scattered on a flat leaf: drop height, masks, top-down lens refraction offset (add it to the leaf UV position in uv * Scale units) and sun shadow / caustic factor (glsl-studies materials/18_dew). World units of uv * Scale, upstream reads 1 unit = 40 mm. Fixed straight-down view; curved leaves, sag and multi-layer scatter are not covered.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "cell"><sg:DisplayName>Cell Size</sg:DisplayName><sg:Range>0.02, 1</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "rMin"><sg:DisplayName>Radius Min</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "rMax"><sg:DisplayName>Radius Max</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "sizeSkew"><sg:DisplayName>Size Skew</sg:DisplayName><sg:Range>0.2, 6</sg:Range><sg:Default>2.5</sg:Default></paramhints>
/// <paramhints name = "density"><sg:DisplayName>Density</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "theta"><sg:DisplayName>Contact Angle (rad)</sg:DisplayName><sg:Range>0.3, 2.9</sg:Range><sg:Default>1.833</sg:Default></paramhints>
/// <paramhints name = "thetaVar"><sg:DisplayName>Contact Angle Spread (rad)</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "capLength"><sg:DisplayName>Capillary Length</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.068</sg:Default></paramhints>
/// <paramhints name = "hysteresis"><sg:DisplayName>Hysteresis</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "gap"><sg:DisplayName>Gap</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "lightAngle"><sg:DisplayName>Light Azimuth (rad)</sg:DisplayName><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "lightElevation"><sg:DisplayName>Light Elevation (rad)</sg:DisplayName><sg:Range>0.05, 1.5708</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "dropMask"><sg:DisplayName>Drop Mask</sg:DisplayName></paramhints>
/// <paramhints name = "contactMask"><sg:DisplayName>Contact Line Mask</sg:DisplayName></paramhints>
/// <paramhints name = "dropId"><sg:DisplayName>Drop ID</sg:DisplayName></paramhints>
/// <paramhints name = "dropLocal"><sg:DisplayName>Drop Local Position</sg:DisplayName></paramhints>
/// <paramhints name = "heightNorm"><sg:DisplayName>Height (0..1 of Drop)</sg:DisplayName></paramhints>
/// <paramhints name = "flatness"><sg:DisplayName>Flatness</sg:DisplayName></paramhints>
/// <paramhints name = "refractOffset"><sg:DisplayName>Refraction Offset</sg:DisplayName></paramhints>
/// <paramhints name = "transmission"><sg:DisplayName>Transmission</sg:DisplayName></paramhints>
/// <paramhints name = "fresnel"><sg:DisplayName>Fresnel</sg:DisplayName></paramhints>
/// <paramhints name = "caustic"><sg:DisplayName>Caustic</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Dew(
    float2 uv, float scale, float seed,
    float cell, float rMin, float rMax, float sizeSkew, float density, float theta, float thetaVar,
    float capLength, float hysteresis, float gap, float lightAngle, float lightElevation,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float dropMask, out float contactMask, out float dropId,
    out float2 dropLocal, out float heightNorm, out float flatness, out float2 refractOffset,
    out float transmission, out float fresnel, out float caustic)
{
    gs_materials_dew_DewScatterSpec ss = GlslStudies_Dew_Spec(cell, rMin, rMax, sizeSkew, density, theta, thetaVar,
        capLength, hysteresis, gap, seed);
    float2 x = uv * scale;
    float e = max(normalStep, 1e-6);

    float exists, id, sr;
    gs_materials_dew_DewSpec ds;
    gs_materials_dew_DewShape sh = GlslStudies_Dew_ShapeAt(x, ss, exists, id, sr, ds);
    float h = GlslStudies_Dew_Top(sh, exists, x);
    float hx = GlslStudies_Dew_TopAt(x + float2(e, 0), ss);
    float hy = GlslStudies_Dew_TopAt(x + float2(0, e), ss);

    // Masks from upstream's dewCap at the leaf point under the pixel.
    gs_materials_dew_DewDrop drop = gs_materials_dew_dewCap(float3(x.x, 0.0, x.y), sr, sh.theta, ds);
    float inside = step(1e-7, h);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    dropMask = inside;
    contactMask = exists * drop.contact;
    dropId = exists * id;
    dropLocal = exists * drop.local.xy;
    heightNorm = h / max(drop.capH, 1e-6);
    flatness = exists * drop.flatness;

    // Lens: straight-down view ray entering the drop at its top surface above the pixel.
    refractOffset = float2(0, 0);
    transmission = 1.0;
    fresnel = 0.0;
    float3 leafPoint = float3(x.x, 0.0, x.y);
    if (inside > 0.5)
    {
        float3 ps = float3(x.x, h, x.y);
        gs_materials_dew_DewOptics o = gs_materials_dew_dewTrace(sh, ps, gs_materials_dew_dewShapeNormal(sh, ps), float3(0, -1, 0));
        transmission = o.throughput;
        fresnel = o.entryF;
        if (o.onLeaf > 0.5)
        {
            refractOffset = o.foot.xz - x;
            leafPoint = float3(o.foot.x, 0.0, o.foot.z);
        }
    }

    // Sun shadow and focused spot of this cell's drop on the leaf point that is seen.
    float el = clamp(lightElevation, 0.05, 1.5708);
    float3 L = float3(cos(el) * cos(lightAngle), sin(el), cos(el) * sin(lightAngle));
    caustic = exists > 0.5 ? gs_materials_dew_dewCaustic(sh, leafPoint, L) : 1.0;
}
