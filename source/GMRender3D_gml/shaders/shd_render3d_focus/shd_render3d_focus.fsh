//#vertex quad.vsh
// Depth of field: what isn't at the focus distance gets a round blur, as wide as a lens makes it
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
varying vec2 v_uv;
uniform sampler2D u_depth;
float wide(vec2 uv)   // half the circle, in parts of the picture's height; below 0: in front
{
    vec2 d = texture2D(u_depth, uv).rg;
    float z = max(d.x + d.y, 0.01), lens = 0.012 / F_UP.w, at = max(F_D.x, lens * 1.5);
    return clamp(1.5 * F_D.y * lens * lens / (at - lens) / 0.024 * (1.0 - at / z), -0.03, 0.03);
}
void main()
{
    float me = wide(v_uv), ph = fract(52.9829189 * fract(dot(floor(v_uv * F_SIZE.xy), vec2(0.06711056, 0.00583715)))) * 6.2831853, w = 1.0;
    vec4 s = texture2D(gm_BaseTexture, v_uv);
    float most = 0.03 * min(F_D.y * 2.0, 1.0);
    for (int i = 0; i < 40; i++)
    {
        float r = sqrt((float(i) + 0.5) / 40.0) * most, a = float(i) * 2.39996323 + ph;
        vec2 uv = v_uv + vec2(cos(a) * F_SIZE.y * F_SIZE.z, sin(a)) * r;
        float t = wide(uv);
        // sharp things behind don't run into it; blurred things in front do
        float reach = t > me ? min(abs(t), abs(me)) : abs(t);
        float k = smoothstep(r - 1.5 * F_SIZE.w, r + 0.5 * F_SIZE.w, reach);
        s += texture2D(gm_BaseTexture, uv) * k;
        w += k;
    }
    gl_FragColor = s / w;
}
