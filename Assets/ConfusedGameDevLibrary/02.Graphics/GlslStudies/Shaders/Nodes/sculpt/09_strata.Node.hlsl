// GLSL Studies: Shader Graph node for sculpt/09_strata (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/09_strata.glsl (MIT). See Third Party Notices.md.
// strataSurface() is an SDF operator on a weathered face whose unweathered core is u = 0. The node
// hosts it on a flat cliff face: the uv plane is the core (outward = +Z), beds stack along V, and
// height = -(distance at the core plane), a first-order displacement (ledges read as bevelled, not
// undercut). The bedding normal (dip), partingWidth and jointKeep stay at the upstream defaults.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/09_strata.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_strata_StrataSpec GlslStudies_Strata_Spec(
    float thickness, float thicknessVar, float fold, float foldLength, float laminae, float crossBed,
    float crossSets, float crossDip, float hardFrac, float overhang, float crumble, float chamfer,
    float recess, float fissile, float parting, float jointSpacing, float jointedBeds, float jointWidth,
    float jointDepth, float spall, float blockVar, float relief, float undercut)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    gs_sculpt_strata_StrataSpec s = gs_sculpt_strata_strataSpec();
    s.thickness = max(thickness, 1e-3);
    s.thicknessVar = clamp(thicknessVar, 0.0, 0.9);
    s.fold = clamp(fold, 0.0, 0.2);
    s.foldLength = max(foldLength, 1e-2);
    s.laminae = clamp(laminae, 3.0, 20.0);
    s.crossBed = clamp(crossBed, 0.0, 1.0);
    s.crossSets = clamp(crossSets, 0.0, 8.0);
    s.crossDip = clamp(crossDip, 0.0, 1.0);
    s.hardFrac = clamp(hardFrac, 0.0, 1.0);
    s.overhang = clamp(overhang, 0.0, 1.0);
    s.crumble = clamp(crumble, 0.0, 0.6);
    s.chamfer = clamp(chamfer, 0.0, 0.05);
    s.recess = clamp(recess, 0.0, 1.5);
    s.fissile = clamp(fissile, 0.0, 0.3);
    s.parting = clamp(parting, 0.0, 1.0);
    s.jointSpacing = max(jointSpacing, 1e-2);
    s.jointedBeds = clamp(jointedBeds, 0.0, 1.0);
    s.jointWidth = clamp(jointWidth, 0.0, 0.02);
    s.jointDepth = clamp(jointDepth, 0.0, 1.0);
    s.spall = clamp(spall, 0.0, 1.0);
    s.blockVar = clamp(blockVar, 0.0, 0.6);
    s.relief = max(relief, 0.0);
    s.undercut = clamp(undercut, 0.0, 1.0);
    return s;
}

// Height of the weathered face over the core plane (stock distance u = 0 on the plane).
float GlslStudies_Strata_At(float3 p, gs_sculpt_strata_StrataSpec s, out gs_sculpt_strata_Strata r)
{
    return -gs_sculpt_strata_strataSurface(p, 0.0, s, r);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.strata</sg:ProviderKey>
///     <sg:DisplayName>Strata</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Strata</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, strata, sediment, bedding, sandstone, cliff, ledge, rock, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Weathered sedimentary bedding on a flat cliff face: hard ledges, soft scours, laminae, joints and partings; beds stack along V (glsl-studies sculpt/09_strata). First-order relief of the SDF, no undercuts; lengths are in units of uv * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice (Depth)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "thickness"><sg:DisplayName>Bed Thickness</sg:DisplayName><sg:Range>0.03, 0.5</sg:Range><sg:Default>0.14</sg:Default></paramhints>
/// <paramhints name = "thicknessVar"><sg:DisplayName>Thickness Variation</sg:DisplayName><sg:Range>0, 0.9</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "fold"><sg:DisplayName>Fold</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "foldLength"><sg:DisplayName>Fold Length</sg:DisplayName><sg:Range>0.5, 10</sg:Range><sg:Default>3.5</sg:Default></paramhints>
/// <paramhints name = "laminae"><sg:DisplayName>Laminae</sg:DisplayName><sg:Range>3, 20</sg:Range><sg:Default>9</sg:Default></paramhints>
/// <paramhints name = "crossBed"><sg:DisplayName>Cross Bedding</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "crossSets"><sg:DisplayName>Cross Sets</sg:DisplayName><sg:Range>0, 8</sg:Range><sg:Default>4</sg:Default></paramhints>
/// <paramhints name = "crossDip"><sg:DisplayName>Cross Dip</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "hardFrac"><sg:DisplayName>Hard Fraction</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "overhang"><sg:DisplayName>Overhang</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "crumble"><sg:DisplayName>Crumble</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "chamfer"><sg:DisplayName>Chamfer</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.012</sg:Default></paramhints>
/// <paramhints name = "recess"><sg:DisplayName>Recess</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "fissile"><sg:DisplayName>Fissile</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.1</sg:Default></paramhints>
/// <paramhints name = "parting"><sg:DisplayName>Parting</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "jointSpacing"><sg:DisplayName>Joint Spacing</sg:DisplayName><sg:Range>0.05, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "jointedBeds"><sg:DisplayName>Jointed Beds</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "jointWidth"><sg:DisplayName>Joint Width</sg:DisplayName><sg:Range>0, 0.02</sg:Range><sg:Default>0.007</sg:Default></paramhints>
/// <paramhints name = "jointDepth"><sg:DisplayName>Joint Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "spall"><sg:DisplayName>Spall</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "blockVar"><sg:DisplayName>Block Variation</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "relief"><sg:DisplayName>Relief</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "undercut"><sg:DisplayName>Undercut</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "push"><sg:DisplayName>Push Profile</sg:DisplayName></paramhints>
/// <paramhints name = "ledge"><sg:DisplayName>Ledge</sg:DisplayName></paramhints>
/// <paramhints name = "bedId"><sg:DisplayName>Bed ID</sg:DisplayName></paramhints>
/// <paramhints name = "hard"><sg:DisplayName>Hardness</sg:DisplayName></paramhints>
/// <paramhints name = "bedHeight"><sg:DisplayName>Bed Height</sg:DisplayName></paramhints>
/// <paramhints name = "lamina"><sg:DisplayName>Lamina Phase</sg:DisplayName></paramhints>
/// <paramhints name = "crossMask"><sg:DisplayName>Cross Bed Mask</sg:DisplayName></paramhints>
/// <paramhints name = "jointMask"><sg:DisplayName>Joint Mask</sg:DisplayName></paramhints>
/// <paramhints name = "partingMask"><sg:DisplayName>Parting Mask</sg:DisplayName></paramhints>
/// <paramhints name = "blockId"><sg:DisplayName>Block ID</sg:DisplayName></paramhints>
/// <paramhints name = "spalled"><sg:DisplayName>Spalled Mask</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Strata(
    float2 uv, float scale, float seed, float slice,
    float thickness, float thicknessVar, float fold, float foldLength, float laminae, float crossBed,
    float crossSets, float crossDip, float hardFrac, float overhang, float crumble, float chamfer,
    float recess, float fissile, float parting, float jointSpacing, float jointedBeds, float jointWidth,
    float jointDepth, float spall, float blockVar, float relief, float undercut,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float push, out float ledge, out float bedId, out float hard,
    out float bedHeight, out float lamina, out float crossMask, out float jointMask, out float partingMask,
    out float blockId, out float spalled)
{
    gs_sculpt_strata_StrataSpec s = GlslStudies_Strata_Spec(thickness, thicknessVar, fold, foldLength, laminae,
        crossBed, crossSets, crossDip, hardFrac, overhang, crumble, chamfer, recess, fissile, parting,
        jointSpacing, jointedBeds, jointWidth, jointDepth, spall, blockVar, relief, undercut);
    float3 p = float3(uv * scale + GlslStudies_SeedOffset(seed), slice);
    float e = max(normalStep, 1e-5);

    gs_sculpt_strata_Strata r, rx, ry;
    float h = GlslStudies_Strata_At(p, s, r);
    float hx = GlslStudies_Strata_At(p + float3(e, 0, 0), s, rx);
    float hy = GlslStudies_Strata_At(p + float3(0, e, 0), s, ry);

    height = h;
    normalTS = GlslStudies_NormalFromHeights(h, hx, hy, e, normalStrength);
    push = r.push;
    ledge = r.ledge;
    bedId = r.bed;
    hard = r.hard;
    bedHeight = r.y;
    lamina = r.lamina;
    crossMask = r.cross_g;
    jointMask = r.joint;
    partingMask = r.parting;
    blockId = r.block;
    spalled = r.spalled;
}
