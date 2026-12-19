// The same material model as Filament's: GGX, height-correlated Smith, Schlick, Lambert
const float PI = 3.14159265;
uniform sampler2D u_shadow;
vec3 ggx(vec3 n, vec3 v, vec3 l, float nov, float a, vec3 f0)
{
    vec3 h = normalize(v + l);
    float nol = clamp(dot(n, l), 0.0, 1.0), noh = clamp(dot(n, h), 0.0, 1.0), loh = clamp(dot(l, h), 0.0, 1.0);
    float a2 = a * a;
    vec3 nxh = cross(n, h);              // precise near 1
    float k = a / (dot(nxh, nxh) + noh * noh * a2);
    float d = k * k / PI;
    float vis = 0.5 / max(nol * sqrt((nov - a2 * nov) * nov + a2) + nov * sqrt((nol - a2 * nol) * nol + a2), 1e-5);
    float p = 1.0 - loh, p5 = p * p * p * p * p;
    return (f0 + (clamp(dot(f0, vec3(16.5)), 0.0, 1.0) - f0) * p5) * (d * vis);
}
vec2 env_brdf(float nov, float rough)
{
    vec4 r = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04);
    float a = min(r.x * r.x, exp2(-9.28 * nov)) * r.x + r.y;
    return vec2(-1.04, 1.04) * a + r.zw;   // x: f0's part, y: the edge's part
}
#ifndef _YY_HLSL11_
// the colour goes into a variable first: straight from texture2D it has low precision, and 65536 is too much for that on a phone
float shadow_z(vec2 uv)
{
    vec3 t = texture2D(u_shadow, (floor(uv / F_SHADOW.x) + 0.5) * F_SHADOW.x).rgb;
    return dot(floor(t * 255.0 + 0.5), vec3(65536.0, 256.0, 1.0)) / 16777215.0;
}
#else
float shadow_z(vec2 uv) { return texture2D(u_shadow, uv).r; }
#endif
float noise_at(vec2 p) { return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }
vec2 disk(float i, float n, float ph) { float r = sqrt((i + 0.5) / n), a = i * 2.39996323 + ph; return vec2(cos(a), sin(a)) * r; }
float shadow_at(vec3 world, vec3 n, vec2 pixel)
{
    // one pixel of a lamp's shadow picture covers more, the further away it falls: the numbers are for 2 metres
    float wide = F_SHADOW.w > 1.5 ? max((dot(world, F_SHADOW_Z.xyz) + F_SHADOW_Z.w) * F_SHADOW_KIND.z * 0.5, 1.0) : 1.0;
    float off = F_SHADOW.z + (wide - 1.0) * F_SHADOW_KIND.y * 0.625 / F_SHADOW_KIND.z;
    vec3 p = world + n * F_SHADOW_KIND.y * wide;
    vec4 c = u_f[14] * p.x + u_f[15] * p.y + u_f[16] * p.z + u_f[17];
    if (c.w <= 0.0) return 1.0;
    vec2 uv = c.xy / c.w * vec2(0.5, -0.5) + 0.5;
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) return 1.0;
    float z = dot(p, F_SHADOW_Z.xyz) + F_SHADOW_Z.w - off;
    if (F_SHADOW_KIND.x < 0.5)
    {
        // hard: 4 pixels, mixed
        vec2 q = uv / F_SHADOW.x - 0.5, f = fract(q), o = (floor(q) + 0.5) * F_SHADOW.x;
        float e = F_SHADOW.x;
        return mix(mix(step(z, shadow_z(o)), step(z, shadow_z(o + vec2(e, 0.0))), f.x), mix(step(z, shadow_z(o + vec2(0.0, e))), step(z, shadow_z(o + vec2(e, e))), f.x), f.y);
    }
    float ph = noise_at(pixel) * 6.2831853;
    float w = F_SHADOW.x * 2.0;
    if (F_SHADOW_KIND.x > 1.5)
    {
        // the further the thing that makes it, the softer its edge
        float sum = 0.0, cnt = 0.0, look = clamp(F_SHADOW.w > 1.5 ? F_SHADOW.y * 3.0 / max(z, 0.01) : F_SHADOW.y * 0.35, F_SHADOW.x * 3.0, 0.06);
        for (int i = 0; i < 12; i++)
        {
            float d = shadow_z(uv + disk(float(i), 12.0, ph) * look);
            if (d < z) { sum += d; cnt += 1.0; }
        }
        if (cnt < 0.5) return 1.0;
        float far = z - sum / cnt;
        w = clamp(F_SHADOW.w > 1.5 ? far / max(sum / cnt, 0.01) * F_SHADOW.y / max(z, 0.01) : far * F_SHADOW.y, F_SHADOW.x * 1.2, 0.06);
    }
    float lit = 0.0;
    z -= w * off * 0.35 / F_SHADOW.x;
    for (int i = 0; i < 20; i++) lit += step(z, shadow_z(uv + disk(float(i), 20.0, ph) * w));
    return lit / 20.0;
}
