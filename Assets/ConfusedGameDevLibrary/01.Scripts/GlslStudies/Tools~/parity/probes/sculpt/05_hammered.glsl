#version 300 es
// Parity probe for sculpt/05_hammered: raw hammered() output with the default spec on the
// longitude/latitude patch (lon, lat) = (uv - 0.5) * 1 rad around the equator (the default hosting of the node).
// R = h * 0.9 + 0.93 (unstruck sheet / crests ~0.93..0.97, deepest facet floor ~0.03), G = ridge edge mask, B = blow id.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 c = gl_FragCoord.xy / uResolution - .5;
    vec3 dir = vec3(cos(c.y) * cos(c.x), sin(c.y), cos(c.y) * sin(c.x));
    Hammered r = hammered(dir, hammeredSpec());
    fragColor = vec4(clamp(r.h * .9 + .93, 0., 1.), r.edge, r.id, 1.);
}
