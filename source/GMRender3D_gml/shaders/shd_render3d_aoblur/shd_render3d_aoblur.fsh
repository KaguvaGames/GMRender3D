//#vertex quad.vsh
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying vec2 v_uv;
uniform vec2 u_dir;
void main()
{
    vec2 c = texture2D(gm_BaseTexture, v_uv).rg;
    float s = c.x, w = 1.0;
    for (int i = -4; i <= 4; i++)
    {
        if (i == 0) continue;
        vec2 t = texture2D(gm_BaseTexture, v_uv + u_dir * float(i)).rg;
        float k = exp(-float(i * i) * 0.08) * max(0.0, 1.0 - abs(t.y - c.y) * 12.0 / c.y * 2.0);
        s += t.x * k; w += k;
    }
    gl_FragColor = vec4(s / w, c.y, 0.0, 1.0);
}
