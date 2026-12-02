// GLSL Studies: Shader Graph node for animal/06_chambered_nautilus_spiral (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.
// Upstream: gokayfem/glsl-studies animal/lib/06_chambered_nautilus_spiral.glsl (MIT). See Third Party Notices.md.
//
// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color
// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.
// Height is the picture's luminance and Normal is derived from that height: both are approximations.
// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.
// 0 picks it from the pixel footprint of the surface.
#include "ShaderApiReflectionSupport.hlsl"
#include "../../Generated/animal/06_chambered_nautilus_spiral.hlsl"
#include "../GlslStudiesNodeCommon.hlsl"

/// <funchints>
///     <sg:ProviderKey>cgd.glslstudies.animal.chambered_nautilus_spiral</sg:ProviderKey>
///     <sg:DisplayName>Chambered Nautilus Spiral</sg:DisplayName>
///     <sg:SearchCategory>GLSL Studies/Animal</sg:SearchCategory>
///     <sg:SearchName>Chambered Nautilus Spiral</sg:SearchName>
///     <sg:SearchTerms>GLSL Studies, chambered, nautilus, spiral, animal</sg:SearchTerms>
///     <sg:Tooltip>Chambered Nautilus Spiral (glsl-studies animal/06_chambered_nautilus_spiral). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>
/// </funchints>
/// <paramhints name = "uv">
///     <UV/>
///     <Default>UV0</Default>
/// </paramhints>
/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>
/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>
/// <paramhints name = "c_shellColor"><sg:DisplayName>Shell Colour</sg:DisplayName><sg:Default>0.748414, 0.603827, 0.380056</sg:Default></paramhints>
/// <paramhints name = "c_stripeColor"><sg:DisplayName>Stripe Colour</sg:DisplayName><sg:Default>0.233022, 0.0454504, 0.0143499</sg:Default></paramhints>
/// <paramhints name = "p_stripeStrength"><sg:DisplayName>Stripe Strength</sg:DisplayName><sg:Range>0, 1</sg:Range><sg:Default>0.87</sg:Default></paramhints>
/// <paramhints name = "c_nacreColor"><sg:DisplayName>Nacre Colour</sg:DisplayName><sg:Default>0.767769, 0.679293, 0.497942</sg:Default></paramhints>
/// <paramhints name = "c_nacreShadeColor"><sg:DisplayName>Nacre Shade Colour</sg:DisplayName><sg:Default>0.187317, 0.142162, 0.100482</sg:Default></paramhints>
/// <paramhints name = "c_lipColor"><sg:DisplayName>Lip Colour</sg:DisplayName><sg:Default>0.911408, 0.761932, 0.474051</sg:Default></paramhints>
/// <paramhints name = "p_septumThickness"><sg:DisplayName>Septum Thickness</sg:DisplayName><sg:Range>0, 0.04</sg:Range><sg:Default>0.014</sg:Default></paramhints>
/// <paramhints name = "c_groundColor"><sg:DisplayName>Ground Colour</sg:DisplayName><sg:Default>0.0432336, 0.0488973, 0.0432336</sg:Default></paramhints>
/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>
/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>
/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>
/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>
UNITY_EXPORT_REFLECTION
void GlslStudies_Animal_ChamberedNautilusSpiral(
    float2 uv, float scale, float resolution, float3 c_shellColor, float3 c_stripeColor, float p_stripeStrength, float3 c_nacreColor, float3 c_nacreShadeColor, float3 c_lipColor, float p_septumThickness, float3 c_groundColor, float normalStrength,
    out float3 color, out float height, out float3 normalTS)
{
    float res;
    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);
    // study parameters (Tools~/transpiler/params)
    gs_animal_chambered_nautilus_spiral_gsp_shellColor = GlslStudies_LinearToSRGB(c_shellColor);
    gs_animal_chambered_nautilus_spiral_gsp_stripeColor = GlslStudies_LinearToSRGB(c_stripeColor);
    gs_animal_chambered_nautilus_spiral_gsp_stripeStrength = p_stripeStrength;
    gs_animal_chambered_nautilus_spiral_gsp_nacreColor = GlslStudies_LinearToSRGB(c_nacreColor);
    gs_animal_chambered_nautilus_spiral_gsp_nacreShadeColor = GlslStudies_LinearToSRGB(c_nacreShadeColor);
    gs_animal_chambered_nautilus_spiral_gsp_lipColor = GlslStudies_LinearToSRGB(c_lipColor);
    gs_animal_chambered_nautilus_spiral_gsp_septumThickness = p_septumThickness;
    gs_animal_chambered_nautilus_spiral_gsp_groundColor = GlslStudies_LinearToSRGB(c_groundColor);
    float4 c;
    gs_animal_chambered_nautilus_spiral_mainImage(fragCoord, float2(res, res), 0.0, c);
    color = GlslStudies_SRGBToLinear(c.rgb);
    height = GlslStudies_Luminance(saturate(c.rgb));
    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);
}
