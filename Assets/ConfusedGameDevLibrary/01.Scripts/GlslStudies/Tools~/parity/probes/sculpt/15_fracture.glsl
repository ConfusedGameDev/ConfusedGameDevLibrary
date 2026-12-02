#version 300 es
// Parity probe for sculpt/15_fracture: fractureShard() + fractureCut() on a flat slab, as the node hosts it.
// Base = half-space z <= 0, impact at the origin of the plane, explosion origin coneRadius below it, no debris.
// height = -distance on the plane z = 0;  R = 0.25 + height * 9, G = shard id, B = interior mask.
// Plane patch [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec3 p = vec3((gl_FragCoord.xy / uResolution - .5) * 2., 0.);
    FractureSpec s = fractureSpec();
    s.impact = vec3(0.);
    s.origin = vec3(0., 0., -s.coneRadius);
    s.debris = 0.;
    FractureShard sh = fractureShard(p, s);
    vec3 q = fractureLocal(p, sh);
    vec3 qn = fractureLocalNext(sh);
    Fracture f = fractureCut(q.z, qn.z, q, sh, s);
    fragColor = vec4(clamp(.25 - f.d * 9., 0., 1.), f.id, f.interior, 1.);
}
