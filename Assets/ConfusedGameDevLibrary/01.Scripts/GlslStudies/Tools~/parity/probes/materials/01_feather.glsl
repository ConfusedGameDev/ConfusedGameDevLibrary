#version 300 es
// Parity probe for materials/01_feather: featherVane() sampled on the vane mid-surface (node hosting).
// R = interior distance max(-d, 0) * 1600 (barb ridges on the trailing vane), G = barb ridge mask,
// B = barbule lattice. Plan patch x in [.02, .22], z in [.12, .32]: trailing vane with one split.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 q = vec2(.02, .12) + gl_FragCoord.xy / uResolution * .2;
    FeatherVaneSpec s = featherVaneSpec();
    vec2 span = vec2(.3, 1.);
    vec3 p = vec3(q.x, 0., q.y);
    p.y = featherVaneMid(p, span, .008, .88, s);
    FeatherVane f = featherVane(p, span, .008, .88, s);
    fragColor = vec4(clamp(max(-f.d, 0.) * 1600., 0., 1.), f.ridge * f.vane, f.barbuleTex, 1.);
}
