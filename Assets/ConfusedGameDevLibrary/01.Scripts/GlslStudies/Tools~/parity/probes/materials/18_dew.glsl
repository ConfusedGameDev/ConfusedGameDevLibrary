#version 300 es
// Parity probe for materials/18_dew: one dewScatter* layer on the flat plane y = 0 (node hosting),
// default DewScatterSpec, 1 x 1 world unit (5 x 5 cells).
// R = drop top above the leaf mapped as .15 + 8 * h (h from the section profile: disc c swept by a
// circle rho centred at zc, at the wobble-scaled radius returned by dewShapeDist),
// G = contact-line mask (dewCap), B = sun shadow / caustic factor (dewCaustic) * .25.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 x = gl_FragCoord.xy / uResolution;
    DewScatterSpec ss = dewScatterSpec();
    DewCell cell = dewScatterCell(x, ss);
    DewSeed k = dewScatterSeed(cell, ss);
    dewScatterPlace(k, cell, vec2(0), 0., ss);
    dewScatterAccept(k, -1e3, 1., ss);
    float sr = dewSphereRadius(max(k.a, 1e-5), k.theta);
    DewSpec ds = DewSpec(vec3(k.c.x, 0., k.c.y), vec3(0, 1, 0), vec3(1, 0, 0), ss.capLength, ss.hysteresis, 0., 0., k.id);
    DewShape sh = dewShape(sr, k.theta, ds);
    vec3 p = vec3(x.x, 0., x.y);
    vec3 q; float r;
    dewShapeDist(sh, p, q, r);
    float rMaxPlan = sh.theta > .5 * PI ? sh.c + sh.rho : sh.a;
    float dr = max(r - sh.c, 0.);
    float h = k.keep * step(r, rMaxPlan) * max(sh.zc + sqrt(max(sh.rho * sh.rho - dr * dr, 0.)), 0.);
    DewDrop drop = dewCap(p, sr, sh.theta, ds);
    vec3 L = vec3(cos(.9) * cos(.6), sin(.9), cos(.9) * sin(.6));
    float ca = k.keep > .5 ? dewCaustic(sh, p, L) : 1.;
    fragColor = vec4(clamp(.15 + 8. * h, 0., 1.), k.keep * drop.contact, clamp(.25 * ca, 0., 1.), 1.);
}
