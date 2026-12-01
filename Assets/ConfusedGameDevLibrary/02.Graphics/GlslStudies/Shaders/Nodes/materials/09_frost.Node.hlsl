// GLSL Studies: Shader Graph node for materials/09_frost (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/09_frost.glsl (MIT). See Third Party Notices.md.
// One stellar dendrite snow crystal in plan: frostDendrite(p, radius, branches, spec) plus the rime
// coverage mask frostDendriteRime(). The crystal is centred on the tile: p = (uv - 0.5) * scale.
// Height is the roofed top surface inside the outline and 0 (the flat base plane) outside, as in
// frostDendriteSolid. Not exposed: the 3D solid distance and the ice optics (frostDendriteFresnel,
// frostDendriteThrough), which need a view ray.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/09_frost.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_frost_FrostDendriteSpec GlslStudies_Frost_Spec(
    float armWidth, float taper, float branchCount, float branchStart, float branchEnd, float branchWidth,
    float branchReach, float envelope, float competition, float tertiary, float tertiaryWidth, float variation,
    float asymmetry, float hubRadius, float hubPlate, float rims, float rimHeight, float edgeHeight,
    float plateHeight, float ridgeSlope, float bevelSlope, float tipPlate, float thinning, float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    float edgeC = clamp(edgeHeight, 0.0, 0.01);
    float ridgeC = clamp(ridgeSlope, 0.0, 0.8);
    return make_gs_materials_frost_FrostDendriteSpec(
        clamp(armWidth, 0.015, 0.08), clamp(taper, 0.1, 1.0),
        clamp(floor(branchCount + 0.5), 0.0, 8.0), clamp(branchStart, 0.1, 0.5), clamp(branchEnd, 0.5, 0.95),
        clamp(branchWidth, 0.006, 0.06), clamp(branchReach, 0.0, 0.45), clamp(envelope, 0.0, 1.0),
        clamp(competition, 0.0, 1.0),
        clamp(tertiary, 0.0, 1.0), clamp(tertiaryWidth, 0.003, 0.025), clamp(variation, 0.0, 1.0),
        clamp(asymmetry, 0.0, 1.0),
        clamp(hubRadius, 0.0, 0.35), clamp(hubPlate, 0.0, 0.05), clamp(floor(rims + 0.5), 0.0, 4.0),
        clamp(rimHeight, 0.0, 0.01),
        edgeC, clamp(plateHeight, edgeC, 0.02), ridgeC, clamp(bevelSlope, ridgeC, 1.5),
        clamp(tipPlate, 0.0, 0.2), clamp(thinning, 0.0, 1.0),
        seed);
}

// Top surface of the crystal lying on the base plane: roof height inside the outline, 0 outside.
float GlslStudies_Frost_Surface(gs_materials_frost_FrostDendrite r)
{
    return r.d <= 0.0 ? max(r.height, 0.0) : 0.0;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.frost</sg:ProviderKey>
///     <sg:DisplayName>Frost Dendrite</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Frost Dendrite</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, frost, snowflake, snow crystal, dendrite, ice, hexagonal, materials</sg:SearchTerms>
///     <sg:Tooltip>Stellar dendrite snow crystal: hexagonal hub, ridged arms, 60 degree side branches, faceted roof height and rime mask (glsl-studies materials/09_frost). Crystal centred on the tile, p = (uv - 0.5) * Scale; Radius and outputs in those units. The ice optics (Fresnel, refraction) are not included.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Radius</sg:DisplayName><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "branches"><sg:DisplayName>Branch Growth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "rime"><sg:DisplayName>Rime Amount</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "armWidth"><sg:DisplayName>Arm Width</sg:DisplayName><sg:Range>0.015, 0.08</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "taper"><sg:DisplayName>Taper</sg:DisplayName><sg:Range>0.1, 1</sg:Range><sg:Default>0.32</sg:Default></paramhints>
/// <paramhints name = "branchCount"><sg:DisplayName>Branch Count</sg:DisplayName><sg:Range>0, 8</sg:Range><sg:Default>6</sg:Default></paramhints>
/// <paramhints name = "branchStart"><sg:DisplayName>Branch Start</sg:DisplayName><sg:Range>0.1, 0.5</sg:Range><sg:Default>0.27</sg:Default></paramhints>
/// <paramhints name = "branchEnd"><sg:DisplayName>Branch End</sg:DisplayName><sg:Range>0.5, 0.95</sg:Range><sg:Default>0.86</sg:Default></paramhints>
/// <paramhints name = "branchWidth"><sg:DisplayName>Branch Width</sg:DisplayName><sg:Range>0.006, 0.06</sg:Range><sg:Default>0.045</sg:Default></paramhints>
/// <paramhints name = "branchReach"><sg:DisplayName>Branch Reach</sg:DisplayName><sg:Range>0, 0.45</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "envelope"><sg:DisplayName>Envelope</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.25</sg:Default></paramhints>
/// <paramhints name = "competition"><sg:DisplayName>Competition</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "tertiary"><sg:DisplayName>Tertiary</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.9</sg:Default></paramhints>
/// <paramhints name = "tertiaryWidth"><sg:DisplayName>Tertiary Width</sg:DisplayName><sg:Range>0.003, 0.025</sg:Range><sg:Default>0.02</sg:Default></paramhints>
/// <paramhints name = "variation"><sg:DisplayName>Variation</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "asymmetry"><sg:DisplayName>Asymmetry</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "hubRadius"><sg:DisplayName>Hub Radius</sg:DisplayName><sg:Range>0, 0.35</sg:Range><sg:Default>0.24</sg:Default></paramhints>
/// <paramhints name = "hubPlate"><sg:DisplayName>Hub Plate</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "rims"><sg:DisplayName>Rims</sg:DisplayName><sg:Range>0, 4</sg:Range><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "rimHeight"><sg:DisplayName>Rim Height</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.005</sg:Default></paramhints>
/// <paramhints name = "edgeHeight"><sg:DisplayName>Edge Height</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.0008</sg:Default></paramhints>
/// <paramhints name = "plateHeight"><sg:DisplayName>Plate Height</sg:DisplayName><sg:Range>0, 0.02</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "ridgeSlope"><sg:DisplayName>Ridge Slope</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "bevelSlope"><sg:DisplayName>Bevel Slope</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "tipPlate"><sg:DisplayName>Tip Plate</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.085</sg:Default></paramhints>
/// <paramhints name = "thinning"><sg:DisplayName>Thinning</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.0005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distance"><sg:DisplayName>Outline Distance</sg:DisplayName></paramhints>
/// <paramhints name = "crystalMask"><sg:DisplayName>Crystal Mask</sg:DisplayName></paramhints>
/// <paramhints name = "ridgeMask"><sg:DisplayName>Ridge Mask</sg:DisplayName></paramhints>
/// <paramhints name = "facetMask"><sg:DisplayName>Facet Mask</sg:DisplayName></paramhints>
/// <paramhints name = "bevelMask"><sg:DisplayName>Bevel Mask</sg:DisplayName></paramhints>
/// <paramhints name = "rimeMask"><sg:DisplayName>Rime Mask</sg:DisplayName></paramhints>
/// <paramhints name = "armMask"><sg:DisplayName>Primary Arm Mask</sg:DisplayName></paramhints>
/// <paramhints name = "radial"><sg:DisplayName>Radial</sg:DisplayName></paramhints>
/// <paramhints name = "armCoord"><sg:DisplayName>Arm Coordinate</sg:DisplayName></paramhints>
/// <paramhints name = "order"><sg:DisplayName>Branch Order</sg:DisplayName></paramhints>
/// <paramhints name = "facetId"><sg:DisplayName>Facet ID</sg:DisplayName></paramhints>
/// <paramhints name = "armId"><sg:DisplayName>Arm ID</sg:DisplayName></paramhints>
/// <paramhints name = "branchId"><sg:DisplayName>Branch ID</sg:DisplayName></paramhints>
/// <paramhints name = "growthTangent"><sg:DisplayName>Growth Tangent</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Frost(
    float2 uv, float scale, float seed, float radius, float branches, float rime,
    float armWidth, float taper, float branchCount, float branchStart, float branchEnd, float branchWidth,
    float branchReach, float envelope, float competition, float tertiary, float tertiaryWidth, float variation,
    float asymmetry, float hubRadius, float hubPlate, float rims, float rimHeight, float edgeHeight,
    float plateHeight, float ridgeSlope, float bevelSlope, float tipPlate, float thinning,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distance, out float crystalMask, out float ridgeMask,
    out float facetMask, out float bevelMask, out float rimeMask, out float armMask, out float radial,
    out float armCoord, out float order, out float facetId, out float armId, out float branchId,
    out float2 growthTangent)
{
    gs_materials_frost_FrostDendriteSpec s = GlslStudies_Frost_Spec(armWidth, taper, branchCount, branchStart,
        branchEnd, branchWidth, branchReach, envelope, competition, tertiary, tertiaryWidth, variation, asymmetry,
        hubRadius, hubPlate, rims, rimHeight, edgeHeight, plateHeight, ridgeSlope, bevelSlope, tipPlate, thinning,
        seed);
    float R = max(radius, 1e-4);
    float grow = clamp(branches, 0.0, 1.0);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-6);

    gs_materials_frost_FrostDendrite r = gs_materials_frost_frostDendrite(p, R, grow, s);
    float h = GlslStudies_Frost_Surface(r);
    float hx = GlslStudies_Frost_Surface(gs_materials_frost_frostDendrite(p + float2(e, 0), R, grow, s));
    float hy = GlslStudies_Frost_Surface(gs_materials_frost_frostDendrite(p + float2(0, e), R, grow, s));

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    distance = r.d;
    crystalMask = r.d <= 0.0 ? 1.0 : 0.0;
    ridgeMask = r.ridge * crystalMask;
    facetMask = r.facet * crystalMask;
    bevelMask = r.bevel * crystalMask;
    rimeMask = gs_materials_frost_frostDendriteRime(p, R, r, clamp(rime, 0.0, 1.0)) * crystalMask;
    armMask = r.axis * crystalMask;
    radial = r.value;
    armCoord = r.arm;
    order = r.order;
    facetId = r.facetId;
    armId = r.armId;
    branchId = r.branchId;
    growthTangent = r.tangent;
}
