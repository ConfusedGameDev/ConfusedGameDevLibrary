#version 300 es
// Parity probe for sculpt/04_mudcrack: raw mudCrack() output with the default spec
// over the plane patch uv in [0, 3]^2 cells (the default Scale of the node).
// R = (h + 0.08) / 0.13 (gen-1 floor -0.07 -> 0.08, plate datum -> 0.62, lifted flakes up to ~0.93),
// G = crack depth mask, B = plate id.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 uv = gl_FragCoord.xy / uResolution * 3.;
    MudCrack r = mudCrack(uv, mudCrackSpec());
    fragColor = vec4(clamp((r.h + .08) / .13, 0., 1.), r.crack, r.plate, 1.);
}
