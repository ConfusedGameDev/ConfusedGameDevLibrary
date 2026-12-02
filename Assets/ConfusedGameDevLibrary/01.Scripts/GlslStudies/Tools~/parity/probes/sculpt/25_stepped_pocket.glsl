#version 300 es
// Parity probe for sculpt/25_stepped_pocket: steppedPocket() on a flat slab (stock 0, z = 0) with
// pocketRectangle (half size .7 x .45, radius .15), ledge depth .065, floor depth .24, ledge width .125,
// as the node hosts it.
// R = 0.95 + height / 0.27 with height = -distance (face 0, ledge -0.065, floor -0.24),
// G = pocket mask (outline < 0), B = floor mask (outline + ledge < 0). Patch p in [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 2.;
    float outline = pocketRectangle(p, vec2(.7, .45), .15);
    float d = steppedPocket(0., outline, 0., .065, .24, .125);
    fragColor = vec4(clamp(.95 - d / .27, 0., 1.), step(outline, 0.), step(outline + .125, 0.), 1.);
}
