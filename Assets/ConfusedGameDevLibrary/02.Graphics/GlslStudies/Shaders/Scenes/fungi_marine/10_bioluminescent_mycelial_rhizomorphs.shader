// GLSL Studies: scene shader for fungi_marine/10_bioluminescent_mycelial_rhizomorphs (Tier C). Scaffolded by make_scene_shaders.py, then hand-owned.
// Upstream: gokayfem/glsl-studies fungi_marine/lib/10_bioluminescent_mycelial_rhizomorphs.glsl (MIT). See Third Party Notices.md.
//
// Put it on a cube (any mesh works: only its back faces are used, as the window into the study). The study
// is marched along the Unity camera's ray in the mesh's object space, cropped to the unit cube, and the hit
// writes depth, so it sorts against opaque geometry in both directions.
// The picture is the study's own: its lights, tonemap and dither are untouched, only converted to linear.
Shader "GLSL Studies/Scenes/Fungi Marine/Bioluminescent Mycelial Rhizomorphs"
{
    Properties
    {
        _StudyScale ("Study Units Per Object Unit", Float) = 4
        _StudyOffset ("Study Position At Object Centre", Vector) = (0, 1, 0, 0)
        [KeywordEnum(Low, Medium, High)] _GsQuality ("Quality (march steps)", Float) = 2
        [Toggle] _Backdrop ("Draw Study Backdrop", Float) = 0
        _TimeScale ("Time Scale", Float) = 1
        _Open ("Open", Range(0, 1)) = 0
        [Enum(Studio, 0, Neutral, 1, Grazing, 2, Backlit, 3)] _LightMode ("Light Mode", Float) = 0
    }
    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "RenderType" = "Opaque" "Queue" = "Geometry" }

        HLSLINCLUDE
        #pragma target 4.5
        // DXC compiles a whole inlined study in seconds where FXC takes minutes. Unity offers it on Direct3D 12 only.
        #pragma use_dxc d3d11
        // FXC does not finish compiling this study (studies.json scenes_no_fxc), it needs Direct3D 12 (DXC).
        // A Direct3D 11 device has no other compiler: there, importing this shader stalls.
        #pragma shader_feature_local _GSQUALITY_LOW _GSQUALITY_MEDIUM _GSQUALITY_HIGH
        #pragma multi_compile_instancing

        // Quality scales the step count of every march loop in the study. High is upstream's budget.
        #if defined(_GSQUALITY_LOW)
        #define GS_STEPS(n) (((n) * 2) / 5)
        #elif defined(_GSQUALITY_MEDIUM)
        #define GS_STEPS(n) (((n) * 7) / 10)
        #endif

        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "../../Generated/fungi_marine/10_bioluminescent_mycelial_rhizomorphs.hlsl"
        #include "../GlslStudiesScene.hlsl"

        CBUFFER_START(UnityPerMaterial)
        float _StudyScale;
        float4 _StudyOffset;
        float _Backdrop;
        float _TimeScale;
        float _Open;
        float _LightMode;
        CBUFFER_END

        struct Attributes
        {
            float4 positionOS : POSITION;
            UNITY_VERTEX_INPUT_INSTANCE_ID
        };

        struct Varyings
        {
            float4 positionCS : SV_POSITION;
            float3 positionWS : TEXCOORD0;
            UNITY_VERTEX_INPUT_INSTANCE_ID
            UNITY_VERTEX_OUTPUT_STEREO
        };

        Varyings Vert(Attributes v)
        {
            Varyings o;
            UNITY_SETUP_INSTANCE_ID(v);
            UNITY_TRANSFER_INSTANCE_ID(v, o);
            UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
            o.positionWS = TransformObjectToWorld(v.positionOS.xyz);
            o.positionCS = TransformWorldToHClip(o.positionWS);
            return o;
        }

        // Marches the study for this pixel. Returns false when the pixel shows nothing (and should be discarded).
        bool Scene(Varyings i, out float3 color, out float depth)
        {
            UNITY_SETUP_INSTANCE_ID(i);
            UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
            GlslStudiesRay ray = GlslStudies_SceneRay(i.positionWS, _StudyScale, _StudyOffset.xyz);
            gs_fungi_marine_bioluminescent_mycelial_rhizomorphs_uOpen = _Open;
            gs_fungi_marine_bioluminescent_mycelial_rhizomorphs_uLightMode = (int)_LightMode;
            float4 c;
            float t;
            bool hit;
            gs_fungi_marine_bioluminescent_mycelial_rhizomorphs_sceneImage(ray.ro, ray.rd, i.positionCS.xy, _ScaledScreenParams.xy, _Time.y * _TimeScale, c, t, hit);
            color = GlslStudies_SceneColor(c.rgb);
            return GlslStudies_SceneDepth(ray, t, hit, _StudyScale, _StudyOffset.xyz, _Backdrop > 0.5, i.positionCS.z, depth);
        }
        ENDHLSL

        Pass
        {
            Name "Forward"
            Tags { "LightMode" = "UniversalForward" }
            Cull Front ZWrite On ZTest LEqual

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag

            float4 Frag(Varyings i, out float depth : SV_Depth) : SV_Target
            {
                float3 color;
                if (!Scene(i, color, depth))
                    discard;
                return float4(color, 1.0);
            }
            ENDHLSL
        }

        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }
            Cull Front ZWrite On ZTest LEqual ColorMask R

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag

            float4 Frag(Varyings i, out float depth : SV_Depth) : SV_Target
            {
                float3 color;
                if (!Scene(i, color, depth))
                    discard;
                return depth;
            }
            ENDHLSL
        }
    }
}
