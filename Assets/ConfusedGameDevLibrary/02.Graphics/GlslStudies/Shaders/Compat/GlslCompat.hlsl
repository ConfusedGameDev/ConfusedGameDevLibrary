// GLSL Studies: GLSL ES 3.00 compatibility helpers for transpiled code.
// Hand-written. Included by every generated file.
#ifndef GLSL_STUDIES_COMPAT_INCLUDED
#define GLSL_STUDIES_COMPAT_INCLUDED

// GLSL mod() floors; HLSL fmod() truncates, so results differ for negative x.
float  glsl_mod(float  x, float  y) { return x - y * floor(x / y); }
float2 glsl_mod(float2 x, float2 y) { return x - y * floor(x / y); }
float3 glsl_mod(float3 x, float3 y) { return x - y * floor(x / y); }
float4 glsl_mod(float4 x, float4 y) { return x - y * floor(x / y); }
float2 glsl_mod(float2 x, float  y) { return x - y * floor(x / y); }
float3 glsl_mod(float3 x, float  y) { return x - y * floor(x / y); }
float4 glsl_mod(float4 x, float  y) { return x - y * floor(x / y); }

// GLSL matN(s): diagonal matrix.
float2x2 glsl_mat2(float s) { return float2x2(s, 0, 0, s); }
float3x3 glsl_mat3(float s) { return float3x3(s, 0, 0, 0, s, 0, 0, 0, s); }
float4x4 glsl_mat4(float s) { return float4x4(s, 0, 0, 0, 0, s, 0, 0, 0, 0, s, 0, 0, 0, 0, s); }

#endif // GLSL_STUDIES_COMPAT_INCLUDED
