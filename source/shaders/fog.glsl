// Fog as Filament computes it: thicker towards the ground, and brighter towards the sun
vec4 fog_at(vec3 d, float far)   // d: from the eye, metres; gives colour x amount, amount
{
    if (F_FOG.x <= 0.0) return vec4(0.0);
    float h = F_FOG.w * d.y;
    float k = F_FOG.x * exp(-F_FOG.w * (F_EYE.y - F_FOG.z)) * (abs(h) > 0.001 ? (1.0 - exp(-h)) / h : 1.0);
    float a = min(1.0 - exp(-max(k * max(far - F_FOG.y, 0.0), 0.0)), F_FOG_COL.w);
    vec3 c = F_FOG_COL.rgb * F_SKY.x;
    if (F_A.x > 0.0) c += F_SUN_COL * 0.0795775 * pow(max(dot(d / max(far, 0.001), F_SUN.xyz), 0.0), 2.0 + 60.0 * (1.0 - min(F_A.x, 1.0)));
    return vec4(c * a, a);
}
