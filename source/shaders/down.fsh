//#vertex quad.vsh
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying vec2 v_uv;
uniform vec3 u_px;  // 1 / source size, first step
void main()
{
    vec3 s = vec3(0.0); float w = 0.0;
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++)
    {
        vec3 c = min(texture2D(gm_BaseTexture, v_uv + vec2(float(x), float(y)) * 1.5 * u_px.xy).rgb, vec3(60.0));
        float k = (x == 0 ? 2.0 : 1.0) * (y == 0 ? 2.0 : 1.0);
        if (u_px.z > 0.5) { float l = max(c.r, max(c.g, c.b)); k /= 1.0 + l; c *= clamp(l - 1.0, 0.0, 1.0); }
        s += c * k; w += k;
    }
    gl_FragColor = vec4(s / w, 1.0);
}
