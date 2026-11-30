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

#endif // GLSL_STUDIES_NODE_COMMON_INCLUDED
