#version 300 es
// Parity probe for materials/12_kelp: kelpRibbon(p, span, ruffle, tear, spec) on the mid-plane section y = 0
// (node parity). R = top-down height / 0.026, height = solid thickness `body` inside the planform
// (lamina ~0.17, midrib ~0.5, bladder domes ~0.9, 0 outside); planform = band (edge < 1) minus cuts (tear < 1).
// G = midrib mask, B = bladder mask (both inside the planform only).
// Frond centred, span (.065, .9), ruffle .5, tear .5, p.xz in [-1.1, 1.1]^2 (the node's default hosting).
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = (gl_FragCoord.xy / uResolution - .5) * 2.2;
    KelpRibbon k = kelpRibbon(vec3(q.x, 0., q.y), vec2(.065, .9), .5, .5, kelpSpec());
    float m = (k.edge < 1. && k.tear < 1.) ? 1. : 0.;
    fragColor = vec4(clamp(k.body * m / .026, 0., 1.), k.midrib * m, k.bladder * m, 1.);
}
