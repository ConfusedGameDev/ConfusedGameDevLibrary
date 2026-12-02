// GLSL Studies: Shader Graph node for materials/16_rosette (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies materials/lib/16_rosette.glsl (MIT). See Third Party Notices.md.
// The study is a 3D distance field of a whole Echeveria rosette. This node cuts it with the
// horizontal plane y = Slice (plan view, the stem axis at the uv centre) and outputs
// height = -distance on that plane: the leaf sections stand up as rounded islands, with the leaf
// masks and the upstream look (albedo, roughness, bloom, pigment) of the nearest leaf.
// Left out: the raymarched 3D plant, lighting and the backlit transmission helper.
// Cost: with the default shape inputs (Leaves 34 or 19, Curl 0.69) upstream reads its baked support
// tables; any other shape runs the per-pixel support solve, which is very expensive (bake it).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/materials/16_rosette.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

gs_materials_rosette_SucculentRosetteSpec GlslStudies_Rosette_Spec(
    float divergence, float rotation, float leafLength, float youngLength, float width, float widest,
    float petiole, float mucro, float thickness, float margin, float keel, float channel, float cup,
    float elevYoung, float elevOld, float stemRadius, float stemHeight, float vary, float twist, float dried,
    float bloom, float rub, float pigment, float sun, float seed)
{
    // Clamp to the upstream documented ranges (Shader Graph does not enforce slider ranges in code).
    // Fields not exposed (elevCurve, stemLow, ground, bear, clearance, fillet, translucency, trackGap,
    // support, apex) keep the upstream defaults.
    gs_materials_rosette_SucculentRosetteSpec s = gs_materials_rosette_succulentRosetteSpec();
    s.divergence = clamp(divergence, 90.0, 180.0);
    s.rotation = rotation;
    s.leafLength = clamp(leafLength, 0.2, 0.8);
    s.youngLength = clamp(youngLength, 0.1, 1.0);
    s.width = clamp(width, 0.12, 0.32);
    s.widest = clamp(widest, 0.45, 0.8);
    s.petiole = clamp(petiole, 0.04, 0.12);
    s.mucro = clamp(mucro, 0.0, 0.15);
    s.thickness = clamp(thickness, 0.03, 0.14);
    s.margin = clamp(margin, 0.12, 0.45);
    s.keel = clamp(keel, 0.0, 1.0);
    s.channel = clamp(channel, 0.0, 0.8);
    s.cup = clamp(cup, 0.0, 1.5);
    s.elevYoung = clamp(elevYoung, 30.0, 88.0);
    s.elevOld = clamp(elevOld, -40.0, 40.0);
    s.stemRadius = clamp(stemRadius, 0.03, 0.2);
    s.stemHeight = clamp(stemHeight, 0.04, 0.5);
    s.stemLow = min(s.stemLow, s.stemHeight);
    s.vary = clamp(vary, 0.0, 1.0);
    s.twist = clamp(twist, 0.0, 25.0);
    s.dried = clamp(dried, 0.0, 3.0);
    s.bloom = clamp(bloom, 0.0, 1.0);
    s.rub = clamp(rub, 0.0, 1.0);
    s.pigment = clamp(pigment, 0.0, 1.0);
    s.sun = clamp(sun, 0.0, 1.0);
    s.seed = seed;
    return s;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.materials.rosette</sg:ProviderKey>
///     <sg:DisplayName>Succulent Rosette (Plan Section)</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Materials</sg:SearchCategory>
///     <sg:SearchName>Succulent Rosette (Plan Section)</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, rosette, succulent, echeveria, leaf, phyllotaxis, plant, materials</sg:SearchTerms>
///     <sg:Tooltip>Echeveria rosette cut by a horizontal plane at Slice, seen in plan with the stem at the uv centre: height is minus the distance to the plant, plus leaf masks and the upstream leaf colour (glsl-studies materials/16_rosette). Rosette units, about 1.6 across at Spread 1. Not a raymarched 3D plant; non-default shapes run an expensive per-pixel support solve.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "slice"><sg:DisplayName>Slice Height</sg:DisplayName><sg:Range>-0.1, 0.8</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "spread"><sg:DisplayName>Spread</sg:DisplayName><sg:Range>0.25, 4</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "curl"><sg:DisplayName>Curl</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.69</sg:Default></paramhints>
/// <paramhints name = "leaves"><sg:DisplayName>Leaves</sg:DisplayName><sg:Range>1, 40</sg:Range><sg:Default>34</sg:Default></paramhints>
/// <paramhints name = "divergence"><sg:DisplayName>Divergence (deg)</sg:DisplayName><sg:Range>90, 180</sg:Range><sg:Default>137.508</sg:Default></paramhints>
/// <paramhints name = "rotation"><sg:DisplayName>Rotation (deg)</sg:DisplayName><sg:Range>0, 360</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "leafLength"><sg:DisplayName>Leaf Length</sg:DisplayName><sg:Range>0.2, 0.8</sg:Range><sg:Default>0.56</sg:Default></paramhints>
/// <paramhints name = "youngLength"><sg:DisplayName>Young Length</sg:DisplayName><sg:Range>0.1, 1</sg:Range><sg:Default>0.26</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Width</sg:DisplayName><sg:Range>0.12, 0.32</sg:Range><sg:Default>0.23</sg:Default></paramhints>
/// <paramhints name = "widest"><sg:DisplayName>Widest Point</sg:DisplayName><sg:Range>0.45, 0.8</sg:Range><sg:Default>0.66</sg:Default></paramhints>
/// <paramhints name = "petiole"><sg:DisplayName>Petiole</sg:DisplayName><sg:Range>0.04, 0.12</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "mucro"><sg:DisplayName>Mucro</sg:DisplayName><sg:Range>0, 0.15</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "thickness"><sg:DisplayName>Thickness</sg:DisplayName><sg:Range>0.03, 0.14</sg:Range><sg:Default>0.095</sg:Default></paramhints>
/// <paramhints name = "margin"><sg:DisplayName>Margin</sg:DisplayName><sg:Range>0.12, 0.45</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "keel"><sg:DisplayName>Keel</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "channel"><sg:DisplayName>Channel</sg:DisplayName><sg:Range>0, 0.8</sg:Range><sg:Default>0.35</sg:Default></paramhints>
/// <paramhints name = "cup"><sg:DisplayName>Cup</sg:DisplayName><sg:Range>0, 1.5</sg:Range><sg:Default>0.75</sg:Default></paramhints>
/// <paramhints name = "elevYoung"><sg:DisplayName>Young Elevation (deg)</sg:DisplayName><sg:Range>30, 88</sg:Range><sg:Default>74</sg:Default></paramhints>
/// <paramhints name = "elevOld"><sg:DisplayName>Old Elevation (deg)</sg:DisplayName><sg:Range>-40, 40</sg:Range><sg:Default>-25</sg:Default></paramhints>
/// <paramhints name = "stemRadius"><sg:DisplayName>Stem Radius</sg:DisplayName><sg:Range>0.03, 0.2</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "stemHeight"><sg:DisplayName>Stem Height</sg:DisplayName><sg:Range>0.04, 0.5</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "vary"><sg:DisplayName>Variation</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "twist"><sg:DisplayName>Twist (deg)</sg:DisplayName><sg:Range>0, 25</sg:Range><sg:Default>9</sg:Default></paramhints>
/// <paramhints name = "dried"><sg:DisplayName>Dried Leaves</sg:DisplayName><sg:Range>0, 3</sg:Range><sg:Default>1.3</sg:Default></paramhints>
/// <paramhints name = "bloom"><sg:DisplayName>Bloom</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "rub"><sg:DisplayName>Rubbed Bloom</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "pigment"><sg:DisplayName>Pigment</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.8</sg:Default></paramhints>
/// <paramhints name = "sun"><sg:DisplayName>Sun Stress</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.6</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo</sg:DisplayName></paramhints>
/// <paramhints name = "smoothness"><sg:DisplayName>Smoothness</sg:DisplayName></paramhints>
/// <paramhints name = "leafId"><sg:DisplayName>Leaf ID</sg:DisplayName></paramhints>
/// <paramhints name = "age"><sg:DisplayName>Age</sg:DisplayName></paramhints>
/// <paramhints name = "leafUV"><sg:DisplayName>Leaf UV</sg:DisplayName></paramhints>
/// <paramhints name = "rimMask"><sg:DisplayName>Rim</sg:DisplayName></paramhints>
/// <paramhints name = "tipMask"><sg:DisplayName>Tip Mask</sg:DisplayName></paramhints>
/// <paramhints name = "side"><sg:DisplayName>Side</sg:DisplayName></paramhints>
/// <paramhints name = "leafThickness"><sg:DisplayName>Leaf Thickness</sg:DisplayName></paramhints>
/// <paramhints name = "crownMask"><sg:DisplayName>Crown Mask</sg:DisplayName></paramhints>
/// <paramhints name = "driedMask"><sg:DisplayName>Dried Mask</sg:DisplayName></paramhints>
/// <paramhints name = "bloomMask"><sg:DisplayName>Bloom Mask</sg:DisplayName></paramhints>
/// <paramhints name = "pigmentMask"><sg:DisplayName>Pigment Mask</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Materials_Rosette(
    float2 uv, float scale, float seed, float slice, float spread, float curl, float leaves,
    float divergence, float rotation, float leafLength, float youngLength, float width, float widest,
    float petiole, float mucro, float thickness, float margin, float keel, float channel, float cup,
    float elevYoung, float elevOld, float stemRadius, float stemHeight, float vary, float twist, float dried,
    float bloom, float rub, float pigment, float sun,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float3 albedo, out float smoothness,
    out float leafId, out float age, out float2 leafUV, out float rimMask, out float tipMask, out float side,
    out float leafThickness, out float crownMask, out float driedMask, out float bloomMask, out float pigmentMask)
{
    gs_materials_rosette_SucculentRosetteSpec s = GlslStudies_Rosette_Spec(divergence, rotation, leafLength,
        youngLength, width, widest, petiole, mucro, thickness, margin, keel, channel, cup, elevYoung, elevOld,
        stemRadius, stemHeight, vary, twist, dried, bloom, rub, pigment, sun, seed);
    float sp = clamp(spread, 0.25, 4.0);
    float cu = clamp(curl, 0.0, 1.0);
    int n = (int)clamp(round(leaves), 1.0, 40.0);
    float e = max(normalStep, 1e-5);

    // Plan view: uv centre on the stem axis, plane y = slice (+y up in the study).
    float2 q = (uv - 0.5) * scale;
    float3 p = float3(q.x, slice, q.y);

    gs_materials_rosette_Rosette r = gs_materials_rosette_succulentRosette(p, sp, cu, n, s);
    float hx = -gs_materials_rosette_succulentRosetteDist(p + float3(e, 0, 0), sp, cu, n, s);
    float hy = -gs_materials_rosette_succulentRosetteDist(p + float3(0, 0, e), sp, cu, n, s);
    gs_materials_rosette_SucculentRosetteLook lk = gs_materials_rosette_succulentRosetteLook(r, p, s);

    height = -r.d;
    normalTS = GlslStudies_NormalFromHeights(height, hx, hy, e, normalStrength);
    albedo = GlslStudies_SRGBToLinear(lk.albedo);
    smoothness = 1.0 - saturate(lk.rough);
    leafId = r.leaf;
    age = r.age;
    leafUV = r.uv;
    rimMask = r.rim;
    tipMask = r.tip;
    side = r.side;
    leafThickness = r.thick;
    crownMask = r.part;
    driedMask = r.dried;
    bloomMask = lk.bloom;
    pigmentMask = lk.pigment;
}
