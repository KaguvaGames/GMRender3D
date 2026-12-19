//#vertex surface.vsh
//#variants SKIN BEND SKIN_BEND
// Every material of the light path. BEND: glass and water, which show a copy of the picture behind them
//#include frame.glsl
//#include env.glsl
//#include fog.glsl
//#include light.glsl
//#include tone.glsl
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_tangent;
varying vec4 v_uv;
varying vec4 v_colour;
varying vec4 v_clip;
uniform float u_direct;   // no float pictures here: the tone curve at once
uniform sampler2D u_tnormal;
uniform sampler2D u_trough;
#ifdef BEND
uniform sampler2D u_behind;
#else
uniform sampler2D u_tglow;
uniform sampler2D u_tocclusion;
uniform sampler2D u_ao;
#endif
vec2 at(float set) { return mix(v_uv.xy, v_uv.zw, set) * M_TILE.xy + M_TILE.zw; }
#ifdef BEND
//#include water.glsl
#endif
void show(vec3 c, float a, vec4 fog)
{
    c = c * (1.0 - fog.a) + fog.rgb * a;
    if (u_direct > 0.5) c = tone(c / max(a, 0.001)) * a;
    gl_FragColor = vec4(c, a);
}
void main()
{
    vec4 base = M_BASE * mix(vec4(1.0), vec4(v_colour.rgb, v_colour.a), M_MORE.y);
    if (M_HAS.x > 0.5) { vec4 t = texture2D(gm_BaseTexture, at(M_SETS.x)); base *= vec4(lin(t.rgb), t.a); }
    if (base.a < M_MORE.z) discard;
    float alpha = M_MORE.w > 1.5 ? base.a : 1.0;
    vec3 ray = v_world - F_EYE;
    float far = length(ray);
    vec4 fog = fog_at(ray, far);
    vec3 v = F_FWD.w > 0.5 ? -F_FWD.xyz : -ray / max(far, 1e-5);
    vec3 glow = M_GLOW;
#ifndef BEND
    if (M_LAST.x > 0.5) glow *= lin(texture2D(u_tglow, at(M_LAST.y)).rgb);
#endif
    if (M_KIND > 0.5 && M_KIND < 1.5) { show((base.rgb + glow) * alpha, alpha, fog); return; }

    vec3 n = normalize(v_normal);
    if (M_LAST.z > 0.5 && dot(n, v) < 0.0) n = -n;
    vec3 ng = n;
    vec2 pixel = (v_clip.xy / v_clip.w * vec2(0.5, -0.5) + 0.5) * F_SIZE.xy;
    if (M_HAS.y > 0.5)
    {
        vec3 t = normalize(v_tangent.xyz - n * dot(n, v_tangent.xyz));
        vec3 m = texture2D(u_tnormal, at(M_SETS.y)).xyz * 2.0 - 1.0;
        m.xy *= M_MORE.x;
        n = normalize(t * m.x + cross(n, t) * v_tangent.w * m.y + n * m.z);
    }
    float metal = M_SURFACE.x, rough = M_SURFACE.y, ao = 1.0, sky_ao = 1.0;
    if (M_HAS.z > 0.5) { vec3 o = texture2D(u_trough, at(M_SETS.z)).rgb; metal *= o.b; rough *= o.g; }
#ifdef BEND
    if (M_KIND > 3.5)
    {
        vec2 p = v_world.xz;
        float k = M_WAVES.y, t = F_TIME * M_WAVES.z;
        vec2 s = water(p, k, t);
        n = normalize(vec3(-s.x * M_WAVES.x, 1.0, -s.y * M_WAVES.x));
        base.rgb = mix(base.rgb, M_DEEP.rgb, clamp(dot(n, v), 0.0, 1.0) * 0.85);
        metal = 0.0;
    }
#else
    if (M_HAS.w > 0.5) ao = mix(1.0, texture2D(u_tocclusion, at(M_SETS.w)).r, M_SURFACE.w);
    if (F_C.x > 0.0 && M_MORE.w < 1.5) sky_ao = texture2D(u_ao, pixel * F_SIZE.zw).r;
    ao = min(ao, sky_ao);
#endif
    // shiny bumps get rougher with distance instead of sparkling
#ifdef _YY_GLSLES_
    float bumps = 0.0;   // dFdx needs an #extension line here
#else
    vec3 dx = dFdx(n), dy = dFdy(n);
    float bumps = min(0.15 * (dot(dx, dx) + dot(dy, dy)), 0.18);
#endif
    rough = clamp(rough, 0.045, 1.0);
    float a = rough * rough, a_true = a;
    a = sqrt(clamp(a * a + bumps, 0.0, 1.0));
    rough = sqrt(a);
    vec3 diff = base.rgb * (1.0 - metal) * alpha;
    vec3 f0 = mix(vec3(0.16 * M_SURFACE.z * M_SURFACE.z), base.rgb, metal);
    if (M_COAT.x > 0.0) f0 = mix(f0, clamp(f0 * (f0 * (0.941892 - 0.263008 * f0) + 0.346479) - 0.0285998, 0.0, 1.0), M_COAT.x);   // varnish next to it instead of air
    float nov = max(abs(dot(n, v)), 1e-3);
    vec2 ab = env_brdf(nov, rough);
    float edge = clamp(dot(f0, vec3(16.5)), 0.0, 1.0);
    vec3 comp = 1.0 + f0 * (1.0 / max(ab.x + ab.y, 0.1) - 1.0);
    vec3 mirror = f0 * ab.x + ab.y * edge;
    float through = 0.0;
#ifdef BEND
    through = M_COAT.z;
    diff *= 1.0 - through;
#endif
    float coat = M_COAT.x, coat_a = max(M_COAT.y * M_COAT.y, 0.002), coat_f = 0.0;
    if (coat > 0.0) { float q = 1.0 - max(dot(ng, v), 0.0), q2 = q * q; coat_f = (0.04 + 0.96 * q2 * q2 * q) * coat; }

    vec3 c = vec3(0.0);
    for (int i = -1; i < 8; i++)
    {
        vec3 l, col;
        float k = 1.0;
        if (i < 0)
        {
            if (F_SUN.w < 0.5) continue;
            l = F_SUN.xyz;
            col = F_SUN_COL;
            if (F_SHADOW.w > 0.5 && F_SHADOW.w < 1.5 && dot(ng, l) > 0.0) k = shadow_at(v_world, ng, pixel);
        }
        else
        {
            if (float(i) >= u_f[2].w) break;
            vec4 p = u_f[24 + i], q = u_f[32 + i], w = u_f[40 + i];
            l = p.xyz - v_world;
            float d2 = dot(l, l), s = d2 * p.w;
            l *= inversesqrt(max(d2, 1e-8));
            k = clamp(1.0 - s * s, 0.0, 1.0);
            k = k * k / max(d2, 1e-4);
            float cone = clamp(dot(w.xyz, l) * q.w + w.w, 0.0, 1.0);
            k *= cone * cone;
            col = q.rgb;
            if (i == 0 && F_SHADOW.w > 1.5 && k > 0.0 && dot(ng, l) > 0.0) k *= shadow_at(v_world, ng, pixel);
        }
        float nol = dot(n, l);
        if (M_KIND > 2.5 && M_KIND < 3.5)
        {
            float steps = M_WAVES.w, lit = k > 0.0 ? 1.0 : 0.0;
            float shade = i < 0 ? k : 1.0, amount = clamp(nol, 0.0, 1.0) * shade * steps;
            float s = min((floor(amount) + smoothstep(0.96, 1.0, fract(amount))) / max(steps - 1.0, 1.0), 1.0);
            float shine = smoothstep(0.48, 0.52, pow(clamp(dot(n, normalize(l + v)), 0.0, 1.0), 2.0 / max(a * a, 0.002))) * (1.0 - rough) * shade;
            c += (diff * s + f0 * shine * 4.0) * col * (i < 0 ? 1.0 : k) * lit / PI;
            continue;
        }
        if (nol <= 0.0 || dot(ng, l) <= 0.0) continue;
        vec3 f = diff / PI + min(ggx(n, v, l, nov, a, f0) * comp, vec3(400.0));
        if (coat > 0.0)
        {
            vec3 g = ggx(ng, v, l, max(dot(ng, v), 1e-3), coat_a, vec3(0.04));
            f = f * (1.0 - coat_f) * nol + g * coat * max(dot(ng, l), 0.0);
            nol = 1.0;
        }
        c += f * col * (nol * k);
    }
    vec3 r = reflect(-v, n);
    r = mix(r, n, a * a);
    float horizon = clamp(1.0 + dot(r, ng), 0.0, 1.0);
    float so = clamp(pow(nov + ao, exp2(-16.0 * a - 1.0)) - 1.0 + ao, 0.0, 1.0);
    vec3 sky = diff * env_light(n) * (1.0 - mirror) * ao + env_rough(r, rough) * mirror * comp * (horizon * horizon * so);
#ifdef BEND
    if (through > 0.0)
    {
        // into a thick, round piece and out again
        vec3 t = refract(-v, n, 1.0 / M_COAT.w);
        float nt = dot(n, t), d = M_DEEP.w * -nt;
        vec3 p = v_world + t * d, o = refract(t, normalize(nt * t - n * 0.5), M_COAT.w);
        if (dot(o, o) < 0.1) o = t;
        vec3 seen = env_rough(o, sqrt(a_true));
        if (F_C.w > 0.5)
        {
            vec4 q = u_f[4] * p.x + u_f[5] * p.y + u_f[6] * p.z + u_f[7];
            vec2 uv = q.xy / q.w * vec2(0.5, -0.5) + 0.5;
            vec3 s = vec3(0.0);
            float wide = a_true * 0.35 * clamp(M_DEEP.w * 4.0, 0.2, 1.0), ph = noise_at(pixel) * 6.2831853;
            for (int i = 0; i < 12; i++) s += texture2D(u_behind, clamp(uv + disk(float(i), 12.0, ph) * wide * vec2(F_SIZE.y / F_SIZE.x, 1.0), 0.001, 0.999)).rgb;
            seen = s / 12.0;
        }
        vec3 left = M_KIND > 3.5 ? vec3(1.0) : pow(max(M_DEEP.rgb, vec3(0.002)), vec3(d / M_DEEP.w));
        sky += seen * left * base.rgb * (1.0 - mirror) * through;
    }
    alpha = 1.0;
#endif
    if (coat > 0.0) sky = sky * (1.0 - coat_f) + env_rough(reflect(-v, ng), M_COAT.y) * coat_f;
    show(c + sky + glow * alpha, alpha, fog);
}
