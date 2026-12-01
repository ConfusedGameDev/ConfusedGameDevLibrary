// GLSL Studies: Shader Graph node for sculpt/04_mudcrack (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/04_mudcrack.glsl (MIT). See Third Party Notices.md.
// The height field mudCrack(): three crack generations, curled plates, peeled skin (top of the
// flake sheets) and pits. Left out: mudCrackDist() (the 3D distance bound that renders the flakes
// as true overhangs and adds the `grain` crumb relief), so `grain` is not exposed.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/04_mudcrack.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_sculpt_mudcrack_MudCrackSpec GlslStudies_MudCrack_Spec(
    float warp, float width, float genScale, float falloffWidth, float falloffDepth,
    float widthVar, float floorV, float crumble, float shoulder, float chip,
    float curl, float curlVar, float flake, float flakeCover, float pits, float pitDepth, float ripple,
    float thickness, float wallSlope, float flakeLift, float flakeReach)
{
    // Shader Graph does not enforce slider ranges in code: clamp to the upstream supported extremes.
    gs_sculpt_mudcrack_MudCrackSpec s = gs_sculpt_mudcrack_mudCrackSpec();   // keeps `grain` (mudCrackDist only)
    s.warp = clamp(warp, 0.0, 0.3);
    s.width = clamp(width, 1e-4, 0.06);
    s.genScale = clamp(genScale, 1.8, 4.0);
    s.falloff = float2(clamp(falloffWidth, 0.0, 0.8), clamp(falloffDepth, 0.0, 0.8));
    s.widthVar = clamp(widthVar, 0.0, 0.8);
    s.floorV = clamp(floorV, 0.0, 1.0);
    s.crumble = clamp(crumble, 0.0, 1.5);
    s.shoulder = clamp(shoulder, 0.0, 1.0);
    s.chip = clamp(chip, 0.0, 1.0);
    s.curl = clamp(curl, 0.0, 0.03);
    s.curlVar = clamp(curlVar, 0.0, 1.0);
    s.flake = clamp(flake, 0.0, 0.01);
    s.flakeCover = clamp(flakeCover, 0.0, 1.0);
    s.pits = clamp(pits, 0.0, 0.3);
    s.pitDepth = clamp(pitDepth, 0.0, 0.012);
    s.ripple = clamp(ripple, 0.0, 0.0015);
    s.thickness = clamp(thickness, 0.0, 0.15);
    s.wallSlope = clamp(wallSlope, 1.0, 8.0);
    s.flakeLift = clamp(flakeLift, 0.0, 0.05);
    s.flakeReach = clamp(flakeReach, 0.01, 0.2);
    return s;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.mudcrack</sg:ProviderKey>
///     <sg:DisplayName>Mud Crack</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Mud Crack</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, mud, crack, desiccation, dry, clay, flake, playa, height, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Desiccation cracks in a drying mud layer: three crack generations, curled plates, peeling skin and pits (glsl-studies sculpt/04_mudcrack). Lengths and heights are in primary-plate cells of uv * Scale; flakes are a height field, not overhangs.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "warp"><sg:DisplayName>Warp</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Crack Width</sg:DisplayName><sg:Range>0.001, 0.06</sg:Range><sg:Default>0.022</sg:Default></paramhints>
/// <paramhints name = "genScale"><sg:DisplayName>Generation Scale</sg:DisplayName><sg:Range>1.8, 4</sg:Range><sg:Default>2.4</sg:Default></paramhints>
/// <paramhints name = "falloffWidth"><sg:DisplayName>Width Falloff</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "falloffDepth"><sg:DisplayName>Depth Falloff</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.55</sg:Default></paramhints>
/// <paramhints name = "widthVar"><sg:DisplayName>Width Variation</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "floorV"><sg:DisplayName>Floor Rounding</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "crumble"><sg:DisplayName>Crumble</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "shoulder"><sg:DisplayName>Shoulder</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.18</sg:Default></paramhints>
/// <paramhints name = "chip"><sg:DisplayName>Chip</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "curl"><sg:DisplayName>Curl</sg:DisplayName><sg:Range>0, 0.03</sg:Range><sg:Default>0.012</sg:Default></paramhints>
/// <paramhints name = "curlVar"><sg:DisplayName>Curl Variation</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "flake"><sg:DisplayName>Flake Thickness</sg:DisplayName><sg:Range>0, 0.01</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "flakeCover"><sg:DisplayName>Flake Cover</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.7</sg:Default></paramhints>
/// <paramhints name = "pits"><sg:DisplayName>Pits</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "pitDepth"><sg:DisplayName>Pit Depth</sg:DisplayName><sg:Range>0, 0.012</sg:Range><sg:Default>0.004</sg:Default></paramhints>
/// <paramhints name = "ripple"><sg:DisplayName>Ripple</sg:DisplayName><sg:Range>0, 0.0015</sg:Range><sg:Default>0.0004</sg:Default></paramhints>
/// <paramhints name = "thickness"><sg:DisplayName>Layer Thickness</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.07</sg:Default></paramhints>
/// <paramhints name = "wallSlope"><sg:DisplayName>Wall Slope</sg:DisplayName><sg:Range>1, 8</sg:Range><sg:Default>5</sg:Default></paramhints>
/// <paramhints name = "flakeLift"><sg:DisplayName>Flake Lift</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.028</sg:Default></paramhints>
/// <paramhints name = "flakeReach"><sg:DisplayName>Flake Reach</sg:DisplayName><sg:Range>0.01, 0.2</sg:Range><sg:Default>0.09</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.001</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "plateId"><sg:DisplayName>Plate ID</sg:DisplayName></paramhints>
/// <paramhints name = "generation"><sg:DisplayName>Generation</sg:DisplayName></paramhints>
/// <paramhints name = "edge"><sg:DisplayName>Edge Distance</sg:DisplayName></paramhints>
/// <paramhints name = "crack"><sg:DisplayName>Crack</sg:DisplayName></paramhints>
/// <paramhints name = "lip"><sg:DisplayName>Lip</sg:DisplayName></paramhints>
/// <paramhints name = "curlMask"><sg:DisplayName>Curl Mask</sg:DisplayName></paramhints>
/// <paramhints name = "flakeMask"><sg:DisplayName>Flake Mask</sg:DisplayName></paramhints>
/// <paramhints name = "pit"><sg:DisplayName>Pit</sg:DisplayName></paramhints>
/// <paramhints name = "baseHeight"><sg:DisplayName>Plate Body Height</sg:DisplayName></paramhints>
/// <paramhints name = "lift"><sg:DisplayName>Flake Gap</sg:DisplayName></paramhints>
/// <paramhints name = "floorMask"><sg:DisplayName>Floor Mask</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_MudCrack(
    float2 uv, float scale, float seed,
    float warp, float width, float genScale, float falloffWidth, float falloffDepth,
    float widthVar, float floorV, float crumble, float shoulder, float chip,
    float curl, float curlVar, float flake, float flakeCover, float pits, float pitDepth, float ripple,
    float thickness, float wallSlope, float flakeLift, float flakeReach,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float plateId, out float generation, out float edge, out float crack,
    out float lip, out float curlMask, out float flakeMask, out float pit, out float baseHeight, out float lift,
    out float floorMask)
{
    gs_sculpt_mudcrack_MudCrackSpec s = GlslStudies_MudCrack_Spec(warp, width, genScale, falloffWidth, falloffDepth,
        widthVar, floorV, crumble, shoulder, chip, curl, curlVar, flake, flakeCover, pits, pitDepth, ripple,
        thickness, wallSlope, flakeLift, flakeReach);
    float2 p = uv * scale + GlslStudies_SeedOffset(seed);
    float e = max(normalStep, 1e-5);

    gs_sculpt_mudcrack_MudCrack r = gs_sculpt_mudcrack_mudCrack(p, s);
    float hx = gs_sculpt_mudcrack_mudCrack(p + float2(e, 0), s).h;
    float hy = gs_sculpt_mudcrack_mudCrack(p + float2(0, e), s).h;

    height = r.h;
    normalTS = GlslStudies_NormalFromHeights(r.h, hx, hy, e, normalStrength);
    plateId = r.plate;
    generation = r.gen;
    edge = r.edge;
    crack = r.crack;
    lip = r.lip;
    curlMask = r.curl;
    flakeMask = r.flake;
    pit = r.pit;
    baseHeight = r.base;
    lift = r.lift;
    floorMask = r.floor_g;
}
