// The sky in a picture of 1024 x 1280: sharp on top, then 5 blurred ones and the light from all sides, 512 x 256 each
uniform sampler2D u_env;
vec4 sky_at(vec2 uv, float i)
{
    vec2 p = vec2(uv.x * 511.0 + 0.5 + mod(i, 2.0) * 512.0, 512.0 + floor(i * 0.5) * 256.0 + clamp(uv.y * 256.0, 0.5, 255.5));
    return texture2D(u_env, p / vec2(1024.0, 1280.0));
}
vec3 turned(vec3 d) { float c = cos(F_SKY.y), s = sin(F_SKY.y); return vec3(d.x * c - d.z * s, d.y, d.x * s + d.z * c); }
vec2 sky_uv(vec3 d)
{
    d = turned(d);
    if (abs(d.x) < 1e-6) d.x = 1e-6;   // straight up or down: atan(0, 0) is not a number on Apple's cards
    return vec2(0.5 + atan(d.z, d.x) * 0.15915494, 0.5 - asin(clamp(d.y, -1.0, 1.0)) * 0.31830989);
}
#ifdef ENV_PACKED
vec3 unpack(vec4 c) { return c.rgb * c.a * c.a * 64.0 * F_SKY.x; }
#else
vec3 unpack(vec4 c) { return c.rgb * F_SKY.x; }
#endif
vec3 env_sharp(vec3 d) { vec2 uv = sky_uv(d); return unpack(texture2D(u_env, vec2((uv.x * 1023.0 + 0.5) / 1024.0, clamp(uv.y * 512.0, 0.5, 511.5) / 1280.0))); }
vec3 env_rough(vec3 d, float rough)
{
    vec2 uv = sky_uv(d);
    float l = 4.0 * rough * (2.0 - rough), i = min(floor(l), 3.0);
    return mix(unpack(sky_at(uv, i)), unpack(sky_at(uv, i + 1.0)), l - i);
}
vec3 env_light(vec3 n) { return unpack(sky_at(sky_uv(n), 5.0)); }
