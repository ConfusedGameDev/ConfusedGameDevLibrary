#version 300 es
// Parity probe for materials/08_ferrofluid: ferrofluidPeaks(vec2, pitch, field, spec) (node parity).
// R = h / 0.32 (pool level .1, tips ~.27), G = tip mask, B = amplitude mask.
// Magnet axis at the centre, p in [-0.8, 0.8]^2 (the node's default hosting).
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 1.6;
    FerrofluidSpec s = ferrofluidSpec();
    ferrofluid_prepare(s);
    FerroPeaks r = ferrofluidPeaks(p, s.pitch, s.field, s);
    fragColor = vec4(clamp(r.h / .32, 0., 1.), r.tip, r.amp, 1.);
}
