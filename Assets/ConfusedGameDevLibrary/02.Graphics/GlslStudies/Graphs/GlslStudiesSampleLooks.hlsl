// GLSL Studies: colour treatments used only by the sample graphs. Upstream studies return
// height and masks, not colour, so each sample graph tints the masks here. Copy and change freely.
#include "ShaderApiReflectionSupport.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.samples.terrace_look</sg:ProviderKey>
///     <sg:DisplayName>Terrace Sample Look</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Samples</sg:SearchCategory>
///     <sg:SearchName>Terrace Sample Look</sg:SearchName>
/// </funchints>
/// <paramhints name = "soil"><sg:Color/><sg:Default>0.42, 0.31, 0.2</sg:Default></paramhints>
/// <paramhints name = "crop"><sg:Color/><sg:Default>0.32, 0.45, 0.16</sg:Default></paramhints>
/// <paramhints name = "waterColor"><sg:Color/><sg:Default>0.18, 0.27, 0.3</sg:Default></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sample_TerraceLook(float height, float waterHeight, float levelId, float tread, float riser,
                                    float bundMask, float foot, float rowsMask, float gullyMask,
                                    float3 soil, float3 crop, float3 waterColor,
                                    out float3 baseColor, out float smoothness, out float occlusion)
{
    float3 c = soil * (0.85 + 0.3 * levelId);
    c = lerp(c, crop * (0.8 + 0.4 * rowsMask), tread * (1.0 - gullyMask) * 0.85);
    c = lerp(c, soil * 0.7, riser * 0.6);
    c = lerp(c, soil * 1.15, bundMask * 0.7);
    c *= 1.0 - 0.25 * foot;
    float depth = saturate((waterHeight - height) * 60.0);
    baseColor = lerp(c, waterColor, depth * 0.8);
    smoothness = lerp(0.15, 0.9, depth);
    occlusion = 1.0 - 0.35 * foot;
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.samples.leather_look</sg:ProviderKey>
///     <sg:DisplayName>Leather Sample Look</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Samples</sg:SearchCategory>
///     <sg:SearchName>Leather Sample Look</sg:SearchName>
/// </funchints>
/// <paramhints name = "hide"><sg:Color/><sg:Default>0.36, 0.17, 0.08</sg:Default></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Sample_LeatherLook(float follicleMask, float grainMask, float valleyMask, float wrinkleMask,
                                    float cellId, float lodRoughness, float3 hide,
                                    out float3 baseColor, out float smoothness, out float occlusion)
{
    // Dye pools in the valleys and pores; cell tops are slightly lighter and glossier.
    float3 c = hide * (0.92 + 0.16 * cellId);
    c *= 1.0 - 0.35 * valleyMask - 0.4 * follicleMask - 0.2 * wrinkleMask;
    c *= 0.9 + 0.15 * grainMask;
    baseColor = c;
    smoothness = saturate(0.35 + 0.25 * grainMask - 0.2 * valleyMask - lodRoughness);
    occlusion = 1.0 - 0.4 * valleyMask - 0.3 * follicleMask;
}
