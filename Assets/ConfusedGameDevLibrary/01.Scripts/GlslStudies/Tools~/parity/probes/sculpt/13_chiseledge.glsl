#version 300 es
// Parity probe for sculpt/13_chiseledge: raw chiselFace() on one square face of side 0.5, as the node hosts it
// (rim = distance to the face border). R = 0.9 + h * 350 (h <= 0 is the cut depth), G = cavity, B = margin mask.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = gl_FragCoord.xy / uResolution * .5;
    ChiselFace f = chiselFace(q, min(q, .5 - q), chiselFaceSpec());
    fragColor = vec4(clamp(.9 + f.h * 350., 0., 1.), f.cavity, f.margin, 1.);
}
