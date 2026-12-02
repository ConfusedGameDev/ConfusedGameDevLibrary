#version 300 es
// Parity probe for sculpt/18_peellayer: peelLayer() on a flat slab (base distance 0 on the plane z = 0.045,
// exposure 0.5), as the node hosts it; default spec.
// R = 0.25 + height / 0.012 with height = -distance (the slope-bounded field: rust relief a little
// below 0, topcoat near 0.0055, curled edges and blisters up to about 0.008),
// G = coat / 2 (0 rust, 0.5 primer, 1 topcoat), B = crack mask. Patch p.xy in [0, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec3 p = vec3(gl_FragCoord.xy / uResolution, .045);
    PeelLayer r = peelLayer(0., p, .5, peelLayerSpec());
    fragColor = vec4(clamp(.25 - r.d / .012, 0., 1.), r.coat * .5, r.crack, 1.);
}
