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
