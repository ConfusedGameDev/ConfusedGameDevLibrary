#version 300 es
// Parity probe for sculpt/21_edge_finish: edgeFinishCorner() on a block (half size .7 x .45, top face on
// the plane, bed plane .3 below, fillet radius .18, roundness 1) seen from above, as the node hosts it.
// R = 0.9 + height / 0.35 with height = -min(block distance, 0.3) (top face 0, bed -0.3),
// G = removed depth (finished - sharp field) / 0.075, B = block footprint. Patch p in [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 2.;
    vec3 face = vec3(abs(p) - vec2(.7, .45), 0.);
    float sharp = min(max(face.x, max(face.y, face.z)), .3);
    float d = min(edgeFinishCorner(face, .18, 1.), .3);
    fragColor = vec4(clamp(.9 - d / .35, 0., 1.), clamp(max(d - sharp, 0.) / .075, 0., 1.),
                     step(max(face.x, face.y), 0.), 1.);
}
