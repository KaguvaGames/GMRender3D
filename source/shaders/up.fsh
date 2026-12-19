//#vertex quad.vsh
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying vec2 v_uv;
uniform vec3 u_px;
void main()
{
    vec3 s = vec3(0.0);
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++)
        s += texture2D(gm_BaseTexture, v_uv + vec2(float(x), float(y)) * u_px.xy).rgb * (x == 0 ? 2.0 : 1.0) * (y == 0 ? 2.0 : 1.0);
    gl_FragColor = vec4(s / 16.0 * u_px.z, 1.0);
}
