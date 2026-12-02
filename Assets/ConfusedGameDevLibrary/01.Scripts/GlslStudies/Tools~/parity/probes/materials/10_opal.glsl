#version 300 es
// Parity probe for materials/10_opal: opalDomains(p, normal, view, size, light, spec) (node parity).
// The study has no relief (material function), so R carries the result's brightness instead of a height:
// R = sqrt(luminance of color (fire + body, linear)), G = sun Bragg mask, B = 1 - potch (ordered-domain mask).
// Flat slab y = 0 in upstream's y-up frame, p = (x, 0, z) in [0, 1]^2, top-down view, default light, size .15.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = gl_FragCoord.xy / uResolution;
    OpalDomain r = opalDomains(vec3(q.x, 0., q.y), vec3(0, 1, 0), vec3(0, 1, 0), .15,
                               normalize(vec3(-.55, .8, .4)), opalSpec());
    float y = dot(r.color, vec3(.2126, .7152, .0722));
    fragColor = vec4(clamp(sqrt(max(y, 0.)), 0., 1.), r.bragg, 1. - r.potch, 1.);
}
