#version 300 es
// Parity probe for sculpt/01_terrace: raw terrace() output (node parity, PRD "Node parity").
// R = height / 1.5, G = tread mask, B = riser mask. Plane patch p in [0, 4]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution * 4.;
    float x = .25 * p.x + .08 * p.y;
    Terrace r = terrace(x, p, terraceSpec());
    fragColor = vec4(clamp(r.h / 1.5, 0., 1.), r.tread, r.riser, 1.);
}
