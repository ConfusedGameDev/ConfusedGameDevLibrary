#version 300 es
// Parity probe for materials/09_frost: frostDendrite(p, radius, branches, spec) (node parity).
// R = top-surface height / (0.018 * radius) inside the outline, 0 outside (arm crest at the hub ~0.9);
// G = ridge mask, B = facet mask (both inside the outline only). Crystal centred, radius .45 in a 1 x 1 tile.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution - .5;
    FrostDendrite r = frostDendrite(p, .45, 1., frostDendriteSpec());
    float m = r.d <= 0. ? 1. : 0.;
    fragColor = vec4(clamp(max(r.height, 0.) * m / (.018 * .45), 0., 1.), r.ridge * m, r.facet * m, 1.);
}
