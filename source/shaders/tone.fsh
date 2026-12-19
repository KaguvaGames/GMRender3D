//#vertex quad.vsh
// Glow, tone curve, dark borders
//#include frame.glsl
//#include tone.glsl
varying vec2 v_uv;
uniform sampler2D u_glow;
uniform float u_glowing;
uniform float u_direct;   // 1: the picture has had its tone curve
void main()
{
    vec4 c = texture2D(gm_BaseTexture, v_uv);
    if (u_glowing > 0.5) c.rgb += texture2D(u_glow, v_uv).rgb / clamp(F_B.w, 1.0, 8.0) * min(F_B.z, 1.0);
    if (F_D.z > 0.0)
    {
        vec2 d = abs(v_uv - 0.5) * (0.564 + 1.41 * min(F_D.z, 1.0));   // as Filament's
        float k = pow(clamp(1.0 - dot(d, d), 0.0, 1.0), 3.0);
        c.rgb *= mix(F_VIGNETTE.rgb, vec3(1.0), k);
    }
    if (u_direct < 0.5) c.rgb = tone(c.rgb / max(c.a, 0.001)) * c.a;
    gl_FragColor = c;
}
