// GLSL Studies: Shader Graph node for sculpt/25_stepped_pocket (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/25_stepped_pocket.glsl (MIT). See Third Party Notices.md.
// The study mills a pocket with a ledge (rebate) and a deeper floor inside a closed outline. The node
// hosts it on a flat slab with upstream's own pocketRectangle outline centred on uv = 0.5.
// Height = -(returned distance) evaluated on the face (a first-order relief: ledge and floor levels are
// exact, the vertical walls come out at 45 degrees).
// Raw operator: Stock In is the stock distance at the surface (0 = the untouched slab; wire the Distance
// of a previous sculpt operator to compose). With Use Custom Outline on, Outline Distance (negative
// inside the pocket) replaces the rectangle; the built-in normal then ignores it, derive the normal
// from Height.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/25_stepped_pocket.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

float GlslStudies_SteppedPocket_At(float2 p, float stock, bool customOutline, float outlineIn, float2 halfSize,
                                   float radius, float firstDepth, float floorDepth, float ledge, out float outline)
{
    outline = customOutline ? outlineIn : gs_sculpt_stepped_pocket_pocketRectangle(p, halfSize, radius);
    return gs_sculpt_stepped_pocket_steppedPocket(stock, outline, 0.0, firstDepth, floorDepth, ledge);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.stepped_pocket</sg:ProviderKey>
///     <sg:DisplayName>Stepped Pocket</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Stepped Pocket</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, pocket, rebate, ledge, counterbore, milled, recess, housing, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Milled pocket with a ledge and a deeper floor in a flat slab, using a built-in rounded rectangle centred on uv 0.5; Stock In composes with a previous operator and Use Custom Outline feeds your own signed outline, then take the normal from Height (glsl-studies sculpt/25_stepped_pocket). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "stock"><sg:DisplayName>Stock In</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "pocketHalfSize"><sg:DisplayName>Pocket Half Size</sg:DisplayName><sg:Default>0.7, 0.45</sg:Default></paramhints>
/// <paramhints name = "pocketRadius"><sg:DisplayName>Pocket Corner Radius</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "firstDepth"><sg:DisplayName>Ledge Depth</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.065</sg:Default></paramhints>
/// <paramhints name = "floorDepth"><sg:DisplayName>Floor Depth</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.24</sg:Default></paramhints>
/// <paramhints name = "ledge"><sg:DisplayName>Ledge Width</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.125</sg:Default></paramhints>
/// <paramhints name = "customOutline"><sg:DisplayName>Use Custom Outline</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "outlineIn"><sg:DisplayName>Outline Distance</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distanceField"><sg:DisplayName>Distance</sg:DisplayName></paramhints>
/// <paramhints name = "pocketMask"><sg:DisplayName>Pocket Mask</sg:DisplayName></paramhints>
/// <paramhints name = "floorMask"><sg:DisplayName>Floor Mask</sg:DisplayName></paramhints>
/// <paramhints name = "outline"><sg:DisplayName>Outline</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_SteppedPocket(
    float2 uv, float scale, float stock, float2 pocketHalfSize, float pocketRadius,
    float firstDepth, float floorDepth, float ledge, bool customOutline, float outlineIn,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distanceField, out float pocketMask, out float floorMask,
    out float outline)
{
    // Shader Graph does not enforce slider ranges in code (upstream clamps the radius and ledge itself).
    float2 hs = max(pocketHalfSize, 1e-3);
    float fd = max(firstDepth, 0.0);
    float fl = max(floorDepth, 0.0);
    float le = max(ledge, 0.0);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    float o, ox, oy;
    float d = GlslStudies_SteppedPocket_At(p, stock, customOutline, outlineIn, hs, pocketRadius, fd, fl, le, o);
    float dx = GlslStudies_SteppedPocket_At(p + float2(e, 0), stock, customOutline, outlineIn, hs, pocketRadius, fd, fl, le, ox);
    float dy = GlslStudies_SteppedPocket_At(p + float2(0, e), stock, customOutline, outlineIn, hs, pocketRadius, fd, fl, le, oy);

    height = -d;
    normalTS = GlslStudies_NormalFromHeights(-d, -dx, -dy, e, normalStrength);
    distanceField = d;
    pocketMask = (o < 0.0 && max(fd, fl) > 0.0) ? 1.0 : 0.0;
    floorMask = (o + le < 0.0 && fl > 0.0) ? 1.0 : 0.0;
    outline = o;
}
