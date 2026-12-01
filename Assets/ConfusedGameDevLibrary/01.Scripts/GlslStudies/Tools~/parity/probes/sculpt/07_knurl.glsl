#version 300 es
// Parity probe for sculpt/07_knurl: raw knurl() output with the default spec (diamond male,
// band 0..1) over uv in [0, 1]^2 world units (the default Scale of the node): the whole band
// with its run-in tapers and half of each relief groove.
// R = h / 0.05 + 0.45 (blank at 0.45, roots ~0.13, lands ~0.8), G = crest mask, B = per-tooth id.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 uv = gl_FragCoord.xy / uResolution;
    Knurl r = knurl(uv, knurlSpec());
    fragColor = vec4(clamp(r.h / .05 + .45, 0., 1.), r.crest, r.id, 1.);
}
