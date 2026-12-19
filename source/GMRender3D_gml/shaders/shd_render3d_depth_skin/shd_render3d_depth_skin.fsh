#define SKIN
//#vertex depth.vsh
//#variants SKIN
// How far the nearest thing is: for the shadow's light (u_kind 1) or for the eye (0: in 2 parts, float pictures are half floats)
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying vec3 v_uvz;
uniform float u_kind;
uniform vec4 u_cut;      // alpha, cut off; offset of the uv
uniform vec4 u_tile;
void main()
{
    if (u_cut.y > 0.0 && texture2D(gm_BaseTexture, v_uvz.xy * u_tile.xy + u_tile.zw).a * u_cut.x < u_cut.y) discard;
    float z = v_uvz.z;
    if (u_kind < 0.5) { float k = floor(z * 32.0) / 32.0; gl_FragColor = vec4(k, z - k, 0.0, 1.0); return; }
#ifndef _YY_HLSL11_
    // everywhere but on Windows the shadow picture has bytes, no floats: the depth in 3 of them, exact in every driver
    float q = floor(clamp(z, 0.0, 1.0) * 16777215.0), hi = floor(q / 65536.0);
    q -= hi * 65536.0;
    float mid = floor(q / 256.0);
    gl_FragColor = vec4(hi, mid, q - mid * 256.0, 255.0) / 255.0;
#else
    gl_FragColor = vec4(z, 0.0, 0.0, 1.0);
#endif
}
