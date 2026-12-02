#version 300 es
// Parity probe for sculpt/19_gyroidinfill: gyroidInfillSliced() for a rounded-rectangle prism (half size
// .4 x .3, corner radius .08, 40 layers) seen from above on the plane at the top of layer 20, as the
// node hosts it; default spec.
// R = 0.9 + height / 0.015 with height = max(-distance, -0.0125) (beads about +0.00075, open voids and
// the outside floored at the node's default Void Depth),
// G = part / 2 (0 perimeter, 0.5 skin, 1 infill), B = bead joint distance / line width.
// Patch p.xz in [-0.5, 0.5]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 pc = gl_FragCoord.xy / uResolution - .5;
    GyroidInfillSpec s = gyroidInfillSpec();
    vec2 q = abs(pc) - vec2(.4, .3) + .08;
    float dh = length(max(q, 0.)) + min(max(q.x, q.y), 0.) - .08;
    float y = (20. - .001) * s.layerHeight;
    float top = 40. * s.layerHeight;
    GyroidInfill r = gyroidInfillSliced(dh, top - y, y, vec3(pc.x, y, pc.y), s);
    fragColor = vec4(clamp(.9 + max(-r.d, -.0125) / .015, 0., 1.), float(r.part) * .5, clamp(r.joint / s.lineWidth, 0., 1.), 1.);
}
