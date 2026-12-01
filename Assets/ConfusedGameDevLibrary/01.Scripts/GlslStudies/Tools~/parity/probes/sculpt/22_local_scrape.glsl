#version 300 es
// Parity probe for sculpt/22_local_scrape: localScrapeStroke() on a flat slab (stock 0 on the face), one
// stroke at angle .5 rad, finished plane .06 below the face and tilted .08 rad along the stroke, half
// travel .45, radius .3, reach .4, shoulder .05, as the node hosts it.
// R = 0.9 + height / 0.16 with height = -distance (face 0, deepest land about -0.12),
// G = cut mask (distance > 0), B = 0.5 + tool-frame x / 2. Patch p in [-1, 1]^2.
precision highp float;
uniform vec2 uResolution;
out vec4 fragColor;
void main() {
    vec2 p = (gl_FragCoord.xy / uResolution - .5) * 2.;
    vec2 dir = vec2(cos(.5), sin(.5)), tilt = vec2(cos(.08), sin(.08));
    float along = dot(p, dir);
    vec3 tp = vec3(along * tilt.x + .06 * tilt.y, dot(p, vec2(-dir.y, dir.x)), .06 * tilt.x - along * tilt.y);
    float d = localScrapeStroke(0., tp, .45, .3, .4, .05);
    fragColor = vec4(clamp(.9 - d / .16, 0., 1.), step(1e-5, d), clamp(.5 + .5 * tp.x, 0., 1.), 1.);
}
