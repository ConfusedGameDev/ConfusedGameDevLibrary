#version 300 es
// Parity probe for sculpt/14_trimfacet: trimFacet() on the surface of a unit sphere dome seen from above,
// as the node hosts it (stock distance 0, stand-in = the same sphere, default spec).
// height = (pz - 1) - d / n.z;  R = 0.95 + height * 1.4, G = cut id, B = crease distance * 6.
// Plane patch q in [-0.6, 0.6]^2 (clamped to 0.95 of the radius).
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = (gl_FragCoord.xy / uResolution - .5) * 1.2;
    q *= min(1., .95 / max(length(q), 1e-6));
    float pz = sqrt(max(1. - dot(q, q), 0.));
    vec3 p = vec3(q, pz);
    TrimFacet r = trimFacet(0., p, p, trimFacetSpec());
    float h = (pz - 1.) - r.d / p.z;
    fragColor = vec4(clamp(.95 + h * 1.4, 0., 1.), r.id, clamp(r.crease * 6., 0., 1.), 1.);
}
