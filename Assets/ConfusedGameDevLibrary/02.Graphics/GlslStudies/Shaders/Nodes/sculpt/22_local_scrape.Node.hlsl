// GLSL Studies: Shader Graph node for sculpt/22_local_scrape (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/22_local_scrape.glsl (MIT). See Third Party Notices.md.
// The study removes a finite flat-ended, round-rimmed tool (swept along its local X axis) from a stock
// distance field. The node hosts localScrapeStroke on a flat slab: one stroke centred on Stroke Centre
// (relative to uv = 0.5), its finished plane Depth below the slab face and tilted by Tilt along the
// stroke, so the cut runs out to the surface at one end. Height = -(returned distance) evaluated on the
// face (a first-order relief: the land is exact, the side walls come out at 45 degrees).
// Raw operator: Stock In is the stock distance at the surface (0 = the untouched slab; wire the Distance
// of a previous sculpt operator to compose). With Use Custom Tool Point on, Tool Point is passed straight
// to the operator; the built-in normal then ignores it, derive the normal from Height.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/22_local_scrape.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

float GlslStudies_LocalScrape_At(float2 p, float stock, bool customTool, float3 toolPoint, float2 center,
                                 float2 dir, float2 tilt, float depth, float halfTravel, float radius,
                                 float reach, float shoulder)
{
    float3 tp = toolPoint;
    if (!customTool)
    {
        // Tool frame: X along the stroke (tilted out of the face by tilt = (cos, sin)), Y across it,
        // Z out of the stock; origin on the finished plane, `depth` below the face under the stroke centre.
        float2 q = p - center;
        float along = dot(q, dir);
        tp = float3(along * tilt.x + depth * tilt.y, dot(q, float2(-dir.y, dir.x)), depth * tilt.x - along * tilt.y);
    }
    return gs_sculpt_local_scrape_localScrapeStroke(stock, tp, halfTravel, radius, reach, shoulder);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.local_scrape</sg:ProviderKey>
///     <sg:DisplayName>Local Scrape</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Local Scrape</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, scrape, planar cut, flat tool, stroke, track, stone, sculpt</sg:SearchTerms>
///     <sg:Tooltip>One swept flat-ended scrape with a rounded rim cut into a flat slab, tilted so it runs out at one end; Stock In composes with a previous operator and Use Custom Tool Point feeds the raw tool-frame point, then take the normal from Height (glsl-studies sculpt/22_local_scrape). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "stock"><sg:DisplayName>Stock In</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "strokeCenter"><sg:DisplayName>Stroke Centre</sg:DisplayName><sg:Default>0, 0</sg:Default></paramhints>
/// <paramhints name = "strokeAngle"><sg:DisplayName>Stroke Angle (rad)</sg:DisplayName><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "tilt"><sg:DisplayName>Tilt (rad)</sg:DisplayName><sg:Range>-0.5, 0.5</sg:Range><sg:Default>0.08</sg:Default></paramhints>
/// <paramhints name = "depth"><sg:DisplayName>Depth</sg:DisplayName><sg:Range>0, 0.4</sg:Range><sg:Default>0.06</sg:Default></paramhints>
/// <paramhints name = "halfTravel"><sg:DisplayName>Half Travel</sg:DisplayName><sg:Range>0, 2</sg:Range><sg:Default>0.45</sg:Default></paramhints>
/// <paramhints name = "radius"><sg:DisplayName>Radius</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.3</sg:Default></paramhints>
/// <paramhints name = "reach"><sg:DisplayName>Reach</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.4</sg:Default></paramhints>
/// <paramhints name = "shoulder"><sg:DisplayName>Shoulder</sg:DisplayName><sg:Range>0, 0.3</sg:Range><sg:Default>0.05</sg:Default></paramhints>
/// <paramhints name = "customTool"><sg:DisplayName>Use Custom Tool Point</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "toolPoint"><sg:DisplayName>Tool Point</sg:DisplayName><sg:Default>0, 0, 0</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distanceField"><sg:DisplayName>Distance</sg:DisplayName></paramhints>
/// <paramhints name = "cutDepth"><sg:DisplayName>Cut Depth</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_LocalScrape(
    float2 uv, float scale, float stock, float2 strokeCenter, float strokeAngle, float tilt, float depth,
    float halfTravel, float radius, float reach, float shoulder, bool customTool, float3 toolPoint,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distanceField, out float cutDepth)
{
    // Shader Graph does not enforce slider ranges in code (upstream clamps shoulder and travel itself).
    float ra = max(radius, 0.0);
    float re = max(reach, 0.0);
    float de = clamp(depth, 0.0, re);
    float ti = clamp(tilt, -0.5, 0.5);
    float2 dir = float2(cos(strokeAngle), sin(strokeAngle));
    float2 tl = float2(cos(ti), sin(ti));
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    float d = GlslStudies_LocalScrape_At(p, stock, customTool, toolPoint, strokeCenter, dir, tl, de, halfTravel, ra, re, shoulder);
    float dx = GlslStudies_LocalScrape_At(p + float2(e, 0), stock, customTool, toolPoint, strokeCenter, dir, tl, de, halfTravel, ra, re, shoulder);
    float dy = GlslStudies_LocalScrape_At(p + float2(0, e), stock, customTool, toolPoint, strokeCenter, dir, tl, de, halfTravel, ra, re, shoulder);

    height = -d;
    normalTS = GlslStudies_NormalFromHeights(-d, -dx, -dy, e, normalStrength);
    distanceField = d;
    cutDepth = d - stock;
}
