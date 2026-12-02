#version 300 es
// Parity probe for sculpt/03_crater: raw craterField() output with the default field spec
// over the plane patch x in [0, 6]^2 (the default Scale of the node).
// R = h * 2.5 + 0.65 (datum at 0.65; floors reach ~-0.2, rims ~+0.07), G = rim mask, B = ejecta mask.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 x = gl_FragCoord.xy / uResolution * 6.;
    Crater c = craterField(x, craterFieldSpec());
    fragColor = vec4(clamp(c.h * 2.5 + .65, 0., 1.), c.rim, clamp(c.ejecta, 0., 1.), 1.);
}
