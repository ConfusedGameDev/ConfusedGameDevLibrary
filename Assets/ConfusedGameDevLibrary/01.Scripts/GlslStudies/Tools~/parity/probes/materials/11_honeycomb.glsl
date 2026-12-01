#version 300 es
// Parity probe for materials/11_honeycomb: paperCell(p, spec) on the horizontal mid-height section (node parity).
// R = top-down height / block height * 0.8 (0.8 on the paper walls, 0 in the open cells),
// G = section distance mapped 0.5 - d * 25 (0.5 on the paper faces, falling into the cells),
// B = cell id. A 0.5 x 0.5 window around the block centre so the 2.8 mm walls are a few pixels wide.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    PaperCellSpec s = paperCellSpec();
    float xc;
    vec4 fr = paperCellFrame(s, xc);
    vec2 q = (gl_FragCoord.xy / uResolution - .5) * .5 + vec2(xc, .5 * (fr.x + fr.y));
    PaperCell c = paperCell(vec3(q.x, .5 * s.height, q.y), s);
    float h = c.d <= 0. ? c.h : 0.;
    fragColor = vec4(clamp(h / s.height * .8, 0., 1.), clamp(.5 - c.d * 25., 0., 1.), c.cell, 1.);
}
