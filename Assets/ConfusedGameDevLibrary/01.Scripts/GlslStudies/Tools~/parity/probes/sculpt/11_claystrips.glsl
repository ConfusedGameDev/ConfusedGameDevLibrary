#version 300 es
// Parity probe for sculpt/11_claystrips: raw clayStrips() on the plane z = 0 (normal +Z, flow +X).
// R = clay height h / 2.4 (height units, cap 2.4 + bead), G = edge mask, B = strip id. 3 x 3 cells.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec3 p = vec3(gl_FragCoord.xy / uResolution * 3., 0.);
    ClayStrips r = clayStrips(p, vec3(1., 0., 0.), vec3(0., 0., 1.), clayStripsSpec());
    fragColor = vec4(clamp(r.h / 2.4, 0., 1.), r.edge, r.id, 1.);
}
