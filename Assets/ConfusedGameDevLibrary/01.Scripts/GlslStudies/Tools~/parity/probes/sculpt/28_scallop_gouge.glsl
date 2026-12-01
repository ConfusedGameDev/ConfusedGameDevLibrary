#version 300 es
// Parity probe for sculpt/28_scallop_gouge: scallopGouge() folded over staggered courses of strokes on a
// flat slab (stock 0, z = 0): column pitch .39, row pitch .112, stroke length .43, jitter 1, nose radius
// .094, bite depth .042, entry .125, lift .21, as the node hosts it (3 x 3 neighbouring strokes).
// R = 0.9 + height / 0.045 with height = -distance (face 0, slope-bounded cut floors about -0.03),
// G = cut mask (distance > 0), B = per-stroke hash of the nearest cell. Patch p in [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 2.;
    const float CP = .39, RP = .112, SL = .43;
    float d = 0.;
    float row = floor(p.y / RP + .5);
    float own = 0.;
    for (int j = -1; j <= 1; j++) {
        float k = row + float(j);
        float stagger = fract(.5 * abs(k)) > .25 ? .5 * CP : 0.;
        float column = floor((p.x - stagger) / CP + .5);
        for (int i = -1; i <= 1; i++) {
            vec2 cell = vec2(column + float(i), k);
            vec2 c = vec2(cell.x * CP + stagger, cell.y * RP);
            float jit = hash12(cell);
            if (i == 0 && j == 0) own = jit;
            c.y += .18 * RP * (jit - .5);
            float ang = .20 * sin(2. * c.x + 3. * c.y) + .10 * (jit - .5);
            vec2 axis = vec2(cos(ang), sin(ang));
            float halfLen = .5 * SL;
            d = scallopGouge(d, p, 0., c - halfLen * axis, c + halfLen * (1. + .19 * jit) * axis, .094,
                             .042 * (.74 + .52 * jit), .125, .21);
        }
    }
    fragColor = vec4(clamp(.9 - d / .045, 0., 1.), step(1e-5, d), own, 1.);
}
