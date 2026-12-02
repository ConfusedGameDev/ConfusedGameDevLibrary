#version 300 es
// Parity probe for sculpt/24_outline_stamp: outlineStamp() on a flat slab (stock 0, face height 0) with a
// rounded rectangle (half size .6 x .4, radius .12) minus a round counter (radius .15), emboss .087,
// draft .2, shoulder .04, backing .22, as the node hosts it.
// R = 0.1 + height / 0.11 with height = -distance (face 0, cap 0.087),
// G = ink mask (outline < 0), B = 0.5 + outline. Patch p in [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 2.;
    vec2 q = abs(p) - vec2(.6, .4) + .12;
    float rect = length(max(q, 0.)) + min(max(q.x, q.y), 0.) - .12;
    float outline = max(rect, .15 - length(p));
    float d = outlineStamp(0., outline, 0., .087, .2, .04, .22);
    fragColor = vec4(clamp(.1 - d / .11, 0., 1.), step(outline, 0.), clamp(.5 + outline, 0., 1.), 1.);
}
