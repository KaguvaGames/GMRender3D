#define SKIN
#define BEND
//#vertex surface.vsh
//#variants SKIN BEND SKIN_BEND
// Every material of the light path. BEND: glass and water, which show a copy of the picture behind them
#ifdef _YY_GLSLES_
precision highp float;
#endif
// The numbers of a frame and of a material, as src/core/r3_light.cpp writes them
uniform vec4 u_f[63];
uniform vec4 u_m[12];
#define F_TIME u_f[2].z
#define F_SIZE u_f[3]           // pixels, 1 / pixels
#define F_EYE u_f[8].xyz
#define F_FWD u_f[9]            // w: 1 without perspective
#define F_RIGHT u_f[10]
#define F_UP u_f[11]
#define F_SUN u_f[12]           // towards it, w: there is one
#define F_SUN_COL u_f[13].rgb
#define F_SHADOW_Z u_f[18]
#define F_SHADOW u_f[19]        // 1 / size, softness, bias, 1: the sun's, 2: the first lamp's
#define F_SHADOW_KIND u_f[20]   // hard, soft, real; metres along the normal
#define F_SKY u_f[48]           // strength, turned, visible, blur
#define F_BACK u_f[49]
#define F_FOG u_f[50]           // density, start, height, falloff
#define F_FOG_COL u_f[51]
#define F_A u_f[52]             // sun in the fog, exposure, tone curve, contrast
#define F_B u_f[53]             // saturation, temperature, bloom, its size
#define F_C u_f[54]             // occlusion, radius, quality, refraction
#define F_D u_f[55]             // focus distance, focus blur, vignette, grain
#define F_VIGNETTE u_f[57]
#define M_BASE u_m[0]
#define M_GLOW u_m[1].rgb
#define M_KIND u_m[1].w
#define M_SURFACE u_m[2]        // metal, roughness, specular, occlusion
#define M_MORE u_m[3]           // normal strength, vertex colours, cut off, alpha mode
#define M_TILE u_m[4]
#define M_SETS u_m[5]
#define M_COAT u_m[6]           // varnish, its roughness, goes through, refraction index
#define M_DEEP u_m[7]
#define M_WAVES u_m[9]          // height, 2 pi / length, speed, toon steps
#define M_HAS u_m[10]
#define M_LAST u_m[11]          // has a glow picture, its uv, double sided
vec3 lin(vec3 c) { return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878); }
// The sky in a picture of 1024 x 1280: sharp on top, then 5 blurred ones and the light from all sides, 512 x 256 each
uniform sampler2D u_env;
vec4 sky_at(vec2 uv, float i)
{
    vec2 p = vec2(uv.x * 511.0 + 0.5 + mod(i, 2.0) * 512.0, 512.0 + floor(i * 0.5) * 256.0 + clamp(uv.y * 256.0, 0.5, 255.5));
    return texture2D(u_env, p / vec2(1024.0, 1280.0));
}
vec3 turned(vec3 d) { float c = cos(F_SKY.y), s = sin(F_SKY.y); return vec3(d.x * c - d.z * s, d.y, d.x * s + d.z * c); }
vec2 sky_uv(vec3 d)
{
    d = turned(d);
    if (abs(d.x) < 1e-6) d.x = 1e-6;   // straight up or down: atan(0, 0) is not a number on Apple's cards
    return vec2(0.5 + atan(d.z, d.x) * 0.15915494, 0.5 - asin(clamp(d.y, -1.0, 1.0)) * 0.31830989);
}
#ifdef ENV_PACKED
vec3 unpack(vec4 c) { return c.rgb * c.a * c.a * 64.0 * F_SKY.x; }
#else
vec3 unpack(vec4 c) { return c.rgb * F_SKY.x; }
#endif
vec3 env_sharp(vec3 d) { vec2 uv = sky_uv(d); return unpack(texture2D(u_env, vec2((uv.x * 1023.0 + 0.5) / 1024.0, clamp(uv.y * 512.0, 0.5, 511.5) / 1280.0))); }
vec3 env_rough(vec3 d, float rough)
{
    vec2 uv = sky_uv(d);
    float l = 4.0 * rough * (2.0 - rough), i = min(floor(l), 3.0);
    return mix(unpack(sky_at(uv, i)), unpack(sky_at(uv, i + 1.0)), l - i);
}
vec3 env_light(vec3 n) { return unpack(sky_at(sky_uv(n), 5.0)); }
// Fog as Filament computes it: thicker towards the ground, and brighter towards the sun
vec4 fog_at(vec3 d, float far)   // d: from the eye, metres; gives colour x amount, amount
{
    if (F_FOG.x <= 0.0) return vec4(0.0);
    float h = F_FOG.w * d.y;
    float k = F_FOG.x * exp(-F_FOG.w * (F_EYE.y - F_FOG.z)) * (abs(h) > 0.001 ? (1.0 - exp(-h)) / h : 1.0);
    float a = min(1.0 - exp(-max(k * max(far - F_FOG.y, 0.0), 0.0)), F_FOG_COL.w);
    vec3 c = F_FOG_COL.rgb * F_SKY.x;
    if (F_A.x > 0.0) c += F_SUN_COL * 0.0795775 * pow(max(dot(d / max(far, 0.001), F_SUN.xyz), 0.0), 2.0 + 60.0 * (1.0 - min(F_A.x, 1.0)));
    return vec4(c * a, a);
}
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
// Light -> colour: exposure, warmth, contrast, saturation, then one of the curves, then sRGB
vec3 agx(vec3 c)
{
    c = vec3(dot(c, vec3(0.842479062253094, 0.0784335999999992, 0.0792237451477643)), dot(c, vec3(0.0423282422610123, 0.878468636469772, 0.0791661274605434)), dot(c, vec3(0.0423756549057051, 0.0784336, 0.879142973793104)));
    c = clamp((log2(max(c, vec3(1e-10))) + 12.47393) / 16.5, 0.0, 1.0);
    vec3 x2 = c * c, x4 = x2 * x2;
    c = 15.5 * x4 * x2 - 40.14 * x4 * c + 31.96 * x4 - 6.868 * x2 * c + 0.4298 * x2 + 0.1191 * c - 0.00232;
    c = vec3(dot(c, vec3(1.19687900512017, -0.0980208811401368, -0.0990297440797205)), dot(c, vec3(-0.0528968517574562, 1.15190312990417, -0.0989611768448433)), dot(c, vec3(-0.0529716355144438, -0.0980434501171241, 1.15107367264116)));
    return pow(max(c, vec3(0.0)), vec3(2.2));
}
vec3 tone(vec3 c)
{
    c *= F_A.y;
    if (F_B.y != 0.0) c = max(vec3(dot(c, u_f[60].rgb), dot(c, u_f[61].rgb), dot(c, u_f[62].rgb)), vec3(0.0));
    if (F_A.w != 1.0) c = 0.18 * exp2(log2(max(c, vec3(1e-6)) / 0.18) * F_A.w);
    if (F_B.x != 1.0) c = max(mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, F_B.x), vec3(0.0));
    if (F_A.z < 0.5)        // Khronos' PBR Neutral
    {
        float x = min(c.r, min(c.g, c.b));
        c -= x < 0.08 ? x - 6.25 * x * x : 0.04;
        float peak = max(c.r, max(c.g, c.b));
        if (peak >= 0.76)
        {
            float np = 1.0 - 0.0576 / (peak - 0.52);
            c *= np / peak;
            c = mix(vec3(np), c, 1.0 / (0.15 * (peak - np) + 1.0));
        }
    }
    else if (F_A.z < 1.5)   // ACES
    {
        c /= 0.6;
        c = vec3(dot(c, vec3(0.59719, 0.35458, 0.04823)), dot(c, vec3(0.076, 0.90834, 0.01566)), dot(c, vec3(0.0284, 0.13383, 0.83777)));
        c = (c * (c + 0.0245786) - 0.000090537) / (c * (0.983729 * c + 0.4329510) + 0.238081);
        c = vec3(dot(c, vec3(1.60475, -0.53108, -0.07367)), dot(c, vec3(-0.10208, 1.10813, -0.00605)), dot(c, vec3(-0.00327, -0.07276, 1.07602)));
    }
    else if (F_A.z < 2.5) c = c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14);
    else if (F_A.z < 3.5) c = agx(c);
    c = clamp(c, 0.0, 1.0);
    return mix(1.055 * pow(max(c, vec3(0.0031308)), vec3(1.0 / 2.4)) - 0.055, c * 12.92, step(c, vec3(0.0031308)));
}
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_tangent;
varying vec4 v_uv;
varying vec4 v_colour;
varying vec4 v_clip;
uniform float u_direct;   // no float pictures here: the tone curve at once
uniform sampler2D u_tnormal;
uniform sampler2D u_trough;
#ifdef BEND
uniform sampler2D u_behind;
#else
uniform sampler2D u_tglow;
uniform sampler2D u_tocclusion;
uniform sampler2D u_ao;
#endif
vec2 at(float set) { return mix(v_uv.xy, v_uv.zw, set) * M_TILE.xy + M_TILE.zw; }
#ifdef BEND
// Water: three long waves that also move the surface, and ripples on top that never repeat
float wave(vec2 p, float k, vec2 d, float t) { return sin(dot(p, d) * k + t * sqrt(k)); }
vec2 slope(vec2 p, float k, vec2 d, float t, float a) { return d * (cos(dot(p, d) * k + t * sqrt(k)) * a * k); }
float spot(vec2 p) { vec3 q = fract(p.xyx * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 bump(vec2 p)   // how steep smooth noise is here
{
    vec2 i = floor(p), f = p - i, u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0), du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
    float a = spot(i), b = spot(i + vec2(1.0, 0.0)), c = spot(i + vec2(0.0, 1.0)), e = a - b - c + spot(i + vec2(1.0, 1.0));
    return du * (vec2(b - a, c - a) + e * u.yx);
}
vec2 water(vec2 p, float k, float t)
{
    vec2 s = slope(p, k, vec2(0.8, 0.6), t, 0.5) + slope(p, k * 1.7, vec2(-0.5, 0.87), t, 0.25) + slope(p, k * 2.9, vec2(0.2, -0.98), t, 0.15);
    float f = k * 0.55, a = 0.55;
    vec2 q = p, x = vec2(1.0, 0.0), y = vec2(0.0, 1.0);
    for (int i = 0; i < 4; i++)
    {
        // each octave is turned, finer, and drifts its own way
        q = vec2(q.x * 0.8 - q.y * 0.6, q.x * 0.6 + q.y * 0.8); x = vec2(x.x * 0.8 - x.y * 0.6, x.x * 0.6 + x.y * 0.8); y = vec2(y.x * 0.8 - y.y * 0.6, y.x * 0.6 + y.y * 0.8);
        float w = t * sqrt(f) * 0.6;
        vec2 g = (bump(q * f + vec2(w, 7.3)) + bump(q * f * 1.13 + vec2(3.1, -w))) * a * f * 0.5;
        s += vec2(g.x * x.x + g.y * x.y, g.x * y.x + g.y * y.y);
        f *= 1.9; a *= 0.48;
    }
    return s;
}
#endif
void show(vec3 c, float a, vec4 fog)
{
    c = c * (1.0 - fog.a) + fog.rgb * a;
    if (u_direct > 0.5) c = tone(c / max(a, 0.001)) * a;
    gl_FragColor = vec4(c, a);
}
void main()
{
    vec4 base = M_BASE * mix(vec4(1.0), vec4(v_colour.rgb, v_colour.a), M_MORE.y);
    if (M_HAS.x > 0.5) { vec4 t = texture2D(gm_BaseTexture, at(M_SETS.x)); base *= vec4(lin(t.rgb), t.a); }
    if (base.a < M_MORE.z) discard;
    float alpha = M_MORE.w > 1.5 ? base.a : 1.0;
    vec3 ray = v_world - F_EYE;
    float far = length(ray);
    vec4 fog = fog_at(ray, far);
    vec3 v = F_FWD.w > 0.5 ? -F_FWD.xyz : -ray / max(far, 1e-5);
    vec3 glow = M_GLOW;
#ifndef BEND
    if (M_LAST.x > 0.5) glow *= lin(texture2D(u_tglow, at(M_LAST.y)).rgb);
#endif
    if (M_KIND > 0.5 && M_KIND < 1.5) { show((base.rgb + glow) * alpha, alpha, fog); return; }

    vec3 n = normalize(v_normal);
    if (M_LAST.z > 0.5 && dot(n, v) < 0.0) n = -n;
    vec3 ng = n;
    vec2 pixel = (v_clip.xy / v_clip.w * vec2(0.5, -0.5) + 0.5) * F_SIZE.xy;
    if (M_HAS.y > 0.5)
    {
        vec3 t = normalize(v_tangent.xyz - n * dot(n, v_tangent.xyz));
        vec3 m = texture2D(u_tnormal, at(M_SETS.y)).xyz * 2.0 - 1.0;
        m.xy *= M_MORE.x;
        n = normalize(t * m.x + cross(n, t) * v_tangent.w * m.y + n * m.z);
    }
    float metal = M_SURFACE.x, rough = M_SURFACE.y, ao = 1.0, sky_ao = 1.0;
    if (M_HAS.z > 0.5) { vec3 o = texture2D(u_trough, at(M_SETS.z)).rgb; metal *= o.b; rough *= o.g; }
#ifdef BEND
    if (M_KIND > 3.5)
    {
        vec2 p = v_world.xz;
        float k = M_WAVES.y, t = F_TIME * M_WAVES.z;
        vec2 s = water(p, k, t);
        n = normalize(vec3(-s.x * M_WAVES.x, 1.0, -s.y * M_WAVES.x));
        base.rgb = mix(base.rgb, M_DEEP.rgb, clamp(dot(n, v), 0.0, 1.0) * 0.85);
        metal = 0.0;
    }
#else
    if (M_HAS.w > 0.5) ao = mix(1.0, texture2D(u_tocclusion, at(M_SETS.w)).r, M_SURFACE.w);
    if (F_C.x > 0.0 && M_MORE.w < 1.5) sky_ao = texture2D(u_ao, pixel * F_SIZE.zw).r;
    ao = min(ao, sky_ao);
#endif
    // shiny bumps get rougher with distance instead of sparkling
#ifdef _YY_GLSLES_
    float bumps = 0.0;   // dFdx needs an #extension line here
#else
    vec3 dx = dFdx(n), dy = dFdy(n);
    float bumps = min(0.15 * (dot(dx, dx) + dot(dy, dy)), 0.18);
#endif
    rough = clamp(rough, 0.045, 1.0);
    float a = rough * rough, a_true = a;
    a = sqrt(clamp(a * a + bumps, 0.0, 1.0));
    rough = sqrt(a);
    vec3 diff = base.rgb * (1.0 - metal) * alpha;
    vec3 f0 = mix(vec3(0.16 * M_SURFACE.z * M_SURFACE.z), base.rgb, metal);
    if (M_COAT.x > 0.0) f0 = mix(f0, clamp(f0 * (f0 * (0.941892 - 0.263008 * f0) + 0.346479) - 0.0285998, 0.0, 1.0), M_COAT.x);   // varnish next to it instead of air
    float nov = max(abs(dot(n, v)), 1e-3);
    vec2 ab = env_brdf(nov, rough);
    float edge = clamp(dot(f0, vec3(16.5)), 0.0, 1.0);
    vec3 comp = 1.0 + f0 * (1.0 / max(ab.x + ab.y, 0.1) - 1.0);
    vec3 mirror = f0 * ab.x + ab.y * edge;
    float through = 0.0;
#ifdef BEND
    through = M_COAT.z;
    diff *= 1.0 - through;
#endif
    float coat = M_COAT.x, coat_a = max(M_COAT.y * M_COAT.y, 0.002), coat_f = 0.0;
    if (coat > 0.0) { float q = 1.0 - max(dot(ng, v), 0.0), q2 = q * q; coat_f = (0.04 + 0.96 * q2 * q2 * q) * coat; }

    vec3 c = vec3(0.0);
    for (int i = -1; i < 8; i++)
    {
        vec3 l, col;
        float k = 1.0;
        if (i < 0)
        {
            if (F_SUN.w < 0.5) continue;
            l = F_SUN.xyz;
            col = F_SUN_COL;
            if (F_SHADOW.w > 0.5 && F_SHADOW.w < 1.5 && dot(ng, l) > 0.0) k = shadow_at(v_world, ng, pixel);
        }
        else
        {
            if (float(i) >= u_f[2].w) break;
            vec4 p = u_f[24 + i], q = u_f[32 + i], w = u_f[40 + i];
            l = p.xyz - v_world;
            float d2 = dot(l, l), s = d2 * p.w;
            l *= inversesqrt(max(d2, 1e-8));
            k = clamp(1.0 - s * s, 0.0, 1.0);
            k = k * k / max(d2, 1e-4);
            float cone = clamp(dot(w.xyz, l) * q.w + w.w, 0.0, 1.0);
            k *= cone * cone;
            col = q.rgb;
            if (i == 0 && F_SHADOW.w > 1.5 && k > 0.0 && dot(ng, l) > 0.0) k *= shadow_at(v_world, ng, pixel);
        }
        float nol = dot(n, l);
        if (M_KIND > 2.5 && M_KIND < 3.5)
        {
            float steps = M_WAVES.w, lit = k > 0.0 ? 1.0 : 0.0;
            float shade = i < 0 ? k : 1.0, amount = clamp(nol, 0.0, 1.0) * shade * steps;
            float s = min((floor(amount) + smoothstep(0.96, 1.0, fract(amount))) / max(steps - 1.0, 1.0), 1.0);
            float shine = smoothstep(0.48, 0.52, pow(clamp(dot(n, normalize(l + v)), 0.0, 1.0), 2.0 / max(a * a, 0.002))) * (1.0 - rough) * shade;
            c += (diff * s + f0 * shine * 4.0) * col * (i < 0 ? 1.0 : k) * lit / PI;
            continue;
        }
        if (nol <= 0.0 || dot(ng, l) <= 0.0) continue;
        vec3 f = diff / PI + min(ggx(n, v, l, nov, a, f0) * comp, vec3(400.0));
        if (coat > 0.0)
        {
            vec3 g = ggx(ng, v, l, max(dot(ng, v), 1e-3), coat_a, vec3(0.04));
            f = f * (1.0 - coat_f) * nol + g * coat * max(dot(ng, l), 0.0);
            nol = 1.0;
        }
        c += f * col * (nol * k);
    }
    vec3 r = reflect(-v, n);
    r = mix(r, n, a * a);
    float horizon = clamp(1.0 + dot(r, ng), 0.0, 1.0);
    float so = clamp(pow(nov + ao, exp2(-16.0 * a - 1.0)) - 1.0 + ao, 0.0, 1.0);
    vec3 sky = diff * env_light(n) * (1.0 - mirror) * ao + env_rough(r, rough) * mirror * comp * (horizon * horizon * so);
#ifdef BEND
    if (through > 0.0)
    {
        // into a thick, round piece and out again
        vec3 t = refract(-v, n, 1.0 / M_COAT.w);
        float nt = dot(n, t), d = M_DEEP.w * -nt;
        vec3 p = v_world + t * d, o = refract(t, normalize(nt * t - n * 0.5), M_COAT.w);
        if (dot(o, o) < 0.1) o = t;
        vec3 seen = env_rough(o, sqrt(a_true));
        if (F_C.w > 0.5)
        {
            vec4 q = u_f[4] * p.x + u_f[5] * p.y + u_f[6] * p.z + u_f[7];
            vec2 uv = q.xy / q.w * vec2(0.5, -0.5) + 0.5;
            vec3 s = vec3(0.0);
            float wide = a_true * 0.35 * clamp(M_DEEP.w * 4.0, 0.2, 1.0), ph = noise_at(pixel) * 6.2831853;
            for (int i = 0; i < 12; i++) s += texture2D(u_behind, clamp(uv + disk(float(i), 12.0, ph) * wide * vec2(F_SIZE.y / F_SIZE.x, 1.0), 0.001, 0.999)).rgb;
            seen = s / 12.0;
        }
        vec3 left = M_KIND > 3.5 ? vec3(1.0) : pow(max(M_DEEP.rgb, vec3(0.002)), vec3(d / M_DEEP.w));
        sky += seen * left * base.rgb * (1.0 - mirror) * through;
    }
    alpha = 1.0;
#endif
    if (coat > 0.0) sky = sky * (1.0 - coat_f) + env_rough(reflect(-v, ng), M_COAT.y) * coat_f;
    show(c + sky + glow * alpha, alpha, fog);
}
