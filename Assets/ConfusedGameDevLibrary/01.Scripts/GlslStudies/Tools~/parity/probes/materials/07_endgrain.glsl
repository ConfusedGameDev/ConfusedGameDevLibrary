#version 300 es
// Parity probe for materials/07_endgrain: woodEndgrainVolume() on the end-grain plane z = 0 (node
// hosting at tilt 0, slice 0), footprint .0008, default spec. Patch x in [.04, .14], y in [.01, .11]
// (three to four rings beside the pith).
// R = .9 + height / .0008 (pits go down to -.0007, proud latewood up to +.00004),
// G = medullary ray mask, B = earlywood mask.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = vec2(.04, .01) + gl_FragCoord.xy / uResolution * .1;
    WoodEndgrainSpec s = woodEndgrainSpec();
    // fxc aborts with an internal error when vesselRadius is a compile-time constant; this term is far
    // below float precision (it rounds away at run time) and only keeps the value from being folded.
    s.vesselRadius += p.x * 1e-12;
    Endgrain e = woodEndgrainVolume(vec3(p, 0.), .0008, s);
    fragColor = vec4(clamp(.9 + e.height / .0008, 0., 1.), e.ray, e.early, 1.);
}
