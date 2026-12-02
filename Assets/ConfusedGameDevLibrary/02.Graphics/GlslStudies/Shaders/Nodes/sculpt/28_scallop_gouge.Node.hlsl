// GLSL Studies: Shader Graph node for sculpt/28_scallop_gouge (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/28_scallop_gouge.glsl (MIT). See Third Party Notices.md.
// The study cuts one directional spoon-gouge stroke (round nose enters, bites, lifts) from a stock
// distance field. The node hosts it on a flat slab with a built-in layout after upstream's carved-tray
// example: staggered courses of overlapping strokes (Column Pitch x Row Pitch, every second row shifted
// half a column) with per-stroke jitter of position, direction, length and depth. Each point folds the
// operator over its 3 x 3 neighbouring strokes (9 cheap calls per evaluation, 27 per pixel with the
// normal). Height = -(returned distance) evaluated on the face; the operator's field is divided by its
// slope bound, so the relief is a conservative (shallower) version of the true cut.
// Raw operator: Stock In is the stock distance at the surface (0 = the untouched slab; wire the Distance
// of a previous sculpt operator to compose). With Use Custom Stroke on, a single stroke from Stroke Start
// to Stroke End (in (uv - 0.5) * Scale units) replaces the layout.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/28_scallop_gouge.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

float GlslStudies_ScallopGouge_At(float2 p, float stock, bool customStroke, float2 strokeA, float2 strokeB,
                                  float columnPitch, float rowPitch, float strokeLength, float strokeAngle,
                                  float jitter, float2 seedOffset, float radius, float depth, float entry,
                                  float exitRun)
{
    if (customStroke)
        return gs_sculpt_scallop_gouge_scallopGouge(stock, p, 0.0, strokeA, strokeB, radius, depth, entry, exitRun);
    float d = stock;
    float row = floor(p.y / rowPitch + 0.5);
    for (int j = -1; j <= 1; j++)
    {
        float k = row + (float)j;
        float stagger = frac(0.5 * abs(k)) > 0.25 ? 0.5 * columnPitch : 0.0;
        float column = floor((p.x - stagger) / columnPitch + 0.5);
        for (int i = -1; i <= 1; i++)
        {
            float2 cell = float2(column + (float)i, k);
            float2 c = float2(cell.x * columnPitch + stagger, cell.y * rowPitch);
            float jit = gs_sculpt_hash12(cell + seedOffset);
            c.y += jitter * 0.18 * rowPitch * (jit - 0.5);
            float ang = strokeAngle + jitter * (0.20 * sin(2.0 * c.x + 3.0 * c.y) + 0.10 * (jit - 0.5));
            float2 axis = float2(cos(ang), sin(ang));
            float halfLen = 0.5 * strokeLength;
            d = gs_sculpt_scallop_gouge_scallopGouge(d, p, 0.0, c - halfLen * axis,
                c + halfLen * (1.0 + 0.19 * jitter * jit) * axis, radius,
                depth * lerp(1.0, 0.74 + 0.52 * jit, jitter), entry, exitRun);
        }
    }
    return d;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.scallop_gouge</sg:ProviderKey>
///     <sg:DisplayName>Scallop Gouge</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Scallop Gouge</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, gouge, scallop, spoon, carve, chisel, wood, tool marks, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Directional spoon-gouge cuts (the nose enters, bites and lifts) in staggered overlapping courses on a flat slab; Stock In composes with a previous operator and Use Custom Stroke cuts a single stroke between two points instead (glsl-studies sculpt/28_scallop_gouge). Units are (uv - 0.5) * Scale; costs 27 operator calls per pixel.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "seed"><sg:DisplayName>Seed</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "stock"><sg:DisplayName>Stock In</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "columnPitch"><sg:DisplayName>Column Pitch</sg:DisplayName><sg:Range>0.05, 2</sg:Range><sg:Default>0.39</sg:Default></paramhints>
/// <paramhints name = "rowPitch"><sg:DisplayName>Row Pitch</sg:DisplayName><sg:Range>0.02, 1</sg:Range><sg:Default>0.112</sg:Default></paramhints>
/// <paramhints name = "strokeLength"><sg:DisplayName>Stroke Length</sg:DisplayName><sg:Range>0.02, 2</sg:Range><sg:Default>0.43</sg:Default></paramhints>
/// <paramhints name = "strokeAngle"><sg:DisplayName>Stroke Angle (rad)</sg:DisplayName><sg:Range>-0.5, 0.5</sg:Range><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "jitter"><sg:DisplayName>Jitter</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Nose Radius</sg:DisplayName><sg:Range>0.005, 0.5</sg:Range><sg:Default>0.094</sg:Default></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Bite Depth</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.042</sg:Default></paramhints>
/// <paramhints name = "entry"><sg:DisplayName>Entry Length</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.125</sg:Default></paramhints>
/// <paramhints name = "exitRun"><sg:DisplayName>Lift Length</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.21</sg:Default></paramhints>
/// <paramhints name = "customStroke"><sg:DisplayName>Use Custom Stroke</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "strokeStart"><sg:DisplayName>Stroke Start</sg:DisplayName><sg:Default>-0.5, 0</sg:Default></paramhints>
/// <paramhints name = "strokeEnd"><sg:DisplayName>Stroke End</sg:DisplayName><sg:Default>0.5, 0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distanceField"><sg:DisplayName>Distance</sg:DisplayName></paramhints>
/// <paramhints name = "cutDepth"><sg:DisplayName>Cut Depth</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_ScallopGouge(
    float2 uv, float scale, float seed, float stock, float columnPitch, float rowPitch, float strokeLength,
    float strokeAngle, float jitter, float radius, float depth, float entry, float exitRun,
    bool customStroke, float2 strokeStart, float2 strokeEnd,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distanceField, out float cutDepth)
{
    // Shader Graph does not enforce slider ranges in code (upstream clamps depth to the radius and the
    // ramps to the span). The built-in layout only visits the 3 x 3 neighbouring strokes, so radius and
    // stroke length are kept within what that neighbourhood covers.
    float cp = max(columnPitch, 1e-3);
    float rp = max(rowPitch, 1e-3);
    float ra = max(radius, 1e-4);
    float sl = max(strokeLength, 1e-3);
    float an = clamp(strokeAngle, -0.5, 0.5);
    if (!customStroke)
    {
        ra = min(ra, 1.2 * rp);
        sl = min(sl, max(2.0 * (1.5 * cp - ra) / 1.19, 1e-3));
    }
    float de = max(depth, 0.0);
    float ji = saturate(jitter);
    float2 so = GlslStudies_SeedOffset(seed);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    float d = GlslStudies_ScallopGouge_At(p, stock, customStroke, strokeStart, strokeEnd, cp, rp, sl, an, ji, so, ra, de, entry, exitRun);
    float dx = GlslStudies_ScallopGouge_At(p + float2(e, 0), stock, customStroke, strokeStart, strokeEnd, cp, rp, sl, an, ji, so, ra, de, entry, exitRun);
    float dy = GlslStudies_ScallopGouge_At(p + float2(0, e), stock, customStroke, strokeStart, strokeEnd, cp, rp, sl, an, ji, so, ra, de, entry, exitRun);

    height = -d;
    normalTS = GlslStudies_NormalFromHeights(-d, -dx, -dy, e, normalStrength);
    distanceField = d;
    cutDepth = d - stock;
}
