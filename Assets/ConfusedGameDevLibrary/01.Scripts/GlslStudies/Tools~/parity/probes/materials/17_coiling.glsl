#version 300 es
// Parity probe for materials/17_coiling: ropeCoil() on the unwrapped stack wall (node hosting).
// x = one turn of azimuth, y = 0 .. .5 above the plate, sampled on the cylinder r = radius + gauge
// (radius .42, pitch .11, gauge .073, default spec).
// R = relief -d mapped as .6 + 6 * (-d) (turn bulges above .6, necks and open air below),
// G = stripe (flow lines), B = contact mask (plate / rope-rope).
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = gl_FragCoord.xy / uResolution;
    float R = .42, g = .073, rw = R + g;
    float th = q.x * TAU;
    vec3 p = vec3(rw * cos(th), q.y * .5, rw * sin(th));
    RopeCoil r = ropeCoil(p, R, .11, g, ropeCoilSpec());
    fragColor = vec4(clamp(.6 - 6. * r.d, 0., 1.), r.stripe, r.contact, 1.);
}
