//#vertex quad.vsh
#ifdef _YY_GLSLES_
precision highp float;
#endif
// Soft corner shadows from the distance picture (a 14-step spiral around each point)
varying vec2 v_uv;
uniform vec4 u_p;      // tan half width, tan half height, radius, strength
uniform vec4 u_size;   // full picture, 1 / size
float z_at(vec2 uv) { vec2 d = texture2D(gm_BaseTexture, uv).rg; return d.x + d.y; }
uniform float u_flat;   // 1: no perspective
vec3 pos(vec2 uv, float z) { vec2 p = (uv * 2.0 - 1.0) * u_p.xy * vec2(1.0, -1.0); return vec3(p * mix(z, 1.0, u_flat), z); }
void main()
{
    vec2 uv0 = (floor(v_uv / u_size.zw) + 0.5) * u_size.zw;   // a pixel's centre: between two pixels, graphics cards differ
    float z = z_at(uv0);
    if (z > 500.0) { gl_FragColor = vec4(1.0, z, 0.0, 1.0); return; }
    vec3 p = pos(uv0, z);
    vec2 e = u_size.zw;
    vec3 l = p - pos(uv0 - vec2(e.x, 0.0), z_at(uv0 - vec2(e.x, 0.0))), r = pos(uv0 + vec2(e.x, 0.0), z_at(uv0 + vec2(e.x, 0.0))) - p;
    vec3 t = p - pos(uv0 - vec2(0.0, e.y), z_at(uv0 - vec2(0.0, e.y))), b = pos(uv0 + vec2(0.0, e.y), z_at(uv0 + vec2(0.0, e.y))) - p;
    vec3 n = normalize(cross(abs(l.z) < abs(r.z) ? l : r, abs(t.z) < abs(b.z) ? t : b));
    if (n.z > 0.0) n = -n;
    float ph = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) * 6.2831853;
    float rad = min(u_p.z / (mix(z, 1.0, u_flat) * u_p.y * 2.0), 0.25);
    float o = 0.0;
    for (int i = 0; i < 14; i++)
    {
        float k = (float(i) + 0.5) / 14.0, a = float(i) * 2.39996323 * 1.0 + ph;
        vec2 uv = uv0 + vec2(cos(a) * u_size.y * u_size.z, sin(a)) * k * rad;
        vec3 v = pos(uv, z_at(uv)) - p;
        float vv = dot(v, v), vn = dot(v, n) - 0.004 * z;
        float f = max(u_p.z * u_p.z - vv, 0.0) / (u_p.z * u_p.z);
        o += f * f * f * max(vn / (vv + 0.0004), 0.0);
    }
    gl_FragColor = vec4(pow(clamp(1.0 - o * u_p.w / 14.0 * u_p.z * 5.0, 0.0, 1.0), 1.3), z, 0.0, 1.0);
}
