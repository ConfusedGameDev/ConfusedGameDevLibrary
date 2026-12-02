#version 300 es
// Parity probe for sculpt/08_panels: raw panels() height field with the default spec
// over uv in [0, 1.6]^2 world units, one root frame (the default Scale of the node).
// R = (h + 0.015) / 0.02 (vent floor -0.014 -> 0.05, seam floor -0.004 -> 0.55, skin 0 -> 0.75,
// raised plates and rivets up to ~+0.004 -> 0.95), G = wear mask, B = per-plate id.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 uv = gl_FragCoord.xy / uResolution * 1.6;
    Panels r = panels(uv, panelsSpec());
    fragColor = vec4(clamp((r.h + .015) / .02, 0., 1.), r.wear, r.id, 1.);
}
