#version 300 es
// Parity probe for materials/15_leather: raw leatherGrain() output (node parity).
// R = normalised relief, G = follicle mask, B = grain (cell interior) mask. 0.5 x 0.5 world units.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution * .5;
    LeatherGrain g = leatherGrain(p, .02, 1.3, leatherSpec());
    fragColor = vec4(clamp(g.h / .02 * 4. + .6, 0., 1.), g.follicle, g.grain, 1.);
}
