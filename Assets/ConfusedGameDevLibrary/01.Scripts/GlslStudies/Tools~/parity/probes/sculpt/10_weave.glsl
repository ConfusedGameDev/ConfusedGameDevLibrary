#version 300 es
// Parity probe for sculpt/10_weave: raw weave() output with the default 2/2 twill spec.
// R = 0.3 + height (pitch units), G = warp mask, B = crossing shadow. 8 x 8 threads.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution * 8.;
    Weave w = weave(p, weaveSpec());
    fragColor = vec4(clamp(.3 + w.h, 0., 1.), w.warp, w.occ, 1.);
}
