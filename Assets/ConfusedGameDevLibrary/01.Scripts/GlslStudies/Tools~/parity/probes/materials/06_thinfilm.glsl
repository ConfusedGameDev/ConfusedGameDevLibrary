#version 300 es
// Parity probe for materials/06_thinfilm: soapFilmMake() on a flat framed film (node hosting):
// unit frame, +y up, normal +z, drain = 1 - y, border distance = distance to the frame, radius .5,
// nominal thickness 450 nm, default spec.
// R = thickness nm / 1600 (bottom border reaches ~1400 nm), G = plume mask, B = black film mask.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution;
    vec3 q = vec3((p - .5) / .5, 0.);
    float bd = max(min(min(p.x, 1. - p.x), min(p.y, 1. - p.y)), 0.);
    SoapFilm f = soapFilmMake(0., vec3(0., 0., 1.), q, clamp(1. - p.y, 0., 1.), bd, .5, 450., soapFilmSpec(), 0., 0, -1);
    fragColor = vec4(clamp(f.nm / 1600., 0., 1.), f.plume, f.black, 1.);
}
