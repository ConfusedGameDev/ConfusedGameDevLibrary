#version 300 es
// Parity probe for materials/04_jelly: gelatinHit() from straight above (node hosting), shape
// (R .5, H .5, edge .03), 12 flutes, slump .12. Object (x, z) in [-.65, .65]^2.
// R = hit height / .5 (0 on the plate), G = flute lobe on the gel, B = wet film mask.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = (gl_FragCoord.xy / uResolution - .5) * 1.3;
    GelatinSpec s = gelatinSpec();
    vec3 shape = vec3(.5, .5, .03);
    vec3 ro = vec3(q.x, .55, q.y), rd = vec3(0., -1., 0.);
    float pen;
    float t = gelatinHit(ro, rd, .55, shape, 12., .12, s, pen);
    bool hit = t >= 0.;
    vec3 P = hit ? ro + rd * t : vec3(q.x, 0., q.y);
    Gelatin g = gelatinMould(P, shape, 12., .12, s);
    fragColor = vec4(clamp(max(P.y, 0.) / .5, 0., 1.), hit ? g.flute : 0., g.film, 1.);
}
