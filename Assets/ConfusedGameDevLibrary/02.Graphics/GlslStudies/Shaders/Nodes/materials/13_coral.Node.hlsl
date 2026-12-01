// GLSL Studies: Shader Graph node for materials/13_coral (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/13_coral.glsl (MIT). See Third Party Notices.md.
// The staghorn colony is a 3D distance field with no 2D surface function, so the node shows a vertical
// SECTION of it: coralFork(p, 1, growth, spec) on the plane through the colony axis that contains stem 0
// (rotated by Section Angle, shifted by Slice along the plane normal). Section coordinates: U outward
// along stem 0, V up, (uv - (0.35, 0.05)) * scale, 1 unit = 10 cm (upstream scale = 1).
// Height = max(-distance, 0): the depth inside the section (branch axes are ridges, corallites show on
// the outline), 0 outside the colony. Albedo / Smoothness / Fuzz are upstream's coralForkLook.
// Left out: the raymarched 3D colony itself (branches outside the section plane are only seen where they
// cross it), the encrusting base on a substrate (coralForkOn), the clearance diagnostics; pipe, septa,
// crowd, web, crust and rootRadius stay at upstream defaults. Heavy: 3 full colony evaluations per pixel.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/13_coral.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_coral_CoralForkSpec GlslStudies_Coral_Spec(
    float stems, float laterals, float angle, float angleJitter, float sector, float lean, float upturn,
    float stemLength, float lateralLength, float budLength, float tipRadius, float taper,
    float axialRadius, float axialCalice, float axialLength,
    float density, float coralliteRadius, float protrude, float tilt, float lip, float immature, float wear,
    float jitter, float bleach, float seed)
{
    // Start from the upstream defaults and overwrite the exposed fields, clamped to the documented ranges
    // (Shader Graph does not enforce slider ranges in code).
    gs_materials_coral_CoralForkSpec s = gs_materials_coral_coralForkSpec();
    s.stems = clamp(floor(stems + 0.5), 1.0, 4.0);
    s.laterals = clamp(floor(laterals + 0.5), 0.0, 3.0);
    s.angle = clamp(angle, 55.0, 90.0);
    s.angleJitter = clamp(angleJitter, 0.0, 15.0);
    s.sector = clamp(sector, 0.0, 1.0);
    s.lean = clamp(lean, 0.0, 30.0);
    s.upturn = clamp(upturn, 0.0, 1.0);
    s.height = clamp(stemLength, 8.0, 16.0);
    s.lateralLength = clamp(lateralLength, 2.0, 6.0);
    s.budLength = clamp(budLength, 0.0, 3.0);
    s.tipRadius = clamp(tipRadius, 0.25, 0.6);
    s.taper = clamp(taper, 0.0, 0.1);
    s.axialRadius = clamp(axialRadius, 0.1, min(0.3, s.tipRadius));
    s.axialCalice = clamp(axialCalice, 0.0, min(0.15, 0.5 * s.axialRadius));
    s.axialLength = clamp(axialLength, 0.3, 1.5);
    s.density = clamp(density, 0.0, 20.0);
    s.coralliteRadius = clamp(coralliteRadius, 0.0, 0.12);
    s.protrude = clamp(protrude, 0.0, 0.3);
    s.tilt = clamp(tilt, 0.0, 60.0);
    s.lip = clamp(lip, 0.0, 1.0);
    s.immature = clamp(immature, 0.5, 4.0);
    s.wear = clamp(wear, 0.0, 1.0);
    s.jitter = clamp(jitter, 0.0, 0.5);
    s.bleach = clamp(bleach, 0.0, 1.0);
    s.seed = seed;
    return s;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.coral</sg:ProviderKey>
///     <sg:DisplayName>Staghorn Coral Section</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Staghorn Coral Section</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, coral, staghorn, acropora, corallite, branch, reef, materials</sg:SearchTerms>
///     <sg:Tooltip>Staghorn coral colony cut by the vertical plane through stem 0: branching skeleton with axial and radial corallites, tissue colour (glsl-studies materials/13_coral). U runs outward, V up, 1 unit of uv * Scale = 10 cm; spec lengths are cm, angles degrees. Height is the depth inside the section, 0 outside; the full 3D colony is not raymarched, branches off the plane only appear where they cross it. Heavy.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1.6</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "sectionAngle"><sg:DisplayName>Section Angle (rad)</sg:DisplayName><sg:Range>-3.1416, 3.1416</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "growth"><sg:DisplayName>Growth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "stems"><sg:DisplayName>Stems</sg:DisplayName><sg:Range>1, 4</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "laterals"><sg:DisplayName>Laterals</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "angle"><sg:DisplayName>Branch Angle (deg)</sg:DisplayName><sg:Range>55, 90</sg:Range><sg:Default>70</sg:Default></paramhints>
/// <paramhints name = "angleJitter"><sg:DisplayName>Angle Jitter (deg)</sg:DisplayName><sg:Range>0, 15</sg:Range><sg:Default>8</sg:Default></paramhints>
/// <paramhints name = "sector"><sg:DisplayName>Sector</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "lean"><sg:DisplayName>Lean (deg)</sg:DisplayName><sg:Range>0, 30</sg:Range><sg:Default>20</sg:Default></paramhints>
/// <paramhints name = "upturn"><sg:DisplayName>Upturn</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.65</sg:Default></paramhints>
/// <paramhints name = "stemLength"><sg:DisplayName>Stem Length (cm)</sg:DisplayName><sg:Range>8, 16</sg:Range><sg:Default>15</sg:Default></paramhints>
/// <paramhints name = "lateralLength"><sg:DisplayName>Lateral Length (cm)</sg:DisplayName><sg:Range>2, 6</sg:Range><sg:Default>5.6</sg:Default></paramhints>
/// <paramhints name = "budLength"><sg:DisplayName>Bud Length (cm)</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>2.2</sg:Default></paramhints>
/// <paramhints name = "tipRadius"><sg:DisplayName>Tip Radius (cm)</sg:DisplayName><sg:Range>0.25, 0.6</sg:Range><sg:Default>0.33</sg:Default></paramhints>
/// <paramhints name = "taper"><sg:DisplayName>Taper</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.03</sg:Default></paramhints>
/// <paramhints name = "axialRadius"><sg:DisplayName>Axial Radius (cm)</sg:DisplayName><sg:Range>0.1, 0.3</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "axialCalice"><sg:DisplayName>Axial Calice (cm)</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "axialLength"><sg:DisplayName>Axial Length (cm)</sg:DisplayName><sg:Range>0.3, 1.5</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "density"><sg:DisplayName>Corallite Density (per cm2)</sg:DisplayName><sg:Range>0, 20</sg:Range><sg:Default>12</sg:Default></paramhints>
/// <paramhints name = "coralliteRadius"><sg:DisplayName>Corallite Radius (cm)</sg:DisplayName><sg:Range>0, 0.12</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "protrude"><sg:DisplayName>Protrusion (cm)</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.16</sg:Default></paramhints>
/// <paramhints name = "tilt"><sg:DisplayName>Tilt (deg)</sg:DisplayName><sg:Range>0, 60</sg:Range><sg:Default>40</sg:Default></paramhints>
/// <paramhints name = "lip"><sg:DisplayName>Lip</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "immature"><sg:DisplayName>Immature Zone (cm)</sg:DisplayName><sg:Range>0.5, 4</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "wear"><sg:DisplayName>Wear</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Jitter</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "bleach"><sg:DisplayName>Bleach</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo</sg:DisplayName></paramhints>
/// <paramhints name = "smoothness"><sg:DisplayName>Smoothness</sg:DisplayName></paramhints>
/// <paramhints name = "fuzz"><sg:DisplayName>Fuzz</sg:DisplayName></paramhints>
/// <paramhints name = "distance"><sg:DisplayName>Section Distance</sg:DisplayName></paramhints>
/// <paramhints name = "coralMask"><sg:DisplayName>Coral Mask</sg:DisplayName></paramhints>
/// <paramhints name = "tipMask"><sg:DisplayName>Tip Mask</sg:DisplayName></paramhints>
/// <paramhints name = "polypMask"><sg:DisplayName>Polyp Mask</sg:DisplayName></paramhints>
/// <paramhints name = "rimMask"><sg:DisplayName>Rim Mask</sg:DisplayName></paramhints>
/// <paramhints name = "septaMask"><sg:DisplayName>Septa Mask</sg:DisplayName></paramhints>
/// <paramhints name = "reliefWeight"><sg:DisplayName>Relief Weight</sg:DisplayName></paramhints>
/// <paramhints name = "coralliteId"><sg:DisplayName>Corallite ID</sg:DisplayName></paramhints>
/// <paramhints name = "branchId"><sg:DisplayName>Branch ID</sg:DisplayName></paramhints>
/// <paramhints name = "level"><sg:DisplayName>Branch Level</sg:DisplayName></paramhints>
/// <paramhints name = "axial"><sg:DisplayName>Axial (cm)</sg:DisplayName></paramhints>
/// <paramhints name = "azimuth"><sg:DisplayName>Azimuth (rad)</sg:DisplayName></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Branch Radius (cm)</sg:DisplayName></paramhints>
/// <paramhints name = "age"><sg:DisplayName>Age (cm)</sg:DisplayName></paramhints>
/// <paramhints name = "growthTangent"><sg:DisplayName>Growth Tangent</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Coral(
    float2 uv, float scale, float seed, float slice, float sectionAngle, float growth,
    float stems, float laterals, float angle, float angleJitter, float sector, float lean, float upturn,
    float stemLength, float lateralLength, float budLength, float tipRadius, float taper,
    float axialRadius, float axialCalice, float axialLength,
    float density, float coralliteRadius, float protrude, float tilt, float lip, float immature, float wear,
    float jitter, float bleach,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float3 albedo, out float smoothness, out float fuzz,
    out float distance, out float coralMask, out float tipMask, out float polypMask, out float rimMask,
    out float septaMask, out float reliefWeight, out float coralliteId, out float branchId, out float level,
    out float axial, out float azimuth, out float radius, out float age, out float2 growthTangent)
{
    gs_materials_coral_CoralForkSpec s = GlslStudies_Coral_Spec(stems, laterals, angle, angleJitter, sector, lean,
        upturn, stemLength, lateralLength, budLength, tipRadius, taper, axialRadius, axialCalice, axialLength,
        density, coralliteRadius, protrude, tilt, lip, immature, wear, jitter, bleach, seed);
    float g = clamp(growth, 0.0, 1.0);
    float e = max(normalStep, 1e-6);

    // Section plane: through the colony axis, along stem 0's azimuth (+ Section Angle), shifted by Slice.
    float az = gs_materials_coral_coralFork_stemAz(0, gs_materials_coral_coralFork_nStems(s), s) + sectionAngle;
    float3 ex = float3(cos(az), 0.0, sin(az));
    float3 ey = float3(0.0, 1.0, 0.0);
    float3 ez = float3(-sin(az), 0.0, cos(az));
    float2 q = (uv - float2(0.35, 0.05)) * scale;
    float3 p = ex * q.x + ey * q.y + ez * slice;

    gs_materials_coral_CoralFork c = gs_materials_coral_coralFork(p, 1.0, g, s);
    float h = max(-c.d, 0.0);
    float hx = max(-gs_materials_coral_coralFork(p + ex * e, 1.0, g, s).d, 0.0);
    float hy = max(-gs_materials_coral_coralFork(p + ey * e, 1.0, g, s).d, 0.0);
    gs_materials_coral_CoralForkLook lk = gs_materials_coral_coralForkLook(c, s, p * 10.0);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    albedo = GlslStudies_SRGBToLinear(lk.albedo);
    smoothness = 1.0 - lk.rough;
    fuzz = lk.fuzz;
    distance = c.d;
    coralMask = c.d <= 0.0 ? 1.0 : 0.0;
    tipMask = c.tip;
    polypMask = c.polyp;
    rimMask = c.rim;
    septaMask = c.septa;
    reliefWeight = c.relief;
    coralliteId = c.corallite;
    branchId = c.branch;
    level = c.level;
    axial = c.axial;
    azimuth = c.azimuth;
    radius = c.radius;
    age = c.age;
    growthTangent = float2(dot(c.tangent, ex), c.tangent.y);
}
