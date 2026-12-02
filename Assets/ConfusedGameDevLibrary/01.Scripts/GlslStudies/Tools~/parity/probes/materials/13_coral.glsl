#version 300 es
// Parity probe for materials/13_coral: coralFork(p, 1., growth 1, spec) on the vertical section plane that
// contains stem 0 (node parity). R = height / 0.06, height = max(-d, 0) = depth inside the section
// (world units of 10 cm; branch axes are ridges ~0.03-0.08 high), 0 outside the colony;
// G = growing-tip mask, B = relief weight (corallite-bearing surface), both inside the section only.
// Section coords (x outward along stem 0, y up) = (uv - (0.35, 0.05)) * 1.6 (the node's default hosting).
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    CoralForkSpec s = coralForkSpec();
    float A = coralFork_stemAz(0, coralFork_nStems(s), s);
    vec2 q = (gl_FragCoord.xy / uResolution - vec2(.35, .05)) * 1.6;
    CoralFork c = coralFork(vec3(cos(A) * q.x, q.y, sin(A) * q.x), 1., 1., s);
    float m = c.d <= 0. ? 1. : 0.;
    fragColor = vec4(clamp(max(-c.d, 0.) / .06, 0., 1.), c.tip * m, c.relief * m, 1.);
}
