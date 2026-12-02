#version 300 es
// Parity probe for materials/16_rosette: succulentRosette() on the plan section y = .08 (node hosting).
// 2 x 2 rosette units centred on the stem, default spec, spread 1, curl .69, 34 leaves (baked support).
// R = -d mapped as .7 + 2.5 * (-d) (inside the leaves above .7, open space falling off below),
// G = leaf age, B = rim (|v| / R, clamped).
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = (gl_FragCoord.xy / uResolution - .5) * 2.;
    vec3 p = vec3(q.x, .08, q.y);
    // 34 leaves, kept non-literal (always + 0): with a literal count fxc rejects the transpiled
    // baked-table lookup (N == 34 ? table34[k] : table19[k]) as an out-of-bounds index.
    int n = 34 + int(step(gl_FragCoord.x, -1.));
    Rosette r = succulentRosette(p, 1., .69, n, succulentRosetteSpec());
    fragColor = vec4(clamp(.7 - 2.5 * r.d, 0., 1.), r.age, clamp(r.rim, 0., 1.), 1.);
}
