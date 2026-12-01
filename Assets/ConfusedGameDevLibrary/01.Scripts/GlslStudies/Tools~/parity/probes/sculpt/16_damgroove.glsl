#version 300 es
// Parity probe for sculpt/16_damgroove: damGroove() folded over a flat slab, as the node hosts it
// (spiral r0 .06, pitch .2, 1.75 turns, then a straight stroke across it with seed + 1).
// R = 0.75 + h / 0.04 (h = surface offset: cuts reach about -0.024, lips about +0.006),
// G = groove mask, B = lip mask. Patch p in [-0.5, 0.5]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution - .5;
    DamGrooveSpec s = damGrooveSpec();
    float pitch = max(.2, 2.05 * damGroove_reach(s) * s.width);
    DamGroove g = damSurface(0.);
    g = damGroove(g, damSpiral(p, vec2(0), .06, pitch, 1.75), s);
    float R = .06 + pitch * 1.75;
    DamGrooveSpec s2 = s;
    s2.seed = s.seed + 1.;
    g = damGroove(g, damSegment(p, R * vec2(-1.05, -.6), R * vec2(1.05, .75), 0.), s2);
    fragColor = vec4(clamp(.75 + g.h / .04, 0., 1.), g.groove, g.lip, 1.);
}
