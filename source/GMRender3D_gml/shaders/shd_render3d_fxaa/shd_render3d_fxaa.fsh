//#vertex quad.vsh
#ifdef _YY_GLSLES_
precision highp float;
#endif
// Smooth edges (a longer search along the edge than the classic small FXAA)
varying vec2 v_uv;
uniform vec2 u_px;
float lum4(vec4 c) { return dot(c.rgb, vec3(0.299, 0.587, 0.114)) + c.a * 0.001; }
float lum(vec2 uv) { return lum4(texture2D(gm_BaseTexture, uv)); }
void main()
{
    vec4 m4 = texture2D(gm_BaseTexture, v_uv);
    float m = lum4(m4), n = lum(v_uv - vec2(0.0, u_px.y)), s = lum(v_uv + vec2(0.0, u_px.y)), w = lum(v_uv - vec2(u_px.x, 0.0)), e = lum(v_uv + vec2(u_px.x, 0.0));
    float hi = max(m, max(max(n, s), max(w, e))), lo = min(m, min(min(n, s), min(w, e))), rng = hi - lo;
    if (rng < max(0.04, hi * 0.125)) { gl_FragColor = m4; return; }
    float nw = lum(v_uv - u_px), se = lum(v_uv + u_px), ne = lum(v_uv + vec2(u_px.x, -u_px.y)), sw = lum(v_uv + vec2(-u_px.x, u_px.y));
    float eh = abs(nw + sw - 2.0 * w) + 2.0 * abs(n + s - 2.0 * m) + abs(ne + se - 2.0 * e);
    float ev = abs(nw + ne - 2.0 * n) + 2.0 * abs(w + e - 2.0 * m) + abs(sw + se - 2.0 * s);
    bool hor = eh >= ev;
    float a = hor ? n : w, b = hor ? s : e;
    float ga = abs(a - m), gb = abs(b - m);
    vec2 stp = hor ? vec2(0.0, u_px.y) : vec2(u_px.x, 0.0);
    if (ga >= gb) stp = -stp;
    float avg = 0.5 * (m + (ga >= gb ? a : b)), g = 0.25 * max(ga, gb);
    vec2 along = hor ? vec2(u_px.x, 0.0) : vec2(0.0, u_px.y);
    vec2 p0 = v_uv + stp * 0.5, p1 = p0, p2 = p0;
    float d1 = 0.0, d2 = 0.0; bool f1 = false, f2 = false;
    for (int i = 0; i < 12; i++)
    {
        float q = i < 5 ? 1.0 : (i < 9 ? 2.0 : 4.0);
        if (!f1) { p1 -= along * q; d1 = lum(p1) - avg; f1 = abs(d1) >= g; }
        if (!f2) { p2 += along * q; d2 = lum(p2) - avg; f2 = abs(d2) >= g; }
    }
    float l1 = hor ? v_uv.x - p1.x : v_uv.y - p1.y, l2 = hor ? p2.x - v_uv.x : p2.y - v_uv.y;
    bool near1 = l1 < l2;
    float off = ((near1 ? d1 : d2) < 0.0) != (m - avg < 0.0) ? 0.5 - min(l1, l2) / (l1 + l2) : 0.0;
    float sub = clamp(abs((2.0 * (n + s + w + e) + nw + ne + sw + se) / 12.0 - m) / rng, 0.0, 1.0);
    sub = sub * sub * (3.0 - 2.0 * sub); sub = sub * sub * 0.6;
    gl_FragColor = texture2D(gm_BaseTexture, v_uv + stp * max(off, sub));
}
