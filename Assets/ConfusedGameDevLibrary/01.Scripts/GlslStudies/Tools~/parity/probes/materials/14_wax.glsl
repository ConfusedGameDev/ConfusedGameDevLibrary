#version 300 es
// Parity probe for materials/14_wax: waxRunoff() on the unwrapped candle wall (node hosting).
// x = one turn of azimuth, y = base .. original top, sampled on the stock cylinder r = R at run = .7.
// R = relief -d mapped as .45 + 6 * (-d) (drips/beads above .45, rim gaps and spout notches below),
// G = bead mask, B = rim mask.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = gl_FragCoord.xy / uResolution;
    float R = .36, H = 1.15;
    float th = q.x * TAU;
    vec3 p = vec3(R * cos(th), q.y * H, R * sin(th));
    WaxRunoff r = waxRunoff(p, R, H, .7, waxRunoffSpec());
    fragColor = vec4(clamp(.45 - 6. * r.d, 0., 1.), r.bead, r.rim, 1.);
}
