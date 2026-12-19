// Light -> colour: exposure, warmth, contrast, saturation, then one of the curves, then sRGB
vec3 agx(vec3 c)
{
    c = vec3(dot(c, vec3(0.842479062253094, 0.0784335999999992, 0.0792237451477643)), dot(c, vec3(0.0423282422610123, 0.878468636469772, 0.0791661274605434)), dot(c, vec3(0.0423756549057051, 0.0784336, 0.879142973793104)));
    c = clamp((log2(max(c, vec3(1e-10))) + 12.47393) / 16.5, 0.0, 1.0);
    vec3 x2 = c * c, x4 = x2 * x2;
    c = 15.5 * x4 * x2 - 40.14 * x4 * c + 31.96 * x4 - 6.868 * x2 * c + 0.4298 * x2 + 0.1191 * c - 0.00232;
    c = vec3(dot(c, vec3(1.19687900512017, -0.0980208811401368, -0.0990297440797205)), dot(c, vec3(-0.0528968517574562, 1.15190312990417, -0.0989611768448433)), dot(c, vec3(-0.0529716355144438, -0.0980434501171241, 1.15107367264116)));
    return pow(max(c, vec3(0.0)), vec3(2.2));
}
vec3 tone(vec3 c)
{
    c *= F_A.y;
    if (F_B.y != 0.0) c = max(vec3(dot(c, u_f[60].rgb), dot(c, u_f[61].rgb), dot(c, u_f[62].rgb)), vec3(0.0));
    if (F_A.w != 1.0) c = 0.18 * exp2(log2(max(c, vec3(1e-6)) / 0.18) * F_A.w);
    if (F_B.x != 1.0) c = max(mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, F_B.x), vec3(0.0));
    if (F_A.z < 0.5)        // Khronos' PBR Neutral
    {
        float x = min(c.r, min(c.g, c.b));
        c -= x < 0.08 ? x - 6.25 * x * x : 0.04;
        float peak = max(c.r, max(c.g, c.b));
        if (peak >= 0.76)
        {
            float np = 1.0 - 0.0576 / (peak - 0.52);
            c *= np / peak;
            c = mix(vec3(np), c, 1.0 / (0.15 * (peak - np) + 1.0));
        }
    }
    else if (F_A.z < 1.5)   // ACES
    {
        c /= 0.6;
        c = vec3(dot(c, vec3(0.59719, 0.35458, 0.04823)), dot(c, vec3(0.076, 0.90834, 0.01566)), dot(c, vec3(0.0284, 0.13383, 0.83777)));
        c = (c * (c + 0.0245786) - 0.000090537) / (c * (0.983729 * c + 0.4329510) + 0.238081);
        c = vec3(dot(c, vec3(1.60475, -0.53108, -0.07367)), dot(c, vec3(-0.10208, 1.10813, -0.00605)), dot(c, vec3(-0.00327, -0.07276, 1.07602)));
    }
    else if (F_A.z < 2.5) c = c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14);
    else if (F_A.z < 3.5) c = agx(c);
    c = clamp(c, 0.0, 1.0);
    return mix(1.055 * pow(max(c, vec3(0.0031308)), vec3(1.0 / 2.4)) - 0.055, c * 12.92, step(c, vec3(0.0031308)));
}
