// Models from files, pictures, and meshes made here.
#include "r3_core.h"

#include <unordered_map>

#define STB_IMAGE_IMPLEMENTATION
#define STB_IMAGE_STATIC
#define STBI_NO_STDIO
#define STBI_ONLY_PNG
#define STBI_ONLY_JPEG
#define STBI_ONLY_HDR
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-function"
#endif
#include "stb_image.h"
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

namespace r3
{
float* loadHdr(const std::uint8_t* d, int size, int* w, int* h)   // r g b in linear light; free with std::free
{
    int c = 0;
    if (stbi_is_hdr_from_memory(d, size)) return stbi_loadf_from_memory(d, size, w, h, &c, 3);
    stbi_uc* p = stbi_load_from_memory(d, size, w, h, &c, 3);
    if (!p) return nullptr;
    const std::size_t n = static_cast<std::size_t>(*w) * static_cast<std::size_t>(*h) * 3;
    auto* f = static_cast<float*>(std::malloc(n * 4));
    if (f) for (std::size_t i = 0; i < n; ++i) f[i] = toLinear(p[i] / 255.f);
    stbi_image_free(p);
    return f;
}
std::shared_ptr<Texture> decodePicture(const std::uint8_t* data, std::size_t size)
{
    int w = 0, h = 0, c = 0;
    if (!size || size > 0x7fffffff) return nullptr;
    stbi_uc* p = stbi_load_from_memory(data, static_cast<int>(size), &w, &h, &c, 4);
    if (!p) return nullptr;
    auto t = std::make_shared<Texture>();
    t->kind = P::Kind::Texture_;
    t->w = w; t->h = h;
    t->px.assign(p, p + static_cast<std::size_t>(w) * static_cast<std::size_t>(h) * 4);
    stbi_image_free(p);
    if (c == 2 || c == 4) for (std::size_t i = 3; i < t->px.size(); i += 4) if (t->px[i] < 250) { t->alpha = true; break; }
    return t;
}

namespace
{
void makeNormals(Part& p)
{
    p.nrm.assign(p.pos.size(), 0.f);
    for (std::size_t i = 0; i + 2 < p.idx.size(); i += 3)
    {
        const auto at = [&](std::size_t k) { const float* v = &p.pos[p.idx[i + k] * 3]; return V3{v[0], v[1], v[2]}; };
        const V3 n = cross(at(1) - at(0), at(2) - at(0));   // the bigger triangle counts more
        for (std::size_t k = 0; k < 3; ++k) for (int c = 0; c < 3; ++c) p.nrm[p.idx[i + k] * 3 + static_cast<std::size_t>(c)] += n[c];
    }
    for (std::size_t v = 0; v < p.nrm.size(); v += 3) { const V3 n = normal(V3{p.nrm[v], p.nrm[v + 1], p.nrm[v + 2]}); p.nrm[v] = n.x; p.nrm[v + 1] = n.y; p.nrm[v + 2] = n.z; }
}
void makeTangents(Part& p)
{
    const auto n = static_cast<std::size_t>(p.vertices());
    std::vector<V3> s(n), t(n);
    for (std::size_t i = 0; i + 2 < p.idx.size(); i += 3)
    {
        const std::uint32_t* k = &p.idx[i];
        const auto pos = [&](int c) { const float* v = &p.pos[k[c] * 3]; return V3{v[0], v[1], v[2]}; };
        const V3 a = pos(1) - pos(0), b = pos(2) - pos(0);
        const float* u0 = &p.uv0[k[0] * 2]; const float* u1 = &p.uv0[k[1] * 2]; const float* u2 = &p.uv0[k[2] * 2];
        const float x1 = u1[0] - u0[0], x2 = u2[0] - u0[0], y1 = u1[1] - u0[1], y2 = u2[1] - u0[1], d = x1 * y2 - x2 * y1;
        if (std::fabs(d) < 1e-14f) continue;
        const V3 sd = (a * y2 - b * y1) * (1 / d), td = (b * x1 - a * x2) * (1 / d);
        for (int c = 0; c < 3; ++c) { s[k[c]] += normal(sd, {}) * length(cross(a, b)); t[k[c]] += normal(td, {}) * length(cross(a, b)); }
    }
    p.tan.resize(n * 4);
    for (std::size_t v = 0; v < n; ++v)
    {
        const V3 nn{p.nrm[v * 3], p.nrm[v * 3 + 1], p.nrm[v * 3 + 2]};
        const V3 g0 = std::fabs(nn.x) < 0.9f ? cross(nn, V3{1, 0, 0}) : cross(nn, V3{0, 1, 0});
        const V3 g = normal(s[v] - nn * dot(nn, s[v]), normal(g0));
        // glTF: v goes down the picture, the bitangent is cross(n, t) * w
        p.tan[v * 4] = g.x; p.tan[v * 4 + 1] = g.y; p.tan[v * 4 + 2] = g.z; p.tan[v * 4 + 3] = dot(cross(nn, g), t[v]) < 0 ? -1.f : 1.f;
    }
}
}  // namespace

void finishPart(Part& p, bool tangents)
{
    p.box = Box();
    for (std::size_t v = 0; v + 2 < p.pos.size(); v += 3) p.box.add(V3{p.pos[v], p.pos[v + 1], p.pos[v + 2]});
    if (p.nrm.size() != p.pos.size()) makeNormals(p);
    if (tangents && !p.uv0.empty() && p.tan.empty()) makeTangents(p);
    p.bvh.clear();
}

namespace
{
// The importer gives three corners per triangle: the same ones become one again
void weld(const gltfx::Primitive& in, Part& p)
{
    const auto n = static_cast<std::size_t>(in.vertex_count);
    struct Src { const float* f; int n; };
    std::vector<Src> src;
    const auto use = [&](const std::vector<float>& v, int k) { if (v.size() >= n * static_cast<std::size_t>(k) && n) src.push_back({v.data(), k}); };
    use(in.pos, 3); use(in.nrm, 3); use(in.tan, 4); use(in.uv0, 2); use(in.uv1, 2); use(in.col, 4); use(in.weights, 4);
    for (const auto& t : in.targets) { use(t.pos, 3); use(t.nrm, 3); }
    std::unordered_multimap<std::uint64_t, std::uint32_t> seen;
    seen.reserve(n);
    std::vector<std::uint32_t> first;   // corner of each new vertex
    p.idx.resize(n);
    for (std::size_t v = 0; v < n; ++v)
    {
        std::uint64_t h = 1469598103934665603ull;
        for (const Src& s : src)
            for (int k = 0; k < s.n; ++k) { std::uint32_t b; std::memcpy(&b, s.f + v * static_cast<std::size_t>(s.n) + k, 4); h = (h ^ b) * 1099511628211ull; h ^= h >> 29; }
        std::uint32_t found = 0xffffffffu;
        const auto r = seen.equal_range(h);
        for (auto it = r.first; it != r.second && found == 0xffffffffu; ++it)
        {
            const std::size_t o = first[it->second];
            bool same = in.joints.empty() || !std::memcmp(&in.joints[o * 4], &in.joints[v * 4], 8);
            for (const Src& s : src) same = same && !std::memcmp(s.f + o * static_cast<std::size_t>(s.n), s.f + v * static_cast<std::size_t>(s.n), static_cast<std::size_t>(s.n) * 4);
            if (same) found = it->second;
        }
        if (found == 0xffffffffu) { found = static_cast<std::uint32_t>(first.size()); first.push_back(static_cast<std::uint32_t>(v)); seen.emplace(h, found); }
        p.idx[v] = found;
    }
    const auto take = [&](const std::vector<float>& a, std::vector<float>& b, std::size_t k) {
        if (a.size() < n * k) return;
        b.resize(first.size() * k);
        for (std::size_t i = 0; i < first.size(); ++i) std::memcpy(&b[i * k], &a[first[i] * k], k * 4);
    };
    take(in.pos, p.pos, 3); take(in.nrm, p.nrm, 3); take(in.tan, p.tan, 4); take(in.uv0, p.uv0, 2); take(in.uv1, p.uv1, 2); take(in.weights, p.weights, 4);
    if (!in.joints.empty()) { p.joints.resize(first.size() * 4); for (std::size_t i = 0; i < first.size(); ++i) std::memcpy(&p.joints[i * 4], &in.joints[first[i] * 4], 8); }
    if (!in.col.empty())
    {
        p.col.resize(first.size());
        for (std::size_t i = 0; i < first.size(); ++i)
        {
            std::uint32_t c = 0;
            for (int k = 0; k < 4; ++k) c |= static_cast<std::uint32_t>(std::clamp(in.col[first[i] * 4 + static_cast<std::size_t>(k)], 0.f, 1.f) * 255 + 0.5f) << (k * 8);
            p.col[i] = c;
        }
    }
    p.targets.resize(in.targets.size());
    for (std::size_t t = 0; t < in.targets.size(); ++t)
    {
        take(in.targets[t].pos, p.targets[t].pos, 3); take(in.targets[t].nrm, p.targets[t].nrm, 3);
        p.targets[t].pos.resize(p.pos.size());
        p.targets[t].nrm.resize(p.pos.size());
    }
    p.material = in.material;
    std::size_t joints = 0;
    for (std::uint16_t j : p.joints) joints = std::max<std::size_t>(joints, j + 1u);
    p.jointBoxes.resize(joints);
    for (std::size_t i = 0; i < p.joints.size(); ++i) if (p.weights[i] > 0.01f) { const float* v = &p.pos[i / 4 * 3]; p.jointBoxes[p.joints[i]].add(V3{v[0], v[1], v[2]}); }
}
std::string lower(std::string s) { for (char& c : s) if (c >= 'A' && c <= 'Z') c = static_cast<char>(c + 32); return s; }
}  // namespace

std::vector<std::uint8_t> readFile(const std::string& path)
{
    if (!g.files.read || path.empty()) return {};
    std::vector<std::uint8_t> d = g.files.read(path);
#if defined(__ANDROID__)
    if (d.empty() && path[0] != '/') d = g.files.read(lower(path));   // the app's own files, by their name alone
#endif
    for (const std::string& dir : {g.files.save, g.files.work})
    {
        if (!d.empty() || dir.empty()) continue;
        d = g.files.read(dir + path);
        if (d.empty()) d = g.files.read(dir + lower(path));   // Linux and phones: GameMaker writes included files in lower case
    }
    return d;
}

std::shared_ptr<Model> loadModelData(const std::string& path, const std::uint8_t* data, std::size_t size, std::string& error)
{
    auto m = std::make_shared<Model>();
    m->kind = P::Kind::Model_;
    gltfx::FileReader reader;
    reader.read = [](void*, const std::string& p, std::vector<std::uint8_t>& out) { out = readFile(p); return !out.empty(); };
    gltfx::Model& d = m->data;
    if (gltfx::import_gltf(path, data, size, reader, 0, d, error) != gltfx::kOk) return nullptr;
    gltfx::finalize(d, gltfx::kAxesGltf, 0);
    if (d.has_bounds) { m->box.add(V3{d.bmin[0], d.bmin[1], d.bmin[2]}); m->box.add(V3{d.bmax[0], d.bmax[1], d.bmax[2]}); }

    std::vector<std::shared_ptr<Texture>> pictures(d.images.size());
    for (std::size_t i = 0; i < d.images.size(); ++i)
    {
        pictures[i] = decodePicture(d.images[i].data.data(), d.images[i].data.size());
        d.images[i].data = {};
    }
    for (const auto& t : d.textures)
    {
        std::shared_ptr<Texture> x = t.image >= 0 ? pictures[static_cast<std::size_t>(t.image)] : nullptr;
        if (x)
        {
            const bool repeats = t.wrap_s != 33071, smooth = t.mag_filter != 9728;
            if (x.use_count() > 2 && (x->repeats != repeats || x->smooth != smooth)) { auto c = std::make_shared<Texture>(*x); x = c; }
            x->repeats = repeats; x->smooth = smooth;
        }
        m->textures.push_back(x);
    }
    namespace M = P::MaterialParam;
    for (const auto& f : d.materials)
    {
        const bool glass = f.transmission > 0.01f;
        auto x = std::make_shared<Material>(f.unlit ? P::Material::Unlit_ : glass ? P::Material::Glass_ : P::Material::Lit_);
        x->kind = P::Kind::Material_;
        x->name = f.name;
        std::copy(f.base_color, f.base_color + 3, x->color[0]);
        std::copy(f.emissive, f.emissive + 3, x->color[1]);
        std::copy(f.attenuation, f.attenuation + 3, x->color[3]);
        float* p = x->p;
        p[M::Alpha_] = f.base_color[3]; p[M::AlphaMode_] = static_cast<float>(f.alpha_mode); p[M::AlphaCutoff_] = f.alpha_cutoff; p[M::DoubleSided_] = f.double_sided ? 1.f : 0.f;
        p[M::Metal_] = f.metallic; p[M::Roughness_] = f.roughness; p[M::Specular_] = 0.5f * f.specular; p[M::GlowStrength_] = f.emissive_strength;
        p[M::ClearCoat_] = f.clearcoat; p[M::ClearCoatRoughness_] = f.clearcoat_roughness; p[M::Transmission_] = f.transmission; p[M::Ior_] = f.ior; p[M::Thickness_] = f.thickness;
        p[M::DepthWrite_] = f.alpha_mode == 2 ? 0.f : 1.f;
        const auto pic = [&](const gltfx::TexRef& r, int slot) { if (r.texture >= 0) x->tex[slot] = m->textures[static_cast<std::size_t>(r.texture)]; x->uvSet[slot] = r.texcoord; };
        pic(f.base_color_tex, P::Picture::Base_); pic(f.normal_tex, P::Picture::Normal_); pic(f.metallic_roughness_tex, P::Picture::MetalRoughness_);
        pic(f.occlusion_tex, P::Picture::Occlusion_); pic(f.emissive_tex, P::Picture::Glow_);
        p[M::NormalStrength_] = f.normal_tex.scale; p[M::Occlusion_] = f.occlusion_tex.scale;
        for (const auto* r : {&f.base_color_tex, &f.normal_tex, &f.metallic_roughness_tex, &f.emissive_tex, &f.occlusion_tex})
            if (r->texture >= 0 && r->has_transform) { p[M::TileX_] = r->tscale[0]; p[M::TileY_] = r->tscale[1]; p[M::OffsetX_] = r->offset[0]; p[M::OffsetY_] = r->offset[1]; break; }
        m->materials.push_back(x);
    }
    for (auto& f : d.meshes)
    {
        auto x = std::make_shared<Mesh>();
        x->kind = P::Kind::Mesh_;
        x->morphNames = f.target_names;
        x->morphRest = f.weights;
        for (auto& pr : f.prims)
        {
            if (!pr.vertex_count) continue;
            x->parts.emplace_back();
            Part& p = x->parts.back();
            weld(pr, p);
            finishPart(p, true);
            x->box.add(p.box);
            m->vertices += p.vertices();
            m->triangles += static_cast<int>(p.idx.size() / 3);
            pr = gltfx::Primitive();
        }
        m->meshes.push_back(x);
    }
    return m;
}
void registerModel(const std::shared_ptr<Model>& m)
{
    handleNew(m);
    for (auto& x : m->meshes) handleNew(x);
    for (auto& x : m->materials) handleNew(x);
    for (auto& x : m->textures) if (x && !x->handle) handleNew(x);
}

// ---------------------------------------------------------------------------------------------------------------- made here
namespace
{
struct Maker
{
    Part p;
    std::uint32_t v(V3 a, V3 n, float u, float w)
    {
        const auto i = static_cast<std::uint32_t>(p.pos.size() / 3);
        p.pos.insert(p.pos.end(), {a.x, a.y, a.z}); p.nrm.insert(p.nrm.end(), {n.x, n.y, n.z}); p.uv0.insert(p.uv0.end(), {u, w});
        return i;
    }
    // turned so that its front is where the normals look
    void tri(std::uint32_t a, std::uint32_t b, std::uint32_t c)
    {
        const auto at = [&](std::uint32_t i) { return V3{p.pos[i * 3], p.pos[i * 3 + 1], p.pos[i * 3 + 2]}; };
        const auto nn = [&](std::uint32_t i) { return V3{p.nrm[i * 3], p.nrm[i * 3 + 1], p.nrm[i * 3 + 2]}; };
        const V3 f = cross(at(b) - at(a), at(c) - at(a));
        if (length(f) < 1e-12f) return;
        if (dot(f, nn(a) + nn(b) + nn(c)) < 0) std::swap(b, c);
        p.idx.insert(p.idx.end(), {a, b, c});
    }
    void quad(std::uint32_t a, std::uint32_t b, std::uint32_t c, std::uint32_t d) { tri(a, b, c); tri(b, d, c); }
    std::shared_ptr<Mesh> done()
    {
        auto m = std::make_shared<Mesh>();
        m->kind = P::Kind::Mesh_;
        finishPart(p, true);
        m->box = p.box;
        m->parts.push_back(std::move(p));
        return m;
    }
};
// a line of (radius, height, normal) turned round y
std::shared_ptr<Mesh> lathe(const std::vector<float>& r, const std::vector<float>& y, const std::vector<V3>& n, const std::vector<float>& t, int seg, Maker k = Maker())
{
    const auto base = static_cast<std::uint32_t>(k.p.pos.size() / 3), cols = static_cast<std::uint32_t>(seg + 1);
    for (std::size_t i = 0; i < r.size(); ++i)
        for (int s = 0; s <= seg; ++s)
        {
            const float a = s % seg * 2 * kPi / static_cast<float>(seg), c = std::cos(a), z = std::sin(a);
            k.v({r[i] * c, y[i], r[i] * z}, normal(V3{n[i].x * c, n[i].y, n[i].x * z}), static_cast<float>(s) / static_cast<float>(seg), t[i]);
        }
    for (std::uint32_t i = 0; i + 1 < r.size(); ++i)
        for (std::uint32_t s = 0; s + 1 < cols; ++s) k.quad(base + i * cols + s, base + i * cols + s + 1, base + (i + 1) * cols + s, base + (i + 1) * cols + s + 1);
    return k.done();
}
}  // namespace

std::shared_ptr<Mesh> makeBox(V3 size)
{
    Maker k;
    const V3 h = size * 0.5f;
    for (int f = 0; f < 6; ++f)
    {
        const int a = f / 2, b = (a + 1) % 3, c = (a + 2) % 3;
        V3 n, u, w;
        n[a] = f & 1 ? -1.f : 1.f;
        // pictures stand upright on the sides
        const int up = a == 1 ? 2 : 1, side = up == b ? c : b;
        w[up] = 1; u[side] = 1;
        std::uint32_t i[4];
        for (int q = 0; q < 4; ++q)
        {
            const float su = q & 1 ? 1.f : -1.f, sw = q & 2 ? 1.f : -1.f;
            const bool flip = dot(cross(u, w), n) < 0;
            i[q] = k.v((n + u * su + w * sw) * h, n, (flip ? -su : su) * 0.5f + 0.5f, 0.5f - sw * 0.5f);
        }
        k.quad(i[0], i[1], i[2], i[3]);
    }
    return k.done();
}
std::shared_ptr<Mesh> makeSphere(float r, int seg)
{
    std::vector<float> rr, y, t;
    std::vector<V3> n;
    const int rows = std::max(seg / 2, 2);
    for (int i = 0; i <= rows; ++i)
    {
        const float a = kPi * static_cast<float>(i) / static_cast<float>(rows), s = i == 0 || i == rows ? 0 : std::sin(a), c = std::cos(a);
        rr.push_back(r * s); y.push_back(r * c); n.push_back({s, c, 0}); t.push_back(static_cast<float>(i) / static_cast<float>(rows));
    }
    return lathe(rr, y, n, t, seg);
}
std::shared_ptr<Mesh> makePlane(float sx, float sz, float ru, float rv, int parts)
{
    Maker k;
    for (int j = 0; j <= parts; ++j)
        for (int i = 0; i <= parts; ++i)
        {
            const float u = static_cast<float>(i) / static_cast<float>(parts), v = static_cast<float>(j) / static_cast<float>(parts);
            k.v({(u - 0.5f) * sx, 0, (v - 0.5f) * sz}, {0, 1, 0}, u * ru, v * rv);
        }
    const auto n = static_cast<std::uint32_t>(parts + 1);
    for (std::uint32_t j = 0; j + 1 < n; ++j) for (std::uint32_t i = 0; i + 1 < n; ++i) k.quad(j * n + i, j * n + i + 1, (j + 1) * n + i, (j + 1) * n + i + 1);
    return k.done();
}
std::shared_ptr<Mesh> makeCylinder(float r0, float r1, float h, int seg)
{
    Maker k;
    for (int e = 0; e < 2; ++e)
    {
        const float r = e ? r1 : r0, y = e ? h / 2 : -h / 2;
        if (r <= 0) continue;
        const V3 n{0, e ? 1.f : -1.f, 0};
        const std::uint32_t mid = k.v({0, y, 0}, n, 0.5f, 0.5f);
        for (int s = 0; s < seg; ++s) { const float a = static_cast<float>(s) * 2 * kPi / static_cast<float>(seg); k.v({r * std::cos(a), y, r * std::sin(a)}, n, 0.5f + std::cos(a) / 2, 0.5f + std::sin(a) / 2); }
        for (int s = 0; s < seg; ++s) k.tri(mid, mid + 1 + static_cast<std::uint32_t>(s), mid + 1 + static_cast<std::uint32_t>((s + 1) % seg));
    }
    const V3 n = normal(V3{h, r0 - r1, 0});
    return lathe({r1, r0}, {h / 2, -h / 2}, {n, n}, {0, 1}, seg, std::move(k));
}
std::shared_ptr<Mesh> makeCapsule(float r, float h, int seg)
{
    std::vector<float> rr, y, t;
    std::vector<V3> n;
    const int rows = std::max(seg / 4, 2);
    const float mid = std::max(h / 2 - r, 0.f);
    for (int e = 0; e < 2; ++e)
        for (int i = 0; i <= rows; ++i)
        {
            const float a = kPi / 2 * (static_cast<float>(i) / static_cast<float>(rows) + static_cast<float>(e)), s = (e == 0 && i == 0) || (e == 1 && i == rows) ? 0 : std::sin(a), c = std::cos(a);
            rr.push_back(r * s); y.push_back(r * c + (e ? -mid : mid)); n.push_back({s, c, 0}); t.push_back(0.5f - y.back() / (2 * (mid + r)));
        }
    return lathe(rr, y, n, t, seg);
}
std::shared_ptr<Mesh> makeTorus(float r, float tube, int seg)
{
    Maker k;
    const int side = std::max(seg / 2, 6);
    for (int i = 0; i <= seg; ++i)
        for (int j = 0; j <= side; ++j)
        {
            const float a = static_cast<float>(i % seg) * 2 * kPi / static_cast<float>(seg), b = static_cast<float>(j % side) * 2 * kPi / static_cast<float>(side);
            const V3 out{std::cos(a), 0, std::sin(a)}, n = out * std::cos(b) + V3{0, std::sin(b), 0};
            k.v(out * r + n * tube, n, static_cast<float>(i) / static_cast<float>(seg), static_cast<float>(j) / static_cast<float>(side));
        }
    const auto c = static_cast<std::uint32_t>(side + 1);
    for (std::uint32_t i = 0; i < static_cast<std::uint32_t>(seg); ++i) for (std::uint32_t j = 0; j + 1 < c; ++j) k.quad(i * c + j, i * c + j + 1, (i + 1) * c + j, (i + 1) * c + j + 1);
    return k.done();
}

int vertexBytes(int f)
{
    namespace X = P::Vertex;
    return (f & X::Position_ ? 12 : 0) + (f & X::Normal_ ? 12 : 0) + (f & X::Color_ ? 4 : 0) + (f & X::Texcoord_ ? 8 : 0) + (f & X::Tangent_ ? 16 : 0) + (f & X::Texcoord2_ ? 8 : 0);
}
// count vertices in GameMaker's axes; idx nullptr: one after the other (or as before, for new corners)
int meshFromVertices(Mesh& m, const std::uint8_t* v, int count, int format, const std::uint8_t* idx, int indexCount, int indexType)
{
    namespace X = P::Vertex;
    const bool again = !m.parts.empty();
    if (!again) m.parts.emplace_back();
    Part& p = m.parts[0];
    const auto n = static_cast<std::size_t>(count);
    p.pos.resize(n * 3);
    p.nrm.clear(); p.tan.clear();
    if (format & X::Normal_) p.nrm.resize(n * 3);
    if (format & X::Color_) p.col.resize(n);
    if (format & X::Texcoord_) p.uv0.resize(n * 2);
    if (format & X::Tangent_) p.tan.resize(n * 4);
    if (format & X::Texcoord2_) p.uv1.resize(n * 2);
    const std::uint8_t* at = v;
    const auto f = [&](int k, float* out) { std::memcpy(out, at, static_cast<std::size_t>(k) * 4); at += k * 4; for (int i = 0; i < k; ++i) if (!std::isfinite(out[i])) out[i] = 0; };
    for (std::size_t i = 0; i < n; ++i)
    {
        float t[4];
        f(3, t); p.pos[i * 3] = t[0]; p.pos[i * 3 + 1] = t[2]; p.pos[i * 3 + 2] = t[1];
        if (format & X::Normal_) { f(3, t); const V3 q = normal(V3{t[0], t[2], t[1]}); p.nrm[i * 3] = q.x; p.nrm[i * 3 + 1] = q.y; p.nrm[i * 3 + 2] = q.z; }
        if (format & X::Color_)
        {
            std::uint32_t c = static_cast<std::uint32_t>(at[3]) << 24;
            for (int k = 0; k < 3; ++k) c |= static_cast<std::uint32_t>(toLinear(at[k] / 255.f) * 255 + 0.5f) << (k * 8);
            p.col[i] = c;
            at += 4;
        }
        if (format & X::Texcoord_) f(2, &p.uv0[i * 2]);
        if (format & X::Tangent_) { f(4, t); p.tan[i * 4] = t[0]; p.tan[i * 4 + 1] = t[2]; p.tan[i * 4 + 2] = t[1]; p.tan[i * 4 + 3] = -t[3]; }
        if (format & X::Texcoord2_) f(2, &p.uv1[i * 2]);
    }
    if (!again)
    {
        const int total = idx ? indexCount : count;
        p.idx.resize(static_cast<std::size_t>(total / 3 * 3));
        for (std::size_t i = 0; i < p.idx.size(); ++i)
        {
            std::uint32_t k = static_cast<std::uint32_t>(i);
            if (idx && indexType == P::Index::U16_) { std::uint16_t s; std::memcpy(&s, idx + i * 2, 2); k = s; }
            else if (idx) std::memcpy(&k, idx + i * 4, 4);
            if (k >= n) return fail(P::Error::InvalidArgument_, "index " + std::to_string(i) + " is " + std::to_string(k) + ", there are " + std::to_string(count) + " corners");
            p.idx[i] = k;
        }
        for (std::size_t i = 0; i < p.idx.size(); i += 3) std::swap(p.idx[i + 1], p.idx[i + 2]);   // clockwise there, counter-clockwise here
    }
    finishPart(p, true);
    m.format = format;
    m.box = p.box;
    ++m.version;
    return 0;
}
}  // namespace r3
