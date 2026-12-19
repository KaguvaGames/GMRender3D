// The sky: what is behind the scene, the soft light from all sides and what mirrors show. Both paths draw with these numbers.
#include "r3_core.h"

namespace r3
{
float* loadHdr(const std::uint8_t* d, int size, int* w, int* h);
namespace
{
constexpr int kMirror = 128, kLevels = 5;
// OpenGL's way to number the pixels of a cube: sampling in direction d finds what was written for d
V3 cubeDir(int f, float u, float v)
{
    switch (f)
    {
        case 0: return normal(V3{1, -v, -u});
        case 1: return normal(V3{-1, -v, u});
        case 2: return normal(V3{u, 1, v});
        case 3: return normal(V3{u, -1, -v});
        case 4: return normal(V3{u, -v, 1});
        default: return normal(V3{-u, -v, -1});
    }
}
struct Cube
{
    int n = 0;
    std::vector<float> px;
    void size(int s) { n = s; px.assign(static_cast<std::size_t>(s * s) * 18, 0.f); }
    float* at(int f, int x, int y) { return &px[(static_cast<std::size_t>(f) * static_cast<std::size_t>(n) + static_cast<std::size_t>(y)) * static_cast<std::size_t>(n) * 3 + static_cast<std::size_t>(x) * 3]; }
    V3 look(V3 d) const
    {
        const V3 a{std::fabs(d.x), std::fabs(d.y), std::fabs(d.z)};
        int f;
        float u, v, m;
        if (a.x >= a.y && a.x >= a.z) { f = d.x > 0 ? 0 : 1; m = a.x; u = d.x > 0 ? -d.z : d.z; v = -d.y; }
        else if (a.y >= a.z) { f = d.y > 0 ? 2 : 3; m = a.y; u = d.x; v = d.y > 0 ? d.z : -d.z; }
        else { f = d.z > 0 ? 4 : 5; m = a.z; u = d.z > 0 ? d.x : -d.x; v = -d.y; }
        const float x = std::clamp((u / m + 1) / 2 * static_cast<float>(n) - 0.5f, 0.f, static_cast<float>(n - 1)), y = std::clamp((v / m + 1) / 2 * static_cast<float>(n) - 0.5f, 0.f, static_cast<float>(n - 1));
        const int x0 = static_cast<int>(x), y0 = static_cast<int>(y), x1 = std::min(x0 + 1, n - 1), y1 = std::min(y0 + 1, n - 1);
        const float fx = x - static_cast<float>(x0), fy = y - static_cast<float>(y0);
        auto* c = const_cast<Cube*>(this);
        const auto p = [&](int i, int j) { const float* q = c->at(f, i, j); return V3{q[0], q[1], q[2]}; };
        return lerp(lerp(p(x0, y0), p(x1, y0), fx), lerp(p(x0, y1), p(x1, y1), fx), fy);
    }
};
template <class F> void fill(Cube& c, F f)
{
    for (int k = 0; k < 6; ++k)
        for (int y = 0; y < c.n; ++y)
            for (int x = 0; x < c.n; ++x)
            {
                const V3 p = f(cubeDir(k, (static_cast<float>(x) + 0.5f) / static_cast<float>(c.n) * 2 - 1, (static_cast<float>(y) + 0.5f) / static_cast<float>(c.n) * 2 - 1));
                float* o = c.at(k, x, y);
                o[0] = p.x; o[1] = p.y; o[2] = p.z;
            }
}
Cube half(Cube& a)
{
    Cube b;
    b.size(a.n / 2);
    for (int f = 0; f < 6; ++f)
        for (int y = 0; y < b.n; ++y)
            for (int x = 0; x < b.n; ++x)
                for (int c = 0; c < 3; ++c) b.at(f, x, y)[c] = (a.at(f, x * 2, y * 2)[c] + a.at(f, x * 2 + 1, y * 2)[c] + a.at(f, x * 2, y * 2 + 1)[c] + a.at(f, x * 2 + 1, y * 2 + 1)[c]) / 4;
    return b;
}
// what a surface of that roughness mirrors (GGX, looking straight at it)
V3 rough(const std::vector<Cube>& mips, V3 n, float alpha, int samples)
{
    const V3 t = normal(std::fabs(n.y) < 0.99f ? cross(V3{0, 1, 0}, n) : cross(V3{1, 0, 0}, n)), b = cross(n, t);
    V3 sum;
    float weight = 0;
    const float texel = 4 * kPi / (6 * static_cast<float>(mips[0].n) * static_cast<float>(mips[0].n));
    for (int i = 0; i < samples; ++i)
    {
        std::uint32_t r = static_cast<std::uint32_t>(i);
        r = (r << 16) | (r >> 16); r = ((r & 0x55555555u) << 1) | ((r & 0xAAAAAAAAu) >> 1); r = ((r & 0x33333333u) << 2) | ((r & 0xCCCCCCCCu) >> 2); r = ((r & 0x0F0F0F0Fu) << 4) | ((r & 0xF0F0F0F0u) >> 4); r = ((r & 0x00FF00FFu) << 8) | ((r & 0xFF00FF00u) >> 8);
        const float u = (static_cast<float>(i) + 0.5f) / static_cast<float>(samples), v = static_cast<float>(r) * 2.3283064365386963e-10f, a2 = alpha * alpha;
        const float c = std::sqrt((1 - u) / (1 + (a2 - 1) * u)), s = std::sqrt(std::max(0.f, 1 - c * c)), phi = 2 * kPi * v;
        const V3 h{s * std::cos(phi), s * std::sin(phi), c}, l{2 * c * h.x, 2 * c * h.y, 2 * c * c - 1};
        if (l.z <= 0) continue;
        const float d = c * c * (a2 - 1) + 1, pdf = a2 / (kPi * d * d) / 4;
        const float lod = std::clamp(0.5f * std::log2(1 / (static_cast<float>(samples) * std::max(pdf, 1e-9f)) / texel) + 1, 0.f, static_cast<float>(mips.size() - 1));
        const auto m = static_cast<std::size_t>(lod + 0.5f);
        sum += mips[m].look(t * l.x + b * l.y + n * l.z) * l.z;
        weight += l.z;
    }
    return weight > 0 ? sum * (1 / weight) : V3{};
}
void finish(Sky& s, Cube base)
{
    std::vector<Cube> mips;
    mips.push_back(std::move(base));
    while (mips.back().n > 1) mips.push_back(half(mips.back()));
    // the light from all sides, as 9 numbers per colour; ready to multiply with the surface's colour
    float sh[9][3] = {}, area = 0;
    Cube& c = mips[mips[0].n > 64 ? static_cast<std::size_t>(std::log2(mips[0].n / 64)) : 0];
    for (int f = 0; f < 6; ++f)
        for (int y = 0; y < c.n; ++y)
            for (int x = 0; x < c.n; ++x)
            {
                const float u = (static_cast<float>(x) + 0.5f) / static_cast<float>(c.n) * 2 - 1, v = (static_cast<float>(y) + 0.5f) / static_cast<float>(c.n) * 2 - 1;
                const float w = std::pow(1 + u * u + v * v, -1.5f);
                const V3 d = cubeDir(f, u, v);
                const float b[9] = {1, d.y, d.z, d.x, d.y * d.x, d.y * d.z, 3 * d.z * d.z - 1, d.z * d.x, d.x * d.x - d.y * d.y};
                for (int i = 0; i < 9; ++i) for (int k = 0; k < 3; ++k) sh[i][k] += c.at(f, x, y)[k] * b[i] * w;
                area += w;
            }
    const float y0 = 0.282095f, y1 = 0.488603f, y2 = 1.092548f, y3 = 0.315392f, y4 = 0.546274f;
    const float k[9] = {y0 * y0, y1 * y1 * 2 / 3, y1 * y1 * 2 / 3, y1 * y1 * 2 / 3, y2 * y2 / 4, y2 * y2 / 4, y3 * y3 / 4, y2 * y2 / 4, y4 * y4 / 4};
    for (int i = 0; i < 9; ++i) for (int q = 0; q < 3; ++q) s.sh[i][q] = sh[i][q] * k[i] * 4 * kPi / area;
    s.level.assign(kLevels, {});
    for (int l = 0; l < kLevels; ++l)
    {
        const float lod = static_cast<float>(l) / (kLevels - 1), p = 1 - std::sqrt(1 - std::min(lod, 1.f));   // Filament's roughness of each level
        Cube o;
        o.size(kMirror >> l);
        if (l == 0) fill(o, [&](V3 d) { return mips[0].n > kMirror ? mips[1].look(d) : mips[0].look(d); });
        else fill(o, [&](V3 d) { return rough(mips, d, p * p, l == 1 ? 48 : 96); });
        s.level[static_cast<std::size_t>(l)] = std::move(o.px);
    }
    s.size = kMirror;
    s.levels = kLevels;
    s.bigSize = mips[0].n;
    s.big = std::move(mips[0].px);
    ++s.version;
}
}  // namespace

void skyFromColors(Sky& s, V3 top, V3 horizon, V3 ground)
{
    Cube c;
    c.size(64);
    fill(c, [&](V3 d) {
        const float h = d.y;
        if (h >= 0) return lerp(horizon, top, 1 - std::pow(1 - h, 3.f));
        return lerp(horizon, ground, std::min(1.f, std::pow(-h * 6, 0.5f)));
    });
    finish(s, std::move(c));
}
bool skyFromPicture(Sky& s, const std::uint8_t* data, std::size_t size)
{
    int w = 0, h = 0;
    float* f = size < 0x7fffffff ? loadHdr(data, static_cast<int>(size), &w, &h) : nullptr;
    if (!f || w < 2 || h < 2) { std::free(f); return false; }
    Cube c;
    int n = 64;
    while (n < w / 4 && n < 512) n *= 2;
    c.size(n);
    const float step = static_cast<float>(w) / 4 / static_cast<float>(n);   // source pixels per pixel
    const int k = std::clamp(static_cast<int>(step + 0.5f), 1, 8);
    const auto px = [&](float u, float v) {
        const float x = u * static_cast<float>(w) - 0.5f, y = std::clamp(v * static_cast<float>(h) - 0.5f, 0.f, static_cast<float>(h - 1));
        const int x0 = static_cast<int>(std::floor(x)), y0 = static_cast<int>(y), y1 = std::min(y0 + 1, h - 1);
        const float fx = x - static_cast<float>(x0), fy = y - static_cast<float>(y0);
        const auto g1 = [&](int i, int j) { const float* q = f + (static_cast<std::size_t>(j) * static_cast<std::size_t>(w) + static_cast<std::size_t>(((i % w) + w) % w)) * 3; return V3{std::min(q[0], 60000.f), std::min(q[1], 60000.f), std::min(q[2], 60000.f)}; };
        return lerp(lerp(g1(x0, y0), g1(x0 + 1, y0), fx), lerp(g1(x0, y1), g1(x0 + 1, y1), fx), fy);
    };
    for (int face = 0; face < 6; ++face)
        for (int y = 0; y < n; ++y)
            for (int x = 0; x < n; ++x)
            {
                V3 sum;
                for (int j = 0; j < k; ++j)
                    for (int i = 0; i < k; ++i)
                    {
                        const V3 d = cubeDir(face, (static_cast<float>(x) + (static_cast<float>(i) + 0.5f) / static_cast<float>(k)) / static_cast<float>(n) * 2 - 1, (static_cast<float>(y) + (static_cast<float>(j) + 0.5f) / static_cast<float>(k)) / static_cast<float>(n) * 2 - 1);
                        // as Blender turns it
                        sum += px(0.5f + std::atan2(d.z, d.x) / (2 * kPi), 0.5f - std::asin(std::clamp(d.y, -1.f, 1.f)) / kPi);
                    }
                sum = sum * (1.f / static_cast<float>(k * k));
                float* o = c.at(face, x, y);
                o[0] = sum.x; o[1] = sum.y; o[2] = sum.z;
            }
    std::free(f);
    finish(s, std::move(c));
    return true;
}
// 64 pixels a side, for Render3DSky.Blur
std::vector<float> skyBlurred(const Sky& s, float blur)
{
    std::vector<Cube> mips(1);
    mips[0].n = s.bigSize;
    mips[0].px = s.big;
    while (mips.back().n > 1) mips.push_back(half(mips.back()));
    Cube o;
    o.size(64);
    fill(o, [&](V3 d) { return rough(mips, d, std::max(blur * blur, 0.01f), 64); });
    return std::move(o.px);
}
// The sky sharp on top (1024 x 512), below it 512 x 256 each: the 5 levels and the light from all sides. The first and the last
// column look the same way, so that no seam shows. A pixel is rgb * a * a * 64
void skyAtlas(const Sky& s, std::uint8_t* out)
{
    const auto part = [&](int x0, int y0, int w, int h, auto look) {
        for (int y = 0; y < h; ++y)
        {
            const float lat = kPi * (0.5f - (static_cast<float>(y) + 0.5f) / static_cast<float>(h)), cl = std::cos(lat), sl = std::sin(lat);
            for (int x = 0; x < w; ++x)
            {
                const float lon = 2 * kPi * (static_cast<float>(x) / static_cast<float>(w - 1) - 0.5f);
                const V3 c = vmax(look(V3{cl * std::cos(lon), sl, cl * std::sin(lon)}), {});
                const float m = std::clamp(std::max(c.x, std::max(c.y, c.z)), 1e-4f, 64.f), a = std::ceil(std::sqrt(m / 64) * 255) / 255, k = 255 / (a * a * 64);
                std::uint8_t* o = out + (static_cast<std::size_t>(y0 + y) * 1024 + static_cast<std::size_t>(x0 + x)) * 4;
                for (int i = 0; i < 3; ++i) o[i] = static_cast<std::uint8_t>(std::clamp(c[i] * k + 0.5f, 0.f, 255.f));
                o[3] = static_cast<std::uint8_t>(a * 255 + 0.5f);
            }
        }
    };
    Cube c;
    c.n = s.bigSize;
    c.px = s.big;
    part(0, 0, 1024, 512, [&](V3 d) { return c.look(d); });
    for (int l = 0; l < 5; ++l)
    {
        c.n = s.size >> l;
        c.px = s.level[static_cast<std::size_t>(l)];
        part((l & 1) * 512, 512 + l / 2 * 256, 512, 256, [&](V3 d) { return c.look(d); });
    }
    part(512, 1024, 512, 256, [&](V3 d) {
        const float b[9] = {1, d.y, d.z, d.x, d.y * d.x, d.y * d.z, 3 * d.z * d.z - 1, d.z * d.x, d.x * d.x - d.y * d.y};
        V3 o;
        for (int i = 0; i < 9; ++i) o += V3{s.sh[i][0], s.sh[i][1], s.sh[i][2]} * b[i];
        return o;
    });
}
}  // namespace r3
