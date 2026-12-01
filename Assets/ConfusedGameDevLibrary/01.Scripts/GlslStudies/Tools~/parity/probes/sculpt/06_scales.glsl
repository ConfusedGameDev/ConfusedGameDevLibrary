#version 300 es
// Parity probe for sculpt/06_scales: raw scales() output with the default spec
// over the lattice patch uv in [0, 6]^2 column pitches (the default Scale of the node).
// R = h / 0.17 (bare skin 0; scalesBound() gives hmax ~0.16 for the defaults), G = overlap slot mask, B = per-scale id.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 uv = gl_FragCoord.xy / uResolution * 6.;
    Scales r = scales(uv, scalesSpec());
    fragColor = vec4(clamp(r.h / .17, 0., 1.), r.overlap, r.id, 1.);
}
