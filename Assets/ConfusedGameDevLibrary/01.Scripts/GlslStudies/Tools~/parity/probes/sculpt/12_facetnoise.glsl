#version 300 es
// Parity probe for sculpt/12_facetnoise: raw facetNoise() on the plane z = 0 (spec slice = +Z).
// R = h (already 0..1), G = facet id, B = crease distance * 8. Plane patch [0, 4]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec3 p = vec3(gl_FragCoord.xy / uResolution * 4., 0.);
    FacetNoiseSpec s = facetNoiseSpec();
    s.slice = vec3(0., 0., 1.);
    FacetNoise r = facetNoise(p, s);
    fragColor = vec4(clamp(r.h, 0., 1.), r.id, clamp(r.crease * 8., 0., 1.), 1.);
}
