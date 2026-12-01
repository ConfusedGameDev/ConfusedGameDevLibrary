#version 300 es
// Parity probe for materials/05_citrus: raw citrusCut() output (node parity), radius .45, 10 segments,
// seed 0. One quadrant of the cut face: p in [0, .5]^2, fruit axis at the lower-left corner.
// R = .5 + h / radius * 60 (relief is about +-.007 radius), G = cut sac mask, B = pith mask.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution * .5;
    CitrusCut c = citrusCut(p, .45, 10., 0., citrusSpec());
    fragColor = vec4(clamp(.5 + c.h / .45 * 60., 0., 1.), c.vesMask, c.pith, 1.);
}
