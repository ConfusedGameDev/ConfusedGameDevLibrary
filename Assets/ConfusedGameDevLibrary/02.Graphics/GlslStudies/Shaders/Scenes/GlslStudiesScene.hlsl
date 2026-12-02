// GLSL Studies: helpers shared by the Tier C scene shaders (a raymarched study drawn on a proxy mesh).
// Include after URP's Core.hlsl.
#ifndef GLSL_STUDIES_SCENE_INCLUDED
#define GLSL_STUDIES_SCENE_INCLUDED

struct GlslStudiesRay
{
    float3 ro;      // study space, at the point where the camera ray enters the proxy cube
    float3 rd;      // study space, normalised
    float3 roWS;    // the same origin in world space
    float3 rdWS;
};

// Object space (the proxy's unit cube, -0.5 .. 0.5) to study space and back. Z is flipped because the studies
// are right-handed and Unity is left-handed.
float3 GlslStudies_ObjectToStudy(float3 p, float scale, float3 offset)
{
    return float3(p.x, p.y, -p.z) * scale + offset;
}

float3 GlslStudies_StudyToObject(float3 p, float scale, float3 offset)
{
    float3 q = (p - offset) / scale;
    return float3(q.x, q.y, -q.z);
}

// The camera ray through a world position on the proxy, started where it enters the unit cube (or at the
// camera when the camera is inside), so the study's own march distance is spent inside the proxy.
GlslStudiesRay GlslStudies_SceneRay(float3 positionWS, float scale, float3 offset)
{
    GlslStudiesRay r;
    float3 camWS = GetCameraPositionWS();
    if (unity_OrthoParams.w > 0.5)
    {
        r.rdWS = normalize(-UNITY_MATRIX_V[2].xyz);
        r.roWS = positionWS - r.rdWS * dot(positionWS - camWS, r.rdWS);
    }
    else
    {
        r.roWS = camWS;
        r.rdWS = normalize(positionWS - camWS);
    }
    float3 roOS = TransformWorldToObject(r.roWS);
    float3 dOS = TransformWorldToObject(r.roWS + r.rdWS) - roOS;   // object-space step per world unit
    float3 inv = 1.0 / (abs(dOS) > 1e-8 ? dOS : float3(1e-8, 1e-8, 1e-8));
    float3 t0 = (-0.5 - roOS) * inv, t1 = (0.5 - roOS) * inv;
    float3 tn = min(t0, t1);
    float tNear = max(max(tn.x, tn.y), max(tn.z, 0.0));
    r.roWS += r.rdWS * tNear;
    roOS += dOS * tNear;
    r.ro = GlslStudies_ObjectToStudy(roOS, scale, offset);
    r.rd = normalize(GlslStudies_ObjectToStudy(roOS + dOS, scale, offset) - r.ro);
    return r;
}

// Upstream studies write display-referred (sRGB) colour; URP wants linear unless the project is in gamma space.
float3 GlslStudies_SceneColor(float3 c)
{
#ifdef UNITY_COLORSPACE_GAMMA
    return saturate(c);
#else
    c = saturate(c);
    return lerp(pow((c + 0.055) / 1.055, 2.4), c / 12.92, step(c, 0.04045));
#endif
}

// Device depth of the study's hit. Hits outside the proxy cube count as misses, which crops the study to the
// proxy. Returns false when the pixel should be discarded; a miss with `backdrop` on is drawn at the proxy's
// own (back-face) depth.
bool GlslStudies_SceneDepth(GlslStudiesRay ray, float t, bool hit, float scale, float3 offset, bool backdrop,
                            float proxyDepth, out float depth)
{
    depth = proxyDepth;
    if (hit && t >= 0.0)
    {
        float3 pOS = GlslStudies_StudyToObject(ray.ro + ray.rd * t, scale, offset);
        if (all(abs(pOS) <= 0.5005))
        {
            float4 cs = TransformObjectToHClip(pOS);
            depth = cs.z / cs.w;
            return true;
        }
    }
    return backdrop;
}

#endif // GLSL_STUDIES_SCENE_INCLUDED
