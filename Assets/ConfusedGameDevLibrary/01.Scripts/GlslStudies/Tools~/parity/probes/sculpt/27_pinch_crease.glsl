#version 300 es
// Parity probe for sculpt/27_pinch_crease: pinchCrease() over three wavy strokes .5 apart
// (y = k * .5 + .12 sin(2.45 x), tapering out between |x| = .5225 and .95; the middle one a crease),
// half width .225, draw .18, ridge +-.106, sharpness .75, as the node hosts it.
// R = 0.5 + height / 0.25 (crests +0.106, crease -0.106, shoulders of the opposite sign),
// G = 0.5 + source shift / 0.1, B = envelope. Patch p in [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 2.;
    float yy = p.y - .12 * sin(2.45 * p.x);
    float k = clamp(round(yy / .5 + 1.) - 1., -1., 1.);
    float slope = .12 * 2.45 * cos(2.45 * p.x);
    float ns = inversesqrt(1. + slope * slope);
    float x = (yy - k * .5) * ns;
    float env = 1. - smoothstep(.55 * .95, .95, abs(p.x));
    float width = min(.225, .5 * .5 * inversesqrt(1. + .12 * .12 * 2.45 * 2.45));
    PinchCrease r = pinchCrease(x, width, .18, k == 0. ? -.106 : .106, env, .75);
    fragColor = vec4(clamp(.5 + r.height / .25, 0., 1.), clamp(.5 + r.sourceShift / .1, 0., 1.), env, 1.);
}
