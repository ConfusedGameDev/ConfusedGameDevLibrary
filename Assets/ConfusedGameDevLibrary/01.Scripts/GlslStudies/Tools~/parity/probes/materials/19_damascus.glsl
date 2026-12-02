#version 300 es
// Parity probe for materials/19_damascus: damascusEtchVolume() on the ground flat y = .01
// (node hosting: x along the bar, z across, bars centred), default spec, no footprint AA,
// .5 x .5 world units.
// R = etch relief h / etch (0 etched floor .. 1 proud nickel ridge), mapped as .1 + .8 * h / etch,
// G = decarb-line coverage, B = layer seam coverage.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = (gl_FragCoord.xy / uResolution - vec2(0., .5)) * .5;
    DamascusEtchSpec s = damascusEtchSpec();
    DamascusEtch r = damascusEtchVolume(vec3(q.x, .01, q.y), vec3(0, 1, 0), vec3(0, 1, 0), 0., s);
    fragColor = vec4(.1 + .8 * clamp(r.h / s.etch, 0., 1.), clamp(r.decarb, 0., 1.), clamp(r.seam, 0., 1.), 1.);
}
