//#vertex quad.vsh
// What is behind the scene
//#include frame.glsl
//#include env.glsl
//#include fog.glsl
//#include tone.glsl
varying vec2 v_uv;
uniform float u_direct;
void main()
{
    vec2 p = v_uv * vec2(2.0, -2.0) + vec2(-1.0, 1.0);
    vec3 d = F_FWD.w > 0.5 ? F_FWD.xyz : normalize(F_FWD.xyz + F_RIGHT.xyz * p.x + F_UP.xyz * p.y);
    vec4 c = vec4(F_BACK.rgb * F_BACK.a, F_BACK.a);
    if (F_SKY.z > 0.5) c = vec4(F_SKY.w > 0.0 ? env_rough(d, F_SKY.w) : env_sharp(d), 1.0);
    if (c.a > 0.0 && F_FOG.x > 0.0) { vec4 f = fog_at(d * 2000.0, 2000.0); c.rgb = c.rgb * (1.0 - f.a) + f.rgb * c.a; }
    if (u_direct > 0.5) c.rgb = tone(c.rgb / max(c.a, 0.001)) * c.a;
    gl_FragColor = c + texture2D(gm_BaseTexture, v_uv) * 1e-20;
}
