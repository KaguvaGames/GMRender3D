#define SKIN
#define BEND
// Every vertex of the light path. One buffer has up to 60 copies of a mesh; in_TextureCoord2.z says which one it is
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
attribute vec4 in_TextureCoord1;  // tangent
attribute vec4 in_TextureCoord2;  // second uv, copy
#ifdef SKIN
attribute vec4 in_Colour1;        // bones
attribute vec4 in_TextureCoord3;  // weights
#endif
uniform vec4 u_c[4];              // scene -> picture
uniform float u_flip;             // OpenGL's pictures start at the bottom
uniform vec4 u_t[180];            // 60 matrices, 3 rows each
vec4 r0, r1, r2;
void rows(float i) { int k = int(i + 0.5) * 3; r0 = u_t[k]; r1 = u_t[k + 1]; r2 = u_t[k + 2]; }
void place()
{
#ifdef SKIN
    vec4 j = floor(in_Colour1 * 255.0 + 0.5), w = in_TextureCoord3;
    vec4 a, b, c;
    rows(j.x); a = r0 * w.x; b = r1 * w.x; c = r2 * w.x;
    rows(j.y); a += r0 * w.y; b += r1 * w.y; c += r2 * w.y;
    rows(j.z); a += r0 * w.z; b += r1 * w.z; c += r2 * w.z;
    rows(j.w); a += r0 * w.w; b += r1 * w.w; c += r2 * w.w;
    r0 = a; r1 = b; r2 = c;
#else
    rows(in_TextureCoord2.z);
#endif
}
vec3 point(vec3 p) { vec4 q = vec4(p, 1.0); return vec3(dot(r0, q), dot(r1, q), dot(r2, q)); }
vec3 way(vec3 d) { return vec3(dot(r0.xyz, d), dot(r1.xyz, d), dot(r2.xyz, d)); }
vec3 normal_way(vec3 n)           // right for uneven scales too
{
    vec3 a = vec3(r0.x, r1.x, r2.x), b = vec3(r0.y, r1.y, r2.y), c = vec3(r0.z, r1.z, r2.z);
    vec3 m = cross(b, c) * n.x + cross(c, a) * n.y + cross(a, b) * n.z;
    return dot(a, cross(b, c)) < 0.0 ? -m : m;
}
vec4 to_clip(vec3 p) { return u_c[0] * p.x + u_c[1] * p.y + u_c[2] * p.z + u_c[3]; }
uniform vec4 u_wave;   // Water: height, 2 pi / length, speed; time
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_tangent;
varying vec4 v_uv;
varying vec4 v_colour;
varying vec4 v_clip;
float wave(vec2 p, float k, vec2 d, float t) { return sin(dot(p, d) * k + t * sqrt(k)); }
void main()
{
    place();
    vec3 p = point(in_Position);
    if (u_wave.x > 0.0)
    {
        float k = u_wave.y, t = u_wave.w * u_wave.z;
        p.y += u_wave.x * (wave(p.xz, k, vec2(0.8, 0.6), t) * 0.5 + wave(p.xz, k * 1.7, vec2(-0.5, 0.87), t) * 0.25 + wave(p.xz, k * 2.9, vec2(0.2, -0.98), t) * 0.15);
    }
    v_clip = to_clip(p);
    gl_Position = v_clip * vec4(1.0, u_flip, 1.0, 1.0);
    v_world = p;
    v_normal = normal_way(in_Normal);
    v_tangent = vec4(way(in_TextureCoord1.xyz), in_TextureCoord1.w);
    v_uv = vec4(in_TextureCoord, in_TextureCoord2.xy);
    v_colour = in_Colour;
}
