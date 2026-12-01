// GLSL Studies: Shader Graph node for sculpt/20_wrinkle (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/20_wrinkle.glsl (MIT). See Third Party Notices.md.
// The cloth fold height field wrinkle() over p = uv * Scale. One of the three upstream gather points is
// exposed (off by default); the other two stay off. The satin fibre shading of the upstream scene
// (satinFloat, fibre lobes) is not part of this node. The normal is finite-differenced from the full
// height (knot, puckers and weave included); upstream's analytic gradient covers the fold layer only
// and is passed through as Fold Gradient.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/20_wrinkle.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_wrinkle_WrinkleSpec GlslStudies_Wrinkle_Spec(
    float directionAngle, float compression, float wavelength, float ridge, float sharp, float meander,
    float branch, float2 gatherPoint, float gatherStrength, float gatherFolds, float reach, float zigzag,
    float crease, float creaseScale, float knot, float secondary, float swirl, float weave, float threads)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    gs_sculpt_wrinkle_WrinkleSpec s = gs_sculpt_wrinkle_wrinkleSpec();
    s.dir = float2(cos(directionAngle), sin(directionAngle));
    s.compression = clamp(compression, 0.0, 1.0);
    s.wavelength = clamp(wavelength, 0.5, 2.0);
    s.ridge = clamp(ridge, 0.0, 0.6);
    s.sharp = clamp(sharp, 0.0, 1.0);
    s.meander = clamp(meander, 0.0, 0.4);
    s.branch = clamp(branch, 0.0, 1.0);
    s.gather[0] = float4(gatherPoint, clamp(gatherStrength, 0.0, 3.0), clamp(gatherFolds, 1.0, 32.0));
    s.reach = clamp(reach, 0.5, 6.0);
    s.zigzag = clamp(zigzag, 0.0, 0.1);                     // 1.1 meander + 2.3 zigzag stays < 1 (one-to-one warp)
    s.crease = clamp(crease, 0.0, 0.5);
    s.creaseScale = clamp(creaseScale, 0.2, 2.0);
    s.knot = clamp(knot, 0.0, 0.4);
    s.secondary = clamp(secondary, 0.0, 1.0);
    s.swirl = clamp(swirl, -1.0, 1.0);
    s.weave = clamp(weave, 0.0, 0.002);
    s.threads = clamp(threads, 0.0, 400.0);
    return s;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.wrinkle</sg:ProviderKey>
///     <sg:DisplayName>Cloth Wrinkles</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Cloth Wrinkles</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, wrinkle, fold, cloth, satin, silk, drape, gather, crease, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Compression folds in thin cloth: non-crossing ridges that merge in Y-junctions, an optional gather point with radiating folds, puckers and satin weave relief; fibre shading is not included (glsl-studies sculpt/20_wrinkle). Units are uv * Scale; Wavelength is the fold spacing in those units.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>6</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "directionAngle"><sg:DisplayName>Compression Direction (rad)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "compression"><sg:DisplayName>Compression</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "wavelength"><sg:DisplayName>Wavelength</sg:DisplayName><sg:Range>0.5, 2</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "ridge"><sg:DisplayName>Ridge</sg:DisplayName><sg:Range>0, 0.6</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "sharp"><sg:DisplayName>Valley Sharpness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "meander"><sg:DisplayName>Meander</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "branch"><sg:DisplayName>Branch</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "zigzag"><sg:DisplayName>Zigzag</sg:DisplayName><sg:Range>0, 0.1</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "gatherPoint"><sg:DisplayName>Gather Point</sg:DisplayName><sg:Default>3, 3</sg:Default></paramhints>
/// <paramhints name = "gatherStrength"><sg:DisplayName>Gather Strength</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "gatherFolds"><sg:DisplayName>Gather Folds</sg:DisplayName><sg:Range>8, 16</sg:Range><sg:Default>12</sg:Default></paramhints>
/// <paramhints name = "reach"><sg:DisplayName>Gather Reach</sg:DisplayName><sg:Range>0.5, 6</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "knot"><sg:DisplayName>Gather Knot</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "secondary"><sg:DisplayName>Secondary Buckles</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "swirl"><sg:DisplayName>Gather Swirl</sg:DisplayName><sg:Range>-1, 1</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "crease"><sg:DisplayName>Puckers</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "creaseScale"><sg:DisplayName>Pucker Spacing</sg:DisplayName><sg:Range>0.2, 2</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "weave"><sg:DisplayName>Weave Relief</sg:DisplayName><sg:Range>0, 0.002</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "threads"><sg:DisplayName>Threads</sg:DisplayName><sg:Range>0, 400</sg:Range><sg:Default>160</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.005</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "creaseMask"><sg:DisplayName>Valley Mask</sg:DisplayName></paramhints>
/// <paramhints name = "compressionMask"><sg:DisplayName>Compression Mask</sg:DisplayName></paramhints>
/// <paramhints name = "foldDir"><sg:DisplayName>Fold Direction</sg:DisplayName></paramhints>
/// <paramhints name = "foldGradient"><sg:DisplayName>Fold Gradient</sg:DisplayName></paramhints>
/// <paramhints name = "thread"><sg:DisplayName>Thread Profile</sg:DisplayName></paramhints>
/// <paramhints name = "warp"><sg:DisplayName>Warp Mask</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_Wrinkle(
    float2 uv, float scale, float seed, float directionAngle, float compression, float wavelength, float ridge,
    float sharp, float meander, float branch, float zigzag,
    float2 gatherPoint, float gatherStrength, float gatherFolds, float reach, float knot, float secondary,
    float swirl, float crease, float creaseScale, float weave, float threads,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float creaseMask, out float compressionMask, out float2 foldDir,
    out float2 foldGradient, out float thread, out float warp)
{
    // The seed slides the whole domain; the gather point (given in uv * Scale units) moves with it.
    float2 so = GlslStudies_SeedOffset(seed);
    gs_sculpt_wrinkle_WrinkleSpec s = GlslStudies_Wrinkle_Spec(directionAngle, compression, wavelength, ridge, sharp,
        meander, branch, gatherPoint + so, gatherStrength, gatherFolds, reach, zigzag, crease, creaseScale, knot,
        secondary, swirl, weave, threads);
    float2 p = uv * scale + so;
    float e = max(normalStep, 1e-5);

    gs_sculpt_wrinkle_Wrinkle r = gs_sculpt_wrinkle_wrinkle(p, s);
    float hx = gs_sculpt_wrinkle_wrinkle(p + float2(e, 0), s).h;
    float hy = gs_sculpt_wrinkle_wrinkle(p + float2(0, e), s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    creaseMask = r.crease;
    compressionMask = r.compression;
    foldDir = r.foldDir;
    foldGradient = r.grad;
    thread = r.thread;
    warp = r.warp;
}
