#!/usr/bin/env python3
"""Scaffold Tier C (raymarched) scene shaders: one URP ShaderLab shader per study, drawn on a proxy mesh.

    python make_scene_shaders.py            # write the shaders that do not exist yet
    python make_scene_shaders.py --list
    python make_scene_shaders.py --force metals/01_radial_turned_brushed_aluminum

A study qualifies when Sync gave its generated file the scene hooks with depth (`// gs-scene: ray depth`):
its main() builds `ro` / `rd`, marches to `t` and reports `hit`. The shader replaces the study's camera ray
with the Unity camera's ray through the proxy mesh, crops the study to the mesh's unit cube, and writes the
depth of the hit, so the study sorts against the rest of the scene. Existing shaders are never overwritten
without --force: once written they are hand-owned files (FR-6).
"""

import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.normpath(os.path.join(HERE, "..", "transpiler")))
import sync  # noqa: E402

SCENES = os.path.join(sync.SHADERS, "Scenes")
SMALL = {"a", "an", "and", "the", "of", "on", "in", "at", "to", "with", "by", "for", "from", "into", "along",
         "around", "above", "behind", "between", "through", "over"}


def display_name(stem):
    w = sync.study_name(stem).split("_")
    return " ".join(x if i and x in SMALL else x.capitalize() for i, x in enumerate(w))


TEMPLATE = r'''// GLSL Studies: scene shader for {coll}/{stem} (Tier C). Scaffolded by make_scene_shaders.py, then hand-owned.
// Upstream: gokayfem/glsl-studies {coll}/lib/{stem}.glsl (MIT). See Third Party Notices.md.
//
// Put it on a cube (any mesh works: only its back faces are used, as the window into the study). The study
// is marched along the Unity camera's ray in the mesh's object space, cropped to the unit cube, and the hit
// writes depth, so it sorts against opaque geometry in both directions.
// The picture is the study's own: its lights, tonemap and dither are untouched, only converted to linear.
Shader "GLSL Studies/Scenes/{coll_title}/{name}"
{{
    Properties
    {{
        _StudyScale ("Study Units Per Object Unit", Float) = 4
        _StudyOffset ("Study Position At Object Centre", Vector) = (0, 1, 0, 0)
        [KeywordEnum(Low, Medium, High)] _GsQuality ("Quality (march steps)", Float) = 2
        [Toggle] _Backdrop ("Draw Study Backdrop", Float) = 0
{props}    }}
    SubShader
    {{
        Tags {{ "RenderPipeline" = "UniversalPipeline" "RenderType" = "Opaque" "Queue" = "Geometry" }}

        HLSLINCLUDE
        #pragma target 4.5
        // DXC compiles a whole inlined study in seconds where FXC takes minutes. Unity offers it on Direct3D 12 only.
        // The platform is "d3d11": Unity 6.5 has one shader platform for Direct3D 11 and 12. "d3d12" and "dx12" are
        // rejected as unknown platforms and the pragma is dropped, so FXC compiles the shader.
        #pragma use_dxc d3d11
{no_fxc}        #pragma shader_feature_local _GSQUALITY_LOW _GSQUALITY_MEDIUM _GSQUALITY_HIGH
        #pragma multi_compile_instancing

        // Quality scales the step count of every march loop in the study. High is upstream's budget.
        #if defined(_GSQUALITY_LOW)
        #define GS_STEPS(n) (((n) * 2) / 5)
        #elif defined(_GSQUALITY_MEDIUM)
        #define GS_STEPS(n) (((n) * 7) / 10)
        #endif

        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "../../Generated/{coll}/{stem}.hlsl"
        #include "../GlslStudiesScene.hlsl"

        CBUFFER_START(UnityPerMaterial)
        float _StudyScale;
        float4 _StudyOffset;
        float _Backdrop;
{cbuffer}        CBUFFER_END

        struct Attributes
        {{
            float4 positionOS : POSITION;
            UNITY_VERTEX_INPUT_INSTANCE_ID
        }};

        struct Varyings
        {{
            float4 positionCS : SV_POSITION;
            float3 positionWS : TEXCOORD0;
            UNITY_VERTEX_INPUT_INSTANCE_ID
            UNITY_VERTEX_OUTPUT_STEREO
        }};

        Varyings Vert(Attributes v)
        {{
            Varyings o;
            UNITY_SETUP_INSTANCE_ID(v);
            UNITY_TRANSFER_INSTANCE_ID(v, o);
            UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
            o.positionWS = TransformObjectToWorld(v.positionOS.xyz);
            o.positionCS = TransformWorldToHClip(o.positionWS);
            return o;
        }}

        // Marches the study for this pixel. Returns false when the pixel shows nothing (and should be discarded).
        bool Scene(Varyings i, out float3 color, out float depth)
        {{
            UNITY_SETUP_INSTANCE_ID(i);
            UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
            GlslStudiesRay ray = GlslStudies_SceneRay(i.positionWS, _StudyScale, _StudyOffset.xyz);
{sets}            float4 c;
            float t;
            bool hit;
            {prefix}sceneImage(ray.ro, ray.rd, i.positionCS.xy, _ScaledScreenParams.xy, {time}, c, t, hit);
            color = GlslStudies_SceneColor(c.rgb);
            return GlslStudies_SceneDepth(ray, t, hit, _StudyScale, _StudyOffset.xyz, _Backdrop > 0.5, i.positionCS.z, depth);
        }}
        ENDHLSL

        Pass
        {{
            Name "Forward"
            Tags {{ "LightMode" = "UniversalForward" }}
            Cull Front ZWrite On ZTest LEqual

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag

            float4 Frag(Varyings i, out float depth : SV_Depth) : SV_Target
            {{
                float3 color;
                if (!Scene(i, color, depth))
                    discard;
                return float4(color, 1.0);
            }}
            ENDHLSL
        }}

        Pass
        {{
            Name "DepthOnly"
            Tags {{ "LightMode" = "DepthOnly" }}
            Cull Front ZWrite On ZTest LEqual ColorMask R

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag

            float4 Frag(Varyings i, out float depth : SV_Depth) : SV_Target
            {{
                float3 color;
                if (!Scene(i, color, depth))
                    discard;
                return depth;
            }}
            ENDHLSL
        }}
    }}
}}
'''


def scene_studies():
    out = []
    for key in sync.load_config().get("scenes", []):
        coll, stem = key.split("/")
        gen = os.path.join(sync.GENERATED, coll, stem + ".hlsl")
        if not os.path.exists(gen):
            raise SystemExit(f"{key}: not generated yet, run sync.py first")
        text = sync.read(gen)
        if "// gs-scene: ray depth" not in text:
            raise SystemExit(f"{key}: the generated file has no ray + depth hooks, so it cannot be a scene shader")
        out.append((coll, stem, sync.read(os.path.join(sync.UPSTREAM, coll, "lib", stem + ".glsl"))))
    return out


def shader(coll, stem, src):
    prefix = f"gs_{sync.ident(coll)}_{sync.ident(sync.study_name(stem))}_"
    uniforms = dict((n, t) for t, n in re.findall(r"^\s*uniform\s+(\w+)\s+(\w+)\s*;", src, re.M))
    props, cbuf, sets = [], [], []
    if "uTime" in uniforms:
        props.append('        _TimeScale ("Time Scale", Float) = 1\n')
        cbuf.append("        float _TimeScale;\n")
    if uniforms.get("uOpen") == "float":
        props.append('        _Open ("Open", Range(0, 1)) = 0\n')
        cbuf.append("        float _Open;\n")
        sets.append(f"            {prefix}uOpen = _Open;\n")
    if uniforms.get("uLightMode") == "int":
        props.append('        [Enum(Studio, 0, Neutral, 1, Grazing, 2, Backlit, 3)] _LightMode ("Light Mode", Float) = 0\n')
        cbuf.append("        float _LightMode;\n")
        sets.append(f"            {prefix}uLightMode = (int)_LightMode;\n")
    known = {"uResolution", "uTime", "uOpen", "uLightMode", "uCamMode"}
    unknown = sorted(set(uniforms) - known)
    if unknown:
        raise SystemExit(f"{coll}/{stem}: uniform(s) {unknown} are not handled by the scene template")
    return TEMPLATE.format(coll=coll, stem=stem, coll_title=coll.replace("_", " ").title(), name=display_name(stem),
                           no_fxc=("        // FXC does not finish compiling this study (studies.json scenes_no_fxc), it needs Direct3D 12 (DXC).\n"
                                   "        // A Direct3D 11 device has no other compiler: there, importing this shader stalls.\n")
                           if f"{coll}/{stem}" in sync.load_config().get("scenes_no_fxc", []) else "",
                           props="".join(props), cbuffer="".join(cbuf), sets="".join(sets), prefix=prefix,
                           time="_Time.y * _TimeScale" if "uTime" in uniforms else "0.0")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--force", nargs="*", default=[])
    a = ap.parse_args(argv)
    wrote = 0
    for coll, stem, src in scene_studies():
        path = os.path.join(SCENES, coll, stem + ".shader")
        if os.path.exists(path) and f"{coll}/{stem}" not in a.force:
            continue
        print(("would write " if a.list else "wrote ") + os.path.relpath(path, sync.PACKAGE_ROOT).replace(os.sep, "/"))
        wrote += 1
        if not a.list:
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w", encoding="utf-8", newline="\n") as f:
                f.write(shader(coll, stem, src))
    print(f"{wrote} file(s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
