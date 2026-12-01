#version 300 es
// Parity probe for materials/02_brocade: raw silkBrocade() output (node parity), repeat .4, loft .00045.
// R = h / .001 (hmax ~ .0009), G = gold float coverage, B = floss float coverage.
// 0.1 x 0.1 world patch (60 warps): satin ground, gold rows and floss of the motif.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = vec2(.1, .1) + gl_FragCoord.xy / uResolution * .1;
    Brocade b = silkBrocade(p, .4, .00045, silkBrocadeSpec());
    fragColor = vec4(clamp(b.h / .001, 0., 1.), b.gold, b.floss, 1.);
}
