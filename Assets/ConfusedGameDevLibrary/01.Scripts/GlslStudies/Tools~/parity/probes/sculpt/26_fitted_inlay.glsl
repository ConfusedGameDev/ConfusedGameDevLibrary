#version 300 es
// Parity probe for sculpt/26_fitted_inlay: fittedInlay() on a flat slab (stock 0, z = 0) with a band of
// half width .04 along a rounded rectangle (half size .7 x .45, radius .15) plus a centre disc (radius
// .22), bed depth .087, insert top .009, clearance .0025, as the node hosts it.
// R = 0.2 + height / 0.012 with height = -assembled distance (host face 0, insert top 0.009, clearance
// gap slightly below 0), G = material (1 insert), B = host distance / 0.087 (bed depth under the design).
// Patch p in [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 2.;
    vec2 q = abs(p) - vec2(.7, .45) + .15;
    float rect = length(max(q, 0.)) + min(max(q.x, q.y), 0.) - .15;
    float outline = min(abs(rect) - .04, length(p) - .22);
    FittedInlay f = fittedInlay(0., outline, 0., .087, .009, .0025);
    fragColor = vec4(clamp(.2 - f.d / .012, 0., 1.), float(f.material), clamp(f.host / .087, 0., 1.), 1.);
}
