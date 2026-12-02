#version 300 es
// Parity probe for sculpt/23_profile_engrave: profileEngrave() on a flat slab (stock 0, z = 0) along a
// ring (radius .55) plus a straight stroke (half length .8, angle .6 rad), V cutter, depth .1,
// half angle .57, as the node hosts it.
// R = 0.9 + height / 0.07 with height = -distance (face 0, V floor about -0.054),
// G = cut mask (distance > 0), B = path distance / 0.4. Patch p in [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 2.;
    vec2 le = .8 * vec2(cos(.6), sin(.6));
    float t = clamp(dot(p, le) / dot(le, le), -1., 1.);
    float radial = min(abs(length(p) - .55), length(p - le * t));
    float d = profileEngrave(0., radial, 0., .1, ENGRAVE_V, .06, .57);
    fragColor = vec4(clamp(.9 - d / .07, 0., 1.), step(1e-5, d), clamp(radial / .4, 0., 1.), 1.);
}
