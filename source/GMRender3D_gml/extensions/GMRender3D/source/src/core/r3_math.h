// Small maths of GMRender3D. Matrices: 16 floats, column by column (the translation is m[12..14]), as glTF and Filament.
//
// Inside, everything is in glTF's axes: right-handed, y up. GameMaker's side (z up, left-handed) is the same with y and z
// swapped: a point (x, y, z) of the game is (x, z, y) here. The swap happens in r3_ops.cpp only, with the functions at the end.
#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>

namespace r3
{
constexpr float kPi = 3.14159265358979f;
inline float rad(double d) { return static_cast<float>(d * 0.017453292519943295); }
inline double deg(float r) { return r * 57.29577951308232; }

struct V3
{
    float x = 0, y = 0, z = 0;
    V3 operator+(V3 b) const { return {x + b.x, y + b.y, z + b.z}; }
    V3 operator-(V3 b) const { return {x - b.x, y - b.y, z - b.z}; }
    V3 operator-() const { return {-x, -y, -z}; }
    V3 operator*(float k) const { return {x * k, y * k, z * k}; }
    V3 operator*(V3 b) const { return {x * b.x, y * b.y, z * b.z}; }
    V3& operator+=(V3 b) { return *this = *this + b; }
    float& operator[](int i) { return (&x)[i]; }
    float operator[](int i) const { return (&x)[i]; }
};
inline float dot(V3 a, V3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
inline V3 cross(V3 a, V3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
inline float length(V3 a) { return std::sqrt(dot(a, a)); }
inline V3 normal(V3 a, V3 other = {0, 1, 0}) { const float l = length(a); return l > 1e-20f ? a * (1 / l) : other; }
inline V3 vmin(V3 a, V3 b) { return {std::min(a.x, b.x), std::min(a.y, b.y), std::min(a.z, b.z)}; }
inline V3 vmax(V3 a, V3 b) { return {std::max(a.x, b.x), std::max(a.y, b.y), std::max(a.z, b.z)}; }
inline V3 lerp(V3 a, V3 b, float k) { return a + (b - a) * k; }

struct Q
{
    float x = 0, y = 0, z = 0, w = 1;
    Q operator*(Q b) const
    {
        return {w * b.x + x * b.w + y * b.z - z * b.y, w * b.y - x * b.z + y * b.w + z * b.x, w * b.z + x * b.y - y * b.x + z * b.w, w * b.w - x * b.x - y * b.y - z * b.z};
    }
    V3 operator*(V3 v) const { const V3 u{x, y, z}, t = cross(u, v) * 2; return v + t * w + cross(u, t); }
    Q inverse() const { return {-x, -y, -z, w}; }
};
inline Q normal(Q q) { const float l = std::sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w); return l > 1e-20f ? Q{q.x / l, q.y / l, q.z / l, q.w / l} : Q{}; }
inline Q turn(V3 axis, float angle) { const float s = std::sin(angle / 2); return {axis.x * s, axis.y * s, axis.z * s, std::cos(angle / 2)}; }
inline Q slerp(Q a, Q b, float k)
{
    float d = a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
    if (d < 0) { b = {-b.x, -b.y, -b.z, -b.w}; d = -d; }
    float p = 1 - k, q = k;
    if (d < 0.9995f) { const float t = std::acos(d), s = std::sin(t); p = std::sin(p * t) / s; q = std::sin(q * t) / s; }
    return normal(Q{a.x * p + b.x * q, a.y * p + b.y * q, a.z * p + b.z * q, a.w * p + b.w * q});
}

struct M4
{
    float m[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
    M4 operator*(const M4& b) const
    {
        M4 r;
        for (int c = 0; c < 4; ++c)
            for (int i = 0; i < 4; ++i) r.m[c * 4 + i] = m[i] * b.m[c * 4] + m[4 + i] * b.m[c * 4 + 1] + m[8 + i] * b.m[c * 4 + 2] + m[12 + i] * b.m[c * 4 + 3];
        return r;
    }
    V3 col(int c) const { return {m[c * 4], m[c * 4 + 1], m[c * 4 + 2]}; }
    void col(int c, V3 v) { m[c * 4] = v.x; m[c * 4 + 1] = v.y; m[c * 4 + 2] = v.z; }
    V3 point(V3 v) const { return col(0) * v.x + col(1) * v.y + col(2) * v.z + col(3); }
    V3 dir(V3 v) const { return col(0) * v.x + col(1) * v.y + col(2) * v.z; }
};
inline M4 place(V3 t, Q r, V3 s) { M4 o; o.col(0, r * V3{s.x, 0, 0}); o.col(1, r * V3{0, s.y, 0}); o.col(2, r * V3{0, 0, s.z}); o.col(3, t); return o; }
inline Q rotationOf(V3 x, V3 y, V3 z)   // three axes, right-handed, 1 long
{
    const float t = x.x + y.y + z.z;
    Q q;
    if (t > 0) { const float s = std::sqrt(t + 1) * 2; q = {(y.z - z.y) / s, (z.x - x.z) / s, (x.y - y.x) / s, s / 4}; }
    else if (x.x > y.y && x.x > z.z) { const float s = std::sqrt(1 + x.x - y.y - z.z) * 2; q = {s / 4, (y.x + x.y) / s, (z.x + x.z) / s, (y.z - z.y) / s}; }
    else if (y.y > z.z) { const float s = std::sqrt(1 + y.y - x.x - z.z) * 2; q = {(y.x + x.y) / s, s / 4, (z.y + y.z) / s, (z.x - x.z) / s}; }
    else { const float s = std::sqrt(1 + z.z - x.x - y.y) * 2; q = {(z.x + x.z) / s, (z.y + y.z) / s, s / 4, (x.y - y.x) / s}; }
    return normal(q);
}
inline void takeApart(const M4& m, V3& t, Q& r, V3& s)
{
    t = m.col(3);
    V3 x = m.col(0), y = m.col(1), z = m.col(2);
    s = {length(x), length(y), length(z)};
    if (dot(cross(x, y), z) < 0) s.x = -s.x;
    x = s.x ? x * (1 / s.x) : V3{1, 0, 0}; y = s.y ? y * (1 / s.y) : V3{0, 1, 0}; z = s.z ? z * (1 / s.z) : V3{0, 0, 1};
    r = rotationOf(x, y, z);
}
inline M4 inverse(const M4& a)   // of a placement (the last row is 0 0 0 1)
{
    const V3 x = a.col(0), y = a.col(1), z = a.col(2), t = a.col(3);
    V3 p = cross(y, z), q = cross(z, x), r = cross(x, y);
    const float d = dot(x, p);
    if (std::fabs(d) < 1e-30f) return M4();
    p = p * (1 / d); q = q * (1 / d); r = r * (1 / d);
    M4 o;
    o.m[0] = p.x; o.m[4] = p.y; o.m[8] = p.z; o.m[12] = -dot(p, t);
    o.m[1] = q.x; o.m[5] = q.y; o.m[9] = q.z; o.m[13] = -dot(q, t);
    o.m[2] = r.x; o.m[6] = r.y; o.m[10] = r.z; o.m[14] = -dot(r, t);
    return o;
}

struct Box
{
    V3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
    bool empty() const { return lo.x > hi.x; }
    void add(V3 p) { lo = vmin(lo, p); hi = vmax(hi, p); }
    void add(const Box& b) { if (!b.empty()) { add(b.lo); add(b.hi); } }
    Box moved(const M4& m) const
    {
        if (empty()) return *this;
        const V3 c = m.point((lo + hi) * 0.5f), h = (hi - lo) * 0.5f;
        V3 e;
        for (int i = 0; i < 3; ++i) e[i] = std::fabs(m.m[i]) * h.x + std::fabs(m.m[4 + i]) * h.y + std::fabs(m.m[8 + i]) * h.z;
        Box b; b.lo = c - e; b.hi = c + e;
        return b;
    }
    bool ray(V3 o, V3 inv, float far) const
    {
        float a = 0, b = far;
        for (int i = 0; i < 3; ++i)
        {
            float t0 = (lo[i] - o[i]) * inv[i], t1 = (hi[i] - o[i]) * inv[i];
            if (t0 > t1) std::swap(t0, t1);
            if (t0 > a) a = t0;
            if (t1 < b) b = t1;
            if (a > b) return false;
        }
        return true;
    }
};

// ---- GameMaker's side <-> inside
inline V3 gmv(double x, double y, double z) { return {static_cast<float>(x), static_cast<float>(z), static_cast<float>(y)}; }
inline V3 gmv(V3 v) { return {v.x, v.z, v.y}; }
inline Q gmq(double x, double y, double z, double w) { return normal(Q{static_cast<float>(-x), static_cast<float>(-z), static_cast<float>(-y), static_cast<float>(w)}); }   // both ways
inline Q fromAngles(double rx, double ry, double rz)   // matrix_build turns around y first, then x, then z
{
    const Q x = turn({1, 0, 0}, -rad(std::fmod(rx, 360.0))), y = turn({0, 1, 0}, -rad(std::fmod(ry, 360.0))), z = turn({0, 0, 1}, -rad(std::fmod(rz, 360.0)));
    const Q q = z * x * y;
    return gmq(q.x, q.y, q.z, q.w);
}
inline void toAngles(Q q, double& rx, double& ry, double& rz)
{
    const Q g = gmq(q.x, q.y, q.z, q.w);
    const M4 m = place({}, g, {1, 1, 1});
    const float s = m.m[6];
    float x, y, z;
    if (s > 0.999999f || s < -0.999999f) { x = s > 0 ? kPi / 2 : -kPi / 2; y = 0; z = std::atan2(m.m[1], m.m[0]); }
    else { x = std::asin(s); y = std::atan2(-m.m[2], m.m[10]); z = std::atan2(-m.m[4], m.m[5]); }
    rx = deg(-x); ry = deg(-y); rz = deg(-z);
}
inline M4 gmv(const M4& a)   // the same matrix on the other side: both ways
{
    M4 o;
    const int k[4] = {0, 2, 1, 3};
    for (int c = 0; c < 4; ++c) for (int r = 0; r < 4; ++r) o.m[c * 4 + r] = a.m[k[c] * 4 + k[r]];
    return o;
}

inline float toLinear(float c) { return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f); }
inline V3 color(double gmColor)   // GameMaker's b g r number -> linear light
{
    const auto c = static_cast<std::uint32_t>(static_cast<std::int64_t>(gmColor));
    return {toLinear((c & 255) / 255.f), toLinear((c >> 8 & 255) / 255.f), toLinear((c >> 16 & 255) / 255.f)};
}
}  // namespace r3
