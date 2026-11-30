// GLSL Studies: Shader Graph node for textiles/01_stockinette_knit_loops (Tier B). Hand-written wrapper.
// Upstream: gokayfem/glsl-studies textiles/lib/01_stockinette_knit_loops.glsl (MIT). See Third Party Notices.md.
//
// Tier B: the pattern is extracted from the study's main(). The body below mirrors upstream main()
// with three changes: the plane position comes from UV instead of the screen, the study's own
// vignette and dither (finish()) are dropped, and in pattern mode the live course and the needle are
// moved far away so every course is a regular knit row.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/textiles/01_stockinette_knit_loops.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

// Rows between the pattern origin and the live course in pattern mode (keeps id.y far from 0).
static const float GlslStudies_Stockinette_PatternRows = 200.0;

void GlslStudies_Stockinette_Eval(float2 p, float pixelWidth, bool liveEdge, out float3 color, out float3 albedo,
                                  out float height, out float3 normal, out float coverage)
{
    gs_textiles_stockinette_knit_loops_setup(p, pixelWidth);
    float3 baseCloth = gs_textiles_stockinette_knit_loops_cloth(p, float3(0.69, 0.62, 0.51), 29.0);
    if (liveEdge)
    {
        // The needle runs across the live course, in front of the heads and behind the legs.
        gs_textiles_stockinette_knit_loops_tube(float3(-15, 0.45, -0.055), float3(15, 0.45, -0.055), 0.128, 0.0, float3(0.72, 0.441, 0.235), 1.0);
    }
    float2 cell = floor(p / float2(0.82, 0.62) + 0.5);
    for (int j = -1; j <= 1; j++)
    {
        for (int i = -1; i <= 1; i++)
        {
            float2 id = cell + float2(i, j);
            if (id.y > 0.0)
            {
                continue;
            }
            float3 dye = lerp(float3(0.48, 0.139, 0.090), float3(0.76, 0.29, 0.164),
                              0.47 + 0.18 * gs_textiles_stockinette_knit_loops_rnd(id) + 0.27 * gs_textiles_stockinette_knit_loops_noiseAt(id * 0.37 + 9.0));
            if (glsl_mod(id.y + 24.0, 13.0) < 2.0)
            {
                dye = lerp(dye, float3(0.79, 0.46, 0.32), 0.63);
            }
            float run = id.x * 2.04;
            for (int k = 0; k < 10; k++)
            {
                float3 a = gs_textiles_stockinette_knit_loops_loopKnot(k, id);
                float3 b = gs_textiles_stockinette_knit_loops_loopKnot(k + 1, id);
                float3 prev = a;
                for (int m = 1; m <= 3; m++)
                {
                    float3 now = gs_textiles_stockinette_knit_loops_cubic(gs_textiles_stockinette_knit_loops_loopKnot(k - 1, id), a, b, gs_textiles_stockinette_knit_loops_loopKnot(k + 2, id), float(m) / 3.0);
                    gs_textiles_stockinette_knit_loops_tube(prev, now, 0.122, run, dye, 0.0);
                    run += length(now - prev);
                    prev = now;
                }
            }
        }
    }
    const float baseZ = -0.35;
    color = gs_textiles_stockinette_knit_loops_yarnColor(baseCloth, baseZ);
    coverage = gs_textiles_stockinette_knit_loops_silhouette;
    bool yarn = gs_textiles_stockinette_knit_loops_hit.z > -7.0;
    albedo = lerp(baseCloth, yarn ? gs_textiles_stockinette_knit_loops_hit.dye : baseCloth, coverage);
    height = lerp(baseZ, yarn ? gs_textiles_stockinette_knit_loops_hit.z : baseZ, coverage);
    normal = normalize(lerp(float3(0, 0, 1), yarn ? gs_textiles_stockinette_knit_loops_hit.normal : float3(0, 0, 1), coverage));
}

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.textiles.stockinette_knit_loops</sg:ProviderKey>
///     <sg:DisplayName>Stockinette Knit</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Textiles</sg:SearchCategory>
///     <sg:SearchName>Stockinette Knit</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, knit, stockinette, wool, yarn, textiles</sg:SearchTerms>
///     <sg:Tooltip>Courses of heathered wool knit loops (glsl-studies textiles/01_stockinette_knit_loops). Expensive: bake it for standalone headsets.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>6</sg:Default></paramhints>
/// <paramhints name = "rotation"><sg:DisplayName>Rotation (rad)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "filterWidth"><sg:DisplayName>Filter Width (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "liveEdge"><sg:DisplayName>Live Edge And Needle</sg:DisplayName><sg:Static/></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "albedo"><sg:DisplayName>Albedo</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
/// <paramhints name = "coverage"><sg:DisplayName>Yarn Coverage</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Textiles_StockinetteKnit(
    float2 uv, float scale, float rotation, float filterWidth, bool liveEdge,
    out float3 color, out float3 albedo, out float height, out float3 normalTS, out float coverage)
{
    float c = cos(rotation), s = sin(rotation);
    float2x2 rotM = float2x2(c, -s, s, c);
    float2 p = mul(rotM, uv * scale);
    // Upstream frames the live course at the top of the screen; pattern mode starts far below it.
    p.y += liveEdge ? 0.0 : -GlslStudies_Stockinette_PatternRows * 0.62;

    float3 srgb, dyeSrgb, n;
    float h, cov;
    // Pixel footprint in pattern units: drives the study's own anti-aliasing and detail fade.
    float pw = filterWidth > 0.0 ? filterWidth : max(fwidth(p.x), fwidth(p.y));
    GlslStudies_Stockinette_Eval(p, max(pw, 1e-5), liveEdge, srgb, dyeSrgb, h, n, cov);

    color = GlslStudies_SRGBToLinear(srgb);
    albedo = GlslStudies_SRGBToLinear(dyeSrgb);
    height = (h + 0.35) / 0.6;              // ~0 on the backing cloth, ~1 on the top of a loop
    n.xy = mul(n.xy, rotM);                 // back to UV space
    normalTS = normalize(n);
    coverage = cov;
}
