#version 300 es
// Parity probe for sculpt/09_strata: strataSurface() on the core plane (u = 0), as the node hosts it.
// R = 0.55 + height / 0.2 with height = -distance, G = hardness, B = joint mask. Face patch [0, 2]^2, z = 0.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec3 p = vec3(gl_FragCoord.xy / uResolution * 2., 0.);
    Strata r;
    float h = -strataSurface(p, 0., strataSpec(), r);
    fragColor = vec4(clamp(.55 + h / .2, 0., 1.), r.hard, r.joint, 1.);
}
