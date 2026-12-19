//#vertex quad.vsh
// Render3DView.Blur and .Grain, on both paths
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying vec2 v_uv;
uniform vec4 u_p;   // how wide, grain, time
void main()
{
    vec4 s = texture2D(gm_BaseTexture, v_uv);
    if (u_p.x > 0.0)
    {
        s *= 4.0;
        for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++)
            if (x != 0 || y != 0) s += texture2D(gm_BaseTexture, v_uv + vec2(float(x), float(y)) * u_p.xy) * (x == 0 || y == 0 ? 2.0 : 1.0);
        s /= 16.0;
    }
    if (u_p.z > 0.0)
    {
        float n = fract(sin(dot(floor(v_uv * vec2(1920.0, 1080.0)) + u_p.w * 7.13, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
        float l = dot(s.rgb, vec3(0.3, 0.6, 0.1));
        s.rgb = clamp(s.rgb + n * u_p.z * 0.25 * (1.0 - l * 0.6) * s.a, 0.0, 1.0);
    }
    gl_FragColor = s;
}
