// GLSL Studies: Shader Graph node for sculpt/26_fitted_inlay (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/26_fitted_inlay.glsl (MIT). See Third Party Notices.md.
// The study seats an insert in a bed cut from one closed outline and returns the assembled exterior,
// both solids and a material id. The node hosts it on a flat slab with a built-in design centred on
// uv = 0.5: a rounded-rectangle band (a frame line) plus a centre disc. Height = -(assembled distance)
// evaluated on the face (a first-order relief: the insert top level is exact, the clearance gap shows as
// a groove about half its width deep). Material is 1 on the insert, 0 on the host.
// Raw operator: Stock In is the stock distance at the surface (0 = the untouched slab; wire the Distance
// of a previous sculpt operator to compose). With Use Custom Outline on, Outline Distance (negative
// inside the design) replaces the built-in design; the built-in normal then ignores it, derive the
// normal from Height.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/26_fitted_inlay.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

// Signed design outline: a band of half width bandWidth along a rounded rectangle, plus a centre disc.
float GlslStudies_FittedInlay_Outline(float2 p, float2 halfSize, float radius, float bandWidth, float discRadius)
{
    float2 q = abs(p) - halfSize + radius;
    float rect = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
    return min(abs(rect) - bandWidth, length(p) - discRadius);
}

gs_sculpt_fitted_inlay_FittedInlay GlslStudies_FittedInlay_At(float2 p, float stock, bool customOutline,
    float outlineIn, float2 halfSize, float radius, float bandWidth, float discRadius,
    float bedDepth, float top, float clearance, out float outline)
{
    outline = customOutline ? outlineIn : GlslStudies_FittedInlay_Outline(p, halfSize, radius, bandWidth, discRadius);
    return gs_sculpt_fitted_inlay_fittedInlay(stock, outline, 0.0, bedDepth, top, clearance);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.fitted_inlay</sg:ProviderKey>
///     <sg:DisplayName>Fitted Inlay</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Fitted Inlay</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, inlay, marquetry, insert, seat, clearance, brass, wood, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Insert seated in a matching bed with a per-side clearance gap, on a flat slab with a built-in frame band plus centre disc centred on uv 0.5; outputs the assembled relief, host and insert distances and a material id. Stock In composes with a previous operator and Use Custom Outline feeds your own signed outline, then take the normal from Height (glsl-studies sculpt/26_fitted_inlay). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "stock"><sg:DisplayName>Stock In</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "frameHalfSize"><sg:DisplayName>Frame Half Size</sg:DisplayName><sg:Default>0.7, 0.45</sg:Default></paramhints>
/// <paramhints name = "frameRadius"><sg:DisplayName>Frame Corner Radius</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.15</sg:Default></paramhints>
/// <paramhints name = "bandWidth"><sg:DisplayName>Band Half Width</sg:DisplayName><sg:Range>0, 0.2</sg:Range><sg:Default>0.04</sg:Default></paramhints>
/// <paramhints name = "discRadius"><sg:DisplayName>Disc Radius</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.22</sg:Default></paramhints>
/// <paramhints name = "bedDepth"><sg:DisplayName>Bed Depth</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.087</sg:Default></paramhints>
/// <paramhints name = "top"><sg:DisplayName>Insert Top</sg:DisplayName><sg:Range>-0.2, 0.2</sg:Range><sg:Default>0.009</sg:Default></paramhints>
/// <paramhints name = "clearance"><sg:DisplayName>Clearance</sg:DisplayName><sg:Range>0, 0.05</sg:Range><sg:Default>0.0025</sg:Default></paramhints>
/// <paramhints name = "customOutline"><sg:DisplayName>Use Custom Outline</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "outlineIn"><sg:DisplayName>Outline Distance</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.001</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "distanceField"><sg:DisplayName>Distance</sg:DisplayName></paramhints>
/// <paramhints name = "hostDistance"><sg:DisplayName>Host Distance</sg:DisplayName></paramhints>
/// <paramhints name = "insertDistance"><sg:DisplayName>Insert Distance</sg:DisplayName></paramhints>
/// <paramhints name = "material"><sg:DisplayName>Material (0 Host, 1 Insert)</sg:DisplayName></paramhints>
/// <paramhints name = "outline"><sg:DisplayName>Outline</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_FittedInlay(
    float2 uv, float scale, float stock, float2 frameHalfSize, float frameRadius, float bandWidth, float discRadius,
    float bedDepth, float top, float clearance, bool customOutline, float outlineIn,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float distanceField, out float hostDistance,
    out float insertDistance, out float material, out float outline)
{
    // Shader Graph does not enforce slider ranges in code (upstream clamps the clearance itself).
    float2 hs = max(frameHalfSize, 1e-3);
    float fr = clamp(frameRadius, 0.0, min(hs.x, hs.y));
    float bw = max(bandWidth, 0.0);
    float dr = max(discRadius, 0.0);
    float bd = max(bedDepth, 0.0);
    float tp = clamp(top, -0.2, 0.2);
    float cl = max(clearance, 0.0);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    float o, ox, oy;
    gs_sculpt_fitted_inlay_FittedInlay r = GlslStudies_FittedInlay_At(p, stock, customOutline, outlineIn, hs, fr, bw, dr, bd, tp, cl, o);
    float dx = GlslStudies_FittedInlay_At(p + float2(e, 0), stock, customOutline, outlineIn, hs, fr, bw, dr, bd, tp, cl, ox).d;
    float dy = GlslStudies_FittedInlay_At(p + float2(0, e), stock, customOutline, outlineIn, hs, fr, bw, dr, bd, tp, cl, oy).d;

    height = -r.d;
    normalTS = GlslStudies_NormalFromHeights(-r.d, -dx, -dy, e, normalStrength);
    distanceField = r.d;
    hostDistance = r.host;
    insertDistance = r.insert;
    material = (float)r.material;
    outline = o;
}
