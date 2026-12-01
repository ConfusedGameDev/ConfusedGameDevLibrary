// GLSL Studies: Shader Graph node for sculpt/27_pinch_crease (Tier A). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies sculpt/lib/27_pinch_crease.glsl (MIT). See Third Party Notices.md.
// The study turns a signed transverse distance to a stroke into a relief height plus an inverse warp
// (Source Shift) that drags existing surface detail towards the stroke. The node hosts it on a flat slab
// with a built-in layout centred on uv = 0.5: Strokes parallel wavy strokes along U, Stroke Spacing
// apart, tapering out towards Stroke Half Length; with Alternate on, every second stroke is a crease
// (ridge sign flipped). The slab itself has no detail, so the warp is returned for the caller: sample
// your own detail at Warped UV (uv shifted across the stroke by Source Shift) and add Height on top.
// Raw operator: with Use Custom Stroke on, Transverse Distance and Envelope feed pinchCrease directly
// (Warped UV is then just uv, the stroke direction being unknown, and the built-in normal ignores the
// custom distance: derive it from Height).
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/sculpt/27_pinch_crease.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

// x = signed transverse distance used, env = envelope used, across = unit direction across the stroke.
gs_sculpt_pinch_crease_PinchCrease GlslStudies_PinchCrease_At(float2 p, bool customStroke, float xIn, float envIn,
    float strokes, float spacing, float waveAmp, float waveFreq, float halfLength, float alternate,
    float width, float draw, float ridge, float sharpness, out float x, out float env, out float2 across)
{
    if (customStroke)
    {
        x = xIn;
        env = envIn;
        across = float2(0.0, 0.0);
        return gs_sculpt_pinch_crease_pinchCrease(x, width, draw, ridge, env, sharpness);
    }
    // Strokes k = -kmax .. kmax follow y = k * spacing + waveAmp * sin(waveFreq * x).
    float kmax = 0.5 * (strokes - 1.0);
    float yy = p.y - waveAmp * sin(waveFreq * p.x);
    float k = clamp(round(yy / spacing + kmax) - kmax, -kmax, kmax);
    float slope = waveAmp * waveFreq * cos(waveFreq * p.x);
    float ns = rsqrt(1.0 + slope * slope);
    x = (yy - k * spacing) * ns;
    env = 1.0 - smoothstep(0.55 * halfLength, halfLength, abs(p.x));
    across = float2(-slope, 1.0) * ns;
    float index = round(k + kmax);
    float sgn = (alternate > 0.5 && frac(0.5 * index) > 0.25) ? -1.0 : 1.0;
    return gs_sculpt_pinch_crease_pinchCrease(x, width, draw, sgn * ridge, env, sharpness);
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.sculpt.pinch_crease</sg:ProviderKey>
///     <sg:DisplayName>Pinch Crease</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Sculpt</sg:SearchCategory>
///     <sg:SearchName>Pinch Crease</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, pinch, crease, fold, ridge, wax, clay, warp, sculpt</sg:SearchTerms>
///     <sg:Tooltip>Pinched ridges and creases along wavy strokes on a flat slab (built-in layout centred on uv 0.5), with the inverse warp returned as Source Shift and Warped UV for sampling your own detail; Use Custom Stroke feeds a raw transverse distance and envelope, then take the normal from Height (glsl-studies sculpt/27_pinch_crease). Units are (uv - 0.5) * Scale.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>2</sg:Default></paramhints>
/// <paramhints name = "strokes"><sg:DisplayName>Strokes</sg:DisplayName><sg:Range>1, 9</sg:Range><sg:Default>3</sg:Default></paramhints>
/// <paramhints name = "strokeSpacing"><sg:DisplayName>Stroke Spacing</sg:DisplayName><sg:Range>0.05, 2</sg:Range><sg:Default>0.5</sg:Default></paramhints>
/// <paramhints name = "waveAmplitude"><sg:DisplayName>Wave Amplitude</sg:DisplayName><sg:Range>0, 0.5</sg:Range><sg:Default>0.12</sg:Default></paramhints>
/// <paramhints name = "waveFrequency"><sg:DisplayName>Wave Frequency</sg:DisplayName><sg:Range>0, 10</sg:Range><sg:Default>2.45</sg:Default></paramhints>
/// <paramhints name = "strokeHalfLength"><sg:DisplayName>Stroke Half Length</sg:DisplayName><sg:Range>0.05, 4</sg:Range><sg:Default>0.95</sg:Default></paramhints>
/// <paramhints name = "alternate"><sg:DisplayName>Alternate Ridge / Crease</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "width"><sg:DisplayName>Half Width</sg:DisplayName><sg:Range>0.01, 1</sg:Range><sg:Default>0.225</sg:Default></paramhints>
/// <paramhints name = "draw"><sg:DisplayName>Draw</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.18</sg:Default></paramhints>
/// <paramhints name = "ridge"><sg:DisplayName>Ridge Height</sg:DisplayName><sg:Range>-0.3, 0.3</sg:Range><sg:Default>0.106</sg:Default></paramhints>
/// <paramhints name = "sharpness"><sg:DisplayName>Sharpness</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.75</sg:Default></paramhints>
/// <paramhints name = "customStroke"><sg:DisplayName>Use Custom Stroke</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "transverse"><sg:DisplayName>Transverse Distance</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "envelope"><sg:DisplayName>Envelope</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "normalStep"><sg:DisplayName>Normal Step</sg:DisplayName><sg:Default>0.002</sg:Default></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "sourceShift"><sg:DisplayName>Source Shift</sg:DisplayName></paramhints>
/// <paramhints name = "warpedUV"><sg:DisplayName>Warped UV</sg:DisplayName></paramhints>
/// <paramhints name = "strokeDistance"><sg:DisplayName>Stroke Distance</sg:DisplayName></paramhints>
/// <paramhints name = "envelopeMask"><sg:DisplayName>Envelope Mask</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sculpt_PinchCrease(
    float2 uv, float scale, float strokes, float strokeSpacing, float waveAmplitude, float waveFrequency,
    float strokeHalfLength, float alternate, float width, float draw, float ridge, float sharpness,
    bool customStroke, float transverse, float envelope,
    float normalStrength, float normalStep,
    out float height, out float3 normalTS, out float sourceShift, out float2 warpedUV, out float strokeDistance,
    out float envelopeMask)
{
    // Shader Graph does not enforce slider ranges in code (upstream clamps draw, envelope and sharpness).
    float n = clamp(round(strokes), 1.0, 9.0);
    float sp = max(strokeSpacing, 1e-3);
    float wa = max(waveAmplitude, 0.0);
    float wf = max(waveFrequency, 0.0);
    float hl = max(strokeHalfLength, 1e-3);
    float w = max(width, 1e-4);
    // Built-in strokes must not overlap (one stroke is evaluated per point): keep the footprint inside
    // half the spacing, measured across the steepest part of the wave.
    if (!customStroke) w = min(w, 0.5 * sp * rsqrt(1.0 + wa * wa * wf * wf));
    float ri = clamp(ridge, -0.3, 0.3);
    float2 p = (uv - 0.5) * scale;
    float e = max(normalStep, 1e-5);

    float x, env, x1, env1;
    float2 across, across1;
    gs_sculpt_pinch_crease_PinchCrease r = GlslStudies_PinchCrease_At(p, customStroke, transverse, envelope,
        n, sp, wa, wf, hl, alternate, w, draw, ri, sharpness, x, env, across);
    float hx = GlslStudies_PinchCrease_At(p + float2(e, 0), customStroke, transverse, envelope,
        n, sp, wa, wf, hl, alternate, w, draw, ri, sharpness, x1, env1, across1).height;
    float hy = GlslStudies_PinchCrease_At(p + float2(0, e), customStroke, transverse, envelope,
        n, sp, wa, wf, hl, alternate, w, draw, ri, sharpness, x1, env1, across1).height;

    height = r.height;
    normalTS = GlslStudies_NormalFromHeights(r.height, hx, hy, e, normalStrength);
    sourceShift = r.sourceShift;
    float sc = abs(scale) > 1e-6 ? scale : 1.0;
    warpedUV = uv + across * (r.sourceShift / sc);
    strokeDistance = x;
    envelopeMask = saturate(env);
}
