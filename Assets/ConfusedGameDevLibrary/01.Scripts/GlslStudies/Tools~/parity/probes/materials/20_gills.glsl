#version 300 es
// Parity probe for materials/20_gills: mushroomGills() on the cut .03 R below the hymenophore
// (node hosting: plan view from below), cap radius 1, crown .35, 48 primaries, lamellae 1,
// default spec. One quadrant, 1.05 x 1.05 units with the cap axis at the lower-left corner.
// R = -d mapped as .5 + 16 * (-d) (plates above .5, gaps between them below; the stem core and
// the air beyond the margin saturate), G = plate mask (rib), B = tier / 2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = gl_FragCoord.xy / uResolution * 1.05;
    MushroomGillsSpec s = mushroomGillsSpec();
    float x = min(length(q), 1.);
    vec3 p = vec3(q.x, mushroomGills_under(x, s).x - .03, q.y);
    MushroomGills r = mushroomGills(p, vec2(1., .35), 48., 1., s);
    fragColor = vec4(clamp(.5 - 16. * r.d, 0., 1.), r.rib, .5 * r.tier, 1.);
}
