//#vertex quad.vsh
// Depth of field: what isn't at the focus distance gets a round blur, as wide as a lens makes it
//#include frame.glsl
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
