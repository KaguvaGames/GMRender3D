//#vertex quad.vsh
// What is behind the scene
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
varying vec2 v_uv;
uniform float u_direct;
void main()
{
    vec2 p = v_uv * vec2(2.0, -2.0) + vec2(-1.0, 1.0);
    vec3 d = F_FWD.w > 0.5 ? F_FWD.xyz : normalize(F_FWD.xyz + F_RIGHT.xyz * p.x + F_UP.xyz * p.y);
    vec4 c = vec4(F_BACK.rgb * F_BACK.a, F_BACK.a);
    if (F_SKY.z > 0.5) c = vec4(F_SKY.w > 0.0 ? env_rough(d, F_SKY.w) : env_sharp(d), 1.0);
    if (c.a > 0.0 && F_FOG.x > 0.0) { vec4 f = fog_at(d * 2000.0, 2000.0); c.rgb = c.rgb * (1.0 - f.a) + f.rgb * c.a; }
    if (u_direct > 0.5) c.rgb = tone(c.rgb / max(c.a, 0.001)) * c.a;
    gl_FragColor = c + texture2D(gm_BaseTexture, v_uv) * 1e-20;
}
