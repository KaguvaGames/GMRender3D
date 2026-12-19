// Water: three long waves that also move the surface, and ripples on top that never repeat
float wave(vec2 p, float k, vec2 d, float t) { return sin(dot(p, d) * k + t * sqrt(k)); }
vec2 slope(vec2 p, float k, vec2 d, float t, float a) { return d * (cos(dot(p, d) * k + t * sqrt(k)) * a * k); }
float spot(vec2 p) { vec3 q = fract(p.xyx * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 bump(vec2 p)   // how steep smooth noise is here
{
    vec2 i = floor(p), f = p - i, u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0), du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
    float a = spot(i), b = spot(i + vec2(1.0, 0.0)), c = spot(i + vec2(0.0, 1.0)), e = a - b - c + spot(i + vec2(1.0, 1.0));
    return du * (vec2(b - a, c - a) + e * u.yx);
}
vec2 water(vec2 p, float k, float t)
{
    vec2 s = slope(p, k, vec2(0.8, 0.6), t, 0.5) + slope(p, k * 1.7, vec2(-0.5, 0.87), t, 0.25) + slope(p, k * 2.9, vec2(0.2, -0.98), t, 0.15);
    float f = k * 0.55, a = 0.55;
    vec2 q = p, x = vec2(1.0, 0.0), y = vec2(0.0, 1.0);
    for (int i = 0; i < 4; i++)
    {
        // each octave is turned, finer, and drifts its own way
        q = vec2(q.x * 0.8 - q.y * 0.6, q.x * 0.6 + q.y * 0.8); x = vec2(x.x * 0.8 - x.y * 0.6, x.x * 0.6 + x.y * 0.8); y = vec2(y.x * 0.8 - y.y * 0.6, y.x * 0.6 + y.y * 0.8);
        float w = t * sqrt(f) * 0.6;
        vec2 g = (bump(q * f + vec2(w, 7.3)) + bump(q * f * 1.13 + vec2(3.1, -w))) * a * f * 0.5;
        s += vec2(g.x * x.x + g.y * x.y, g.x * y.x + g.y * y.y);
        f *= 1.9; a *= 0.48;
    }
    return s;
}
