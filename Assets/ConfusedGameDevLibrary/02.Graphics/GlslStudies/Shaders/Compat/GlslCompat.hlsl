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

// v[i] = x with a run-time index (fxc cannot address a vector component dynamically). Returns x.
float glsl_setc(inout float2 v, int i, float x) { v = float2(i == 0 ? x : v.x, i == 1 ? x : v.y); return x; }
float glsl_setc(inout float3 v, int i, float x) { v = float3(i == 0 ? x : v.x, i == 1 ? x : v.y, i == 2 ? x : v.z); return x; }
float glsl_setc(inout float4 v, int i, float x) { v = float4(i == 0 ? x : v.x, i == 1 ? x : v.y, i == 2 ? x : v.z, i == 3 ? x : v.w); return x; }

// Step count of a study's march loop. A scene shader may define GS_STEPS before including a study to trade
// quality for speed; the identity keeps upstream's budget.
#ifndef GS_STEPS
#define GS_STEPS(n) (n)
#endif

#endif // GLSL_STUDIES_COMPAT_INCLUDED
