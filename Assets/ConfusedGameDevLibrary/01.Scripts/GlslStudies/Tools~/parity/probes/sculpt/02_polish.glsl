#version 300 es
// Parity probe for sculpt/02_polish: raw polish() output with the default hosting of the node
// (raw height = 0.04 * (fbm(5 q) - 0.5), plane at 0) over the plane patch q in (0.2, 0.1) + [0, 0.5]^2,
// close enough to resolve the arc scratches and pinholes.
// R = h / 0.015 + 0.85 (land at 0.85, relief 0.0125 below the plane at ~0.02), G = land mask, B = chamfer edge band.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = vec2(.2, .1) + gl_FragCoord.xy / uResolution * .5;
    float raw = .04 * (fbm(q * 5.) - .5);
    Polish r = polish(vec3(q.x, raw, q.y), polishSpec());
    fragColor = vec4(clamp(r.h / .015 + .85, 0., 1.), r.land, r.edge, 1.);
}
