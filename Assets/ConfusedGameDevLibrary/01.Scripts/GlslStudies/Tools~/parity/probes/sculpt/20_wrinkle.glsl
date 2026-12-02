#version 300 es
// Parity probe for sculpt/20_wrinkle: raw wrinkle() height field, default spec, as the node hosts it.
// R = 0.05 + height / 0.4 (valleys at 0, crests up to about 0.33), G = valley (crease) mask,
// B = compression envelope. Plane patch p in [0, 6]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution * 6.;
    Wrinkle r = wrinkle(p, wrinkleSpec());
    fragColor = vec4(clamp(.05 + r.h / .4, 0., 1.), r.crease, r.compression, 1.);
}
