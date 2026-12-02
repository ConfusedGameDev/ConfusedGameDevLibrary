// GLSL Studies: helpers shared by the hand-written Shader Graph node wrappers.
#ifndef GLSL_STUDIES_NODE_COMMON_INCLUDED
#define GLSL_STUDIES_NODE_COMMON_INCLUDED

// Upstream studies write display-referred (sRGB) colours straight to the canvas.
float3 GlslStudies_SRGBToLinear(float3 c)
{
    c = saturate(c);
    float3 lo = c / 12.92;
    float3 hi = pow((c + 0.055) / 1.055, 2.4);
    return lerp(hi, lo, step(c, 0.04045));
}

// Shader Graph colours arrive linear; a study's colour parameters are display-referred (sRGB) like its code.
float3 GlslStudies_LinearToSRGB(float3 c)
{
    c = max(c, 0.0);
    float3 lo = c * 12.92;
    float3 hi = 1.055 * pow(c, 1.0 / 2.4) - 0.055;
    return lerp(hi, lo, step(c, 0.0031308));
}

// Tangent-space normal from height samples at p, p + (e, 0) and p + (0, e).
// Height and position are in the same units, so strength 1 is the true relief.
float3 GlslStudies_NormalFromHeights(float h, float hx, float hy, float e, float strength)
{
    float2 g = float2(hx - h, hy - h) / max(e, 1e-7);
    return normalize(float3(-g * strength, 1.0));
}

// Domain offset for a seed, large enough to decorrelate value noise.
float2 GlslStudies_SeedOffset(float seed)
{
    return seed * float2(17.317, 9.731);
}

// ---- Tier B (image-form) nodes: a whole upstream study mapped onto UV 0..1.

float GlslStudies_Luminance(float3 c)
{
    return dot(c, float3(0.2126, 0.7152, 0.0722));
}

// Study pixel coordinate for a UV. Scale zooms about the frame centre. `resolution` is the frame size the
// study assumes (it drives the study's own edge filtering); 0 derives it from the pixel footprint.
float2 GlslStudies_PatternFragCoord(float2 uv, float scale, float resolution, out float res)
{
    float2 st = (uv - 0.5) * scale + 0.5;
    float footprint = max(max(fwidth(st.x), fwidth(st.y)), 1e-6);
    res = resolution > 0.0 ? resolution : clamp(1.0 / footprint, 16.0, 8192.0);
    return st * res;
}

// Tangent-space normal from a height that is only known per pixel: the screen-space derivatives of the
// height are solved back into UV space. Costs no extra evaluation of the study; `strength` scales the
// slope, which is in height units per UV unit.
float3 GlslStudies_NormalFromScreenHeight(float2 uv, float h, float strength)
{
    float2 du = ddx(uv), dv = ddy(uv);
    float hx = ddx(h), hy = ddy(h);
    float det = du.x * dv.y - du.y * dv.x;
    float2 g = abs(det) > 1e-12 ? float2(hx * dv.y - hy * du.y, hy * du.x - hx * dv.x) / det : float2(0.0, 0.0);
    return normalize(float3(-g * strength, 1.0));
}

#endif // GLSL_STUDIES_NODE_COMMON_INCLUDED
