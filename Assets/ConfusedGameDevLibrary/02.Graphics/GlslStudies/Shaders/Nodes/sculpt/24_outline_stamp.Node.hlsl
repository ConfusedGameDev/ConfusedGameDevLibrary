// GLSL Studies: Shader Graph node for sculpt/24_outline_stamp (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/24_outline_stamp.glsl (MIT). See Third Party Notices.md.
// The study embosses (Amount > 0) or debosses (Amount < 0) a closed signed outline on a face. The node
// hosts it on a flat slab with a built-in outline centred on uv = 0.5: a rounded rectangle with a round
// counter (an open island) in its middle. Height = -(returned distance) evaluated on the face (a
// first-order relief: cap and floor levels are exact, the drafted walls come out at about 45 degrees).
// Raw operator: Stock In is the stock distance at the surface (0 = the untouched slab; wire the Distance
// of a previous sculpt operator to compose). With Use Custom Outline on, Outline Distance (negative
// inside the ink) replaces the built-in shape; the built-in normal then ignores it, derive the normal
// from Height.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/24_outline_stamp.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

// Signed outline: rounded rectangle minus a centred disc (negative inside the ink).
float GlslStudies_OutlineStamp_Outline(float2 p, float2 halfSize, float radius, float counterRadius)
{
    float2 q = abs(p) - halfSize + radius;
    float rect = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
    return max(rect, counterRadius - length(p));
}

float GlslStudies_OutlineStamp_At(float2 p, float stock, bool customOutline, float outlineIn, float2 halfSize,
                                  float radius, float counterRadius, float amount, float draft, float shoulder,
                                  float backing, out float outline)
{
    outline = customOutline ? outlineIn : GlslStudies_OutlineStamp_Outline(p, halfSize, radius, counterRadius);
    return gs_sculpt_outline_stamp_outlineStamp(stock, outline, 0.0, amount, draft, shoulder, backing);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.outline_stamp</sg:ProviderKey>
///     <sg:DisplayName>Outline Stamp</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Outline Stamp</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, emboss, deboss, stamp, relief, seal, die, outline, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Emboss (Amount above 0) or deboss (below 0) of a closed outline on a flat slab with drafted walls and a rounded cap, using a built-in rounded rectangle with a round counter centred on uv 0.5; Stock In composes with a previous operator and Use Custom Outline feeds your own signed outline, then take the normal from Height (glsl-studies sculpt/24_outline_stamp). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "stock"><sg:DisplayName>Stock In</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "shapeHalfSize"><sg:DisplayName>Shape Half Size</sg:DisplayName><sg:Default>0.6, 0.4</sg:Default></paramhints>
/// <paramhints name = "shapeRadius"><sg:DisplayName>Shape Corner Radius</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "counterRadius"><sg:DisplayName>Counter Radius</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "amount"><sg:DisplayName>Amount</sg:DisplayName><sg:Range>-0.3, 0.3</sg:Range><sg:Default>0.087</sg:Default></paramhints>
/// <paramhints name = "draft"><sg:DisplayName>Draft</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.2</sg:Default></paramhints>
/// <paramhints name = "shoulder"><sg:DisplayName>Shoulder</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "backing"><sg:DisplayName>Backing</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "customOutline"><sg:DisplayName>Use Custom Outline</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "outlineIn"><sg:DisplayName>Outline Distance</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distanceField"><sg:DisplayName>Distance</sg:DisplayName></paramhints>
/// <paramhints name = "inkMask"><sg:DisplayName>Ink Mask</sg:DisplayName></paramhints>
/// <paramhints name = "outline"><sg:DisplayName>Outline</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_OutlineStamp(
    float2 uv, float scale, float stock, float2 shapeHalfSize, float shapeRadius, float counterRadius,
    float amount, float draft, float shoulder, float backing, bool customOutline, float outlineIn,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distanceField, out float inkMask, out float outline)
{
    // Shader Graph does not enforce slider ranges in code (upstream clamps draft and shoulder itself).
    float2 hs = max(shapeHalfSize, 1e-3);
    float sr = clamp(shapeRadius, 0.0, min(hs.x, hs.y));
    float cr = max(counterRadius, 0.0);
    float am = clamp(amount, -0.3, 0.3);
    float ba = max(backing, 0.0);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    float o, ox, oy;
    float d = GlslStudies_OutlineStamp_At(p, stock, customOutline, outlineIn, hs, sr, cr, am, draft, shoulder, ba, o);
    float dx = GlslStudies_OutlineStamp_At(p + float2(e, 0), stock, customOutline, outlineIn, hs, sr, cr, am, draft, shoulder, ba, ox);
    float dy = GlslStudies_OutlineStamp_At(p + float2(0, e), stock, customOutline, outlineIn, hs, sr, cr, am, draft, shoulder, ba, oy);

    height = -d;
    normalTS = GlslStudies_NormalFromHeights(-d, -dx, -dy, e, normalStrength);
    distanceField = d;
    inkMask = o < 0.0 ? 1.0 : 0.0;
    outline = o;
}
