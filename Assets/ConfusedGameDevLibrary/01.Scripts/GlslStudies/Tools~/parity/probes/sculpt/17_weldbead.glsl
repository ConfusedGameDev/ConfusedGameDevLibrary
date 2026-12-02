#version 300 es
// Parity probe for sculpt/17_weldbead: weldBead() on the two parent surfaces unfolded about a straight
// seam along x (a = max(y, 0), b = max(-y, 0), t = x), as the node hosts it; default spec with the bead
// running from t = -0.4 to 0.4.
// R = 0.1 + height / 0.05 with height = -distance (the slope-bounded field: bead crown about 0.036,
// undercut slightly below 0),
// G = heat-affected zone, B = ripple phase on the bead. Patch p in [-0.5, 0.5]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = gl_FragCoord.xy / uResolution - .5;
    WeldBeadSpec s = weldBeadSpec();
    s.start = -.4;
    s.end = .4;
    WeldBead r = weldBead(max(p.y, 0.), max(-p.y, 0.), p.x, s);
    fragColor = vec4(clamp(.1 - r.d / .05, 0., 1.), r.haz, r.ripple * r.bead, 1.);
}
