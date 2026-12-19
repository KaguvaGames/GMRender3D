// The light path: GameMaker's shaders draw (scripts/GMRender3D_Light). Everything that would be slow in GML happens here:
// what is visible, in which order, which lights count, where the sun's shadow falls, skinning and morphing. The script gets it
// as blocks of numbers that go into shader uniforms as they are.
#include "r3_web.h"
#include "r3_core.h"
#include "GMRender3DInternal_native.h"

namespace r3
{
namespace
{
constexpr int kLamps = 8, kJoints = 60, kCopies = 60;   // as in source/shaders
constexpr int kHead = 68;                              // vec4s of the frame's head: the numbers are in source/shaders/frame.glsl
enum How { Copies = 0, Skinned = 1, Posed = 2 };       // how a call places its vertices
struct LMesh { Mesh* of; std::vector<int> ids; };
struct PartRef { Mesh* mesh = nullptr; int part = 0; std::vector<int> joints; bool counted = false; };
struct Call { float depth; int draw, part, material; Node* node; bool cull; };

struct LightBackend : Backend
{
    std::vector<PartRef> parts{1};
    std::vector<Material*> materials{nullptr};
    std::vector<Texture*> textures{nullptr};
    std::vector<double> gone;             // ids the script can forget: whole: parts, .25: materials, .5: textures
    std::vector<std::uint8_t> blob;

    std::string card() override { return "GameMaker's shaders"; }
    int idOf(Material& m)
    {
        if (!m.gpu) { materials.push_back(&m); m.gpu = reinterpret_cast<void*>(materials.size() - 1); }
        return static_cast<int>(reinterpret_cast<std::intptr_t>(m.gpu));
    }
    int idOf(Texture& t)
    {
        if (!t.gpu) { textures.push_back(&t); t.gpu = reinterpret_cast<void*>(textures.size() - 1); }
        return static_cast<int>(reinterpret_cast<std::intptr_t>(t.gpu));
    }
    LMesh& use(Mesh& m)
    {
        if (!m.gpu)
        {
            auto* l = new LMesh{&m, {}};
            for (std::size_t k = 0; k < m.parts.size(); ++k) { l->ids.push_back(static_cast<int>(parts.size())); PartRef r; r.mesh = &m; r.part = static_cast<int>(k); parts.push_back(r); }
            m.gpu = l;
        }
        return *static_cast<LMesh*>(m.gpu);
    }
    void meshGone(void* p) override { auto* l = static_cast<LMesh*>(p); for (int i : l->ids) { parts[static_cast<std::size_t>(i)] = PartRef(); gone.push_back(i); } delete l; }
    void materialGone(void* p) override { const auto i = reinterpret_cast<std::size_t>(p); materials[i] = nullptr; gone.push_back(static_cast<double>(i) + 0.25); }
    void textureGone(void* p) override { const auto i = reinterpret_cast<std::size_t>(p); textures[i] = nullptr; gone.push_back(static_cast<double>(i) + 0.5); }
    void sceneNew(Scene&) override {}
    void sceneGone(Scene&) override {}
    void nodeNew(Node&) override {}
    void nodeGone(Node&) override {}
    void nodeMoved(Node&) override {}
    void nodeBones(Node&) override {}
    void nodeMorph(Node&) override {}
    void nodeMaterial(Node&, int) override {}
    void lightChanged(Node&) override {}
    int viewNew(View&) override { return 0; }
    void viewGone(View&) override {}
    int blit(View&) override { return fail(P::Error::NotSupported_, "the light path draws in GML"); }
    void prepare(std::function<void()> done) override { done(); }
    void tick() override {}

    const PartRef& ref(int id) const { return parts[static_cast<std::size_t>(id)]; }
    const Part& partOf(int id) const { const PartRef& r = ref(id); return r.mesh->parts[static_cast<std::size_t>(r.part)]; }
    // the bones a part really uses, when they fit into a shader
    const std::vector<int>& jointsOf(int id)
    {
        PartRef& r = parts[static_cast<std::size_t>(id)];
        if (r.counted) return r.joints;
        r.counted = true;
        const Part& p = partOf(id);
        std::vector<char> seen;
        for (std::size_t i = 0; i < p.joints.size(); ++i)
            if (p.weights[i] > 0) { if (p.joints[i] >= seen.size()) seen.resize(p.joints[i] + 1u, 0); seen[p.joints[i]] = 1; }
        for (std::size_t j = 0; j < seen.size(); ++j) if (seen[j]) r.joints.push_back(static_cast<int>(j));
        if (static_cast<int>(r.joints.size()) > kJoints) r.joints.clear();   // too many: the processor does it
        return r.joints;
    }
    static int capacity(const Part& p) { return p.idx.empty() ? 1 : std::clamp(static_cast<int>(40000 / p.idx.size()), 1, kCopies); }
    template <class T> std::size_t put(const T* d, std::size_t n)
    {
        const std::size_t at = blob.size();
        blob.resize(at + n * sizeof(T));
        if (n) std::memcpy(&blob[at], d, n * sizeof(T));
        return at;
    }
    std::size_t putRows(const M4& m)
    {
        float o[12];
        for (int r = 0; r < 3; ++r) for (int c = 0; c < 4; ++c) o[r * 4 + c] = m.m[c * 4 + r];
        return put(o, 12);
    }
    // also changes when one of its pictures gets new pixels
    static double versionOf(const Material& m)
    {
        double v = 0;
        for (const auto& x : m.tex) if (x) v += x->version;
        return m.version * 65536.0 + std::fmod(v, 65536.0);
    }
    // calls -> records of 9 f64: how, part, version, node, material (below 0: mirrored, culls the other way), where its matrices
    // are, how many of them, capacity, the material's version
    int write(std::vector<Call>& calls, std::vector<double>& out, bool sorted)
    {
        if (!sorted)
            std::sort(calls.begin(), calls.end(), [](const Call& a, const Call& b) {
                return a.material != b.material ? a.material < b.material : a.draw != b.draw ? a.draw < b.draw : a.part != b.part ? a.part < b.part : a.cull != b.cull ? a.cull : a.depth != b.depth ? a.depth < b.depth : a.node->handle < b.node->handle;
            });
        int n = 0;
        for (std::size_t i = 0; i < calls.size();)
        {
            const Call& c = calls[i];
            const Part& p = partOf(c.part);
            const int cap = c.draw == Copies ? capacity(p) : 1;
            std::size_t k = i + 1;
            const std::size_t at = blob.size();
            int count = 1;
            if (c.draw == Copies)
            {
                putRows(c.node->world);
                for (; k < calls.size() && count < cap && calls[k].draw == Copies && calls[k].part == c.part && calls[k].material == c.material && calls[k].cull == c.cull; ++k, ++count) putRows(calls[k].node->world);
            }
            else if (c.draw == Skinned)
            {
                const auto& j = jointsOf(c.part);
                count = static_cast<int>(j.size());
                for (int q : j) putRows(c.node->world * c.node->bones[static_cast<std::size_t>(q)]);
            }
            else putRows(c.node->world);
            const double rec[9] = {static_cast<double>(c.draw), static_cast<double>(c.part), static_cast<double>(ref(c.part).mesh->version), c.node->handle, c.cull ? static_cast<double>(c.material) : -static_cast<double>(c.material), static_cast<double>(at), static_cast<double>(count), static_cast<double>(cap), c.material ? versionOf(*materials[static_cast<std::size_t>(c.material)]) : 0.0};
            out.insert(out.end(), rec, rec + 9);
            g.stat[P::Stat::Triangles_] += static_cast<double>(p.idx.size() / 3) * (c.draw == Copies ? count : 1);
            ++n;
            i = k;
        }
        return n;
    }
    int how(const Node& n, int id)
    {
        const Part& p = partOf(id);
        bool shaped = false;
        if (!p.targets.empty()) for (float w : n.morph) shaped |= w != 0;
        if (shaped) return Posed;
        if (n.skin < 0 || p.joints.empty()) return Copies;
        return jointsOf(id).empty() ? Posed : Skinned;
    }
    void add(Node& n, float depth, std::vector<Call>& solid, std::vector<Call>& clear, bool& behind)
    {
        const LMesh& m = use(*n.mesh);
        const M4& w = n.world;
        const bool right = dot(cross(w.col(0), w.col(1)), w.col(2)) >= 0;   // below 0: mirrored by its scale
        for (std::size_t k = 0; k < m.ids.size(); ++k)
        {
            Material& mt = *n.mats[k];
            const bool bends = mt.type == P::Material::Glass_ || mt.type == P::Material::Water_;
            behind |= bends;
            (bends || mt.p[P::MaterialParam::AlphaMode_] >= 2 ? clear : solid).push_back({depth, how(n, m.ids[k]), m.ids[k], idOf(mt), &n, right});
        }
    }
    static float rangeOf(const Light& l, float candela) { return l.p[P::LightParam::Range_] > 0 ? l.p[P::LightParam::Range_] : std::clamp(std::sqrt(candela / 0.005f), 1.f, 500.f); }

    // the colour matrix of Render3DView.Temperature: from daylight (D65) to a warmer or colder white
    static void warmth(float k, float* r, float* gr, float* b)
    {
        static const float to[3][3] = {{0.390405f, 0.549941f, 0.00892632f}, {0.0708416f, 0.963172f, 0.00135775f}, {0.0231082f, 0.128021f, 0.936245f}};
        static const float back[3][3] = {{2.85847f, -1.62879f, -0.024891f}, {-0.210182f, 1.1582f, 0.000324281f}, {-0.041812f, -0.118169f, 1.06867f}};
        k = std::clamp(k, -1.f, 1.f);
        const float x = 0.31271f - k * (k < 0 ? 0.0214f : 0.066f), y = 2.87f * x - 3 * x * x - 0.27509507f, X = x / y, Z = (1 - x - y) / y;
        const float gain[3] = {0.949237f / (0.7328f * X + 0.4296f - 0.1624f * Z), 1.03542f / (-0.7036f * X + 1.6975f + 0.0061f * Z), 1.08728f / (0.003f * X + 0.0136f + 0.9834f * Z)};
        float* out[3] = {r, gr, b};
        for (int i = 0; i < 3; ++i) for (int j = 0; j < 3; ++j) { out[i][j] = 0; for (int q = 0; q < 3; ++q) out[i][j] += back[i][q] * gain[q] * to[q][j]; }
    }
    int render(View& v) override
    {
        namespace W = P::View;
        namespace L = P::LightParam;
        const float* p = v.p;
        const std::uint32_t mask = p[W::Mask_] < 0 ? 0xffffffffu : static_cast<std::uint32_t>(p[W::Mask_]);
        float h[kHead][4] = {};
        const auto set = [&](int i, V3 a, float w) { h[i][0] = a.x; h[i][1] = a.y; h[i][2] = a.z; h[i][3] = w; };
        const auto four = [&](int i, float a, float b, float c, float d) { h[i][0] = a; h[i][1] = b; h[i][2] = c; h[i][3] = d; };
        blob.assign(sizeof h, 0);
        g.stat[P::Stat::Triangles_] = g.stat[P::Stat::Drawn_] = 0;

        const M4 cam = v.camera(), in = inverse(cam);
        M4 prj;
        v.projection(prj.m);
        if (v.tall > 0) { prj.m[10] = -1 / (v.farD - v.nearD); prj.m[14] = -v.nearD / (v.farD - v.nearD); }   // depth from 0 to 1
        else { prj.m[10] = v.farD / (v.nearD - v.farD); prj.m[14] = v.farD * v.nearD / (v.nearD - v.farD); }
        const M4 vp = prj * in;
        const V3 eye = cam.col(3), fwd = -cam.col(2);
        const float th = v.tall > 0 ? v.tall / 2 : std::tan(rad(v.angle) / 2), tw = th * static_cast<float>(v.w) / static_cast<float>(v.h);
        std::memcpy(h[4], vp.m, 64);
        set(8, eye, 0);
        set(9, fwd, v.tall > 0 ? 1.f : 0.f);
        set(10, cam.col(0) * tw, tw);
        set(11, cam.col(1) * th, th);

        // what is in the picture
        float planes[6][4];
        for (int i = 0; i < 6; ++i)
            for (int c = 0; c < 4; ++c)
            {
                const float w = vp.m[c * 4 + 3], a = vp.m[c * 4 + i / 2];
                planes[i][c] = i == 4 ? a : i & 1 ? w - a : w + a;
            }
        struct Seen { Node* n; Box b; };
        std::vector<Seen> cast;
        std::vector<Call> solid, clear, shadow;
        Box casters;
        bool behind = false;
        Scene* s = v.scene;
        if (s)
            for (Node* n : s->draws)
            {
                if (!n->eVisible || !(n->eMask & mask)) continue;
                const Box b = n->box().moved(n->world);
                if (b.empty()) continue;
                if (n->eCast) { casters.add(b); cast.push_back({n, b}); }
                const V3 c = (b.lo + b.hi) * 0.5f, e = (b.hi - b.lo) * 0.5f;
                bool inside = true;
                for (int i = 0; i < 6 && inside; ++i)
                {
                    const float* q = planes[i];
                    inside = q[0] * c.x + q[1] * c.y + q[2] * c.z + q[3] + std::fabs(q[0]) * e.x + std::fabs(q[1]) * e.y + std::fabs(q[2]) * e.z > 0;
                }
                if (!inside) continue;
                ++g.stat[P::Stat::Drawn_];
                add(*n, dot(c - eye, fwd), solid, clear, behind);
            }

        // lights: the strongest sun, and the lamps that matter most from here
        const Node* sun = nullptr;
        std::vector<std::pair<float, const Node*>> lamps;
        if (s)
            for (const Node* n : s->lights)
            {
                if (!n->eVisible || !(n->eMask & mask) || n->light->p[L::Strength_] <= 0) continue;
                if (n->light->type == P::Light::Sun_) { if (!sun || n->light->p[L::Strength_] > sun->light->p[L::Strength_]) sun = n; continue; }
                const V3 d = n->world.col(3) - eye;
                lamps.push_back({n->light->p[L::Strength_] / std::max(1.f, dot(d, d)), n});
            }
        std::sort(lamps.begin(), lamps.end(), [](const auto& a, const auto& b) { return a.first != b.first ? a.first > b.first : a.second->handle < b.second->handle; });
        if (lamps.size() > kLamps) lamps.resize(kLamps);
        const bool shadows = p[W::Shadows_] > 0.5f && !cast.empty();
        const Node* shade = shadows && sun && sun->light->p[L::CastShadow_] > 0.5f ? sun : nullptr;
        if (shadows && !sun)   // without a sun the strongest spot gets the shadow
            for (auto& l : lamps)
                if (l.second->light->type == P::Light::Spot_ && l.second->light->p[L::CastShadow_] > 0.5f) { std::swap(l, lamps[0]); shade = lamps[0].second; break; }
        if (sun)
        {
            const Light& l = *sun->light;
            set(12, normal(sun->world.col(2), {0, 1, 0}), 1);
            set(13, V3{l.color[0], l.color[1], l.color[2]} * l.p[L::Strength_], 0);
        }
        for (std::size_t i = 0; i < lamps.size(); ++i)
        {
            const Light& l = *lamps[i].second->light;
            const float cd = l.p[L::Strength_] / (4 * kPi), range = rangeOf(l, cd);
            const int k = static_cast<int>(i);
            float scale = 0, offset = 1;
            if (l.type == P::Light::Spot_)
            {
                const float half = rad(l.p[L::Angle_]) / 2, outer = std::cos(half), inner = std::cos(half * (1 - l.p[L::Blend_]));
                scale = 1 / std::max(inner - outer, 1e-4f);
                offset = -outer * scale;
            }
            set(24 + k, lamps[i].second->world.col(3), 1 / (range * range));
            set(32 + k, V3{l.color[0], l.color[1], l.color[2]} * cd, scale);
            set(40 + k, normal(lamps[i].second->world.col(2)), offset);
        }
        int size = 0;
        if (shade)
        {
            const Light& l = *shade->light;
            size = std::clamp(static_cast<int>(l.p[L::ShadowSize_]), 256, 4096);
            const V3 z = normal(shade->world.col(2)), x = normal(cross(std::fabs(z.y) > 0.95f ? V3{0, 0, 1} : V3{0, 1, 0}, z)), y = cross(z, x);
            M4 lv, lp;
            lv.col(0, {x.x, y.x, z.x}); lv.col(1, {x.y, y.y, z.y}); lv.col(2, {x.z, y.z, z.z});
            float range, texel, soft, start;   // start: how far along z the light's side begins
            if (shade == sun)
            {
                V3 c = (casters.lo + casters.hi) * 0.5f;
                float r = length(casters.hi - casters.lo) / 2;
                if (l.p[L::ShadowDistance_] > 0)
                {
                    const float d = std::min(l.p[L::ShadowDistance_], v.farD), half = std::sqrt(tw * tw + th * th) * (v.tall > 0 ? 1 : d), q = std::sqrt(d * d / 4 + half * half);
                    if (q < r) { r = q; c = eye + fwd * (d / 2); }
                }
                r = std::max(r, 0.5f) * 1.01f;
                texel = 2 * r / static_cast<float>(size);   // moves by whole pixels only: edges don't crawl when the camera moves
                const float cx = std::floor(dot(c, x) / texel) * texel, cy = std::floor(dot(c, y) / texel) * texel;
                const V3 e = (casters.hi - casters.lo) * 0.5f, m = (casters.lo + casters.hi) * 0.5f;
                const float reach = std::fabs(z.x) * e.x + std::fabs(z.y) * e.y + std::fabs(z.z) * e.z + 0.1f;
                start = dot(m, z) + reach;
                range = 2 * reach;
                lv.col(3, {-cx, -cy, -start});
                lp.m[0] = lp.m[5] = 1 / r; lp.m[10] = -1 / range;
                soft = std::max(std::tan(rad(l.p[L::Radius_]) / 2), 0.001f) * 4 * range / (2 * r);
            }
            else
            {
                const float n = 0.05f, k = 1 / std::tan(rad(std::min(l.p[L::Angle_] + 2, 170.f)) / 2);
                const V3 e = shade->world.col(3);
                range = rangeOf(l, l.p[L::Strength_] / (4 * kPi));
                start = dot(e, z);
                float far = 0;   // only as deep as there is something: the depth gets finer
                for (int c = 0; c < 8; ++c) far = std::max(far, start - dot(V3{c & 1 ? casters.hi.x : casters.lo.x, c & 2 ? casters.hi.y : casters.lo.y, c & 4 ? casters.hi.z : casters.lo.z}, z));
                range = std::max(std::min(range, far * 1.01f), 0.2f);
                lv.col(3, {-dot(x, e), -dot(y, e), -start});
                lp.m[0] = lp.m[5] = k; lp.m[10] = range / (n - range); lp.m[11] = -1; lp.m[14] = range * n / (n - range); lp.m[15] = 0;
                texel = 4 / (k * static_cast<float>(size));
                soft = std::max(l.p[L::Radius_], 0.02f) * k / 2 / range;
            }
            const M4 lvp = lp * lv;
            std::memcpy(h[14], lvp.m, 64);
            set(18, z * (-1 / range), start / range);   // depth along the light, 0 to 1
            four(19, 1 / static_cast<float>(size), soft * p[W::ShadowSoftness_], (0.002f + texel * 0.75f + l.p[L::ShadowBias_]) / range, shade == sun ? 1.f : 2.f);
            four(20, p[W::ShadowKind_], texel * 1.2f, range, 0);
            for (const Seen& c : cast)
            {
                if (shade != sun && length((c.b.lo + c.b.hi) * 0.5f - shade->world.col(3)) - length(c.b.hi - c.b.lo) / 2 > range) continue;
                const LMesh& m = use(*c.n->mesh);
                for (std::size_t k = 0; k < m.ids.size(); ++k)
                {
                    Material& mt = *c.n->mats[k];
                    const float mode = mt.p[P::MaterialParam::AlphaMode_];
                    shadow.push_back({0, how(*c.n, m.ids[k]), m.ids[k], mode == 1 ? idOf(mt) : 0, c.n, true});
                }
            }
        }

        std::vector<double> rec;
        std::sort(clear.begin(), clear.end(), [](const Call& a, const Call& b) { return a.depth > b.depth; });
        const int ns = write(solid, rec, false), nc = write(clear, rec, true), nh = write(shadow, rec, false);
        while (blob.size() % 8) blob.push_back(0);
        const std::size_t calls = put(rec.data(), rec.size()), old = put(gone.data(), gone.size()), olds = gone.size();
        gone.clear();
        g.stat[P::Stat::DrawCalls_] = ns + nc + nh;

        const auto side = [&](int n) { return static_cast<float>(std::clamp(static_cast<int>(std::lround(static_cast<float>(n) * p[W::Scale_])), 1, 8192)); };
        const float w = side(v.w), hh = side(v.h);
        four(0, static_cast<float>(ns), static_cast<float>(nc), static_cast<float>(nh), static_cast<float>(calls));
        four(1, static_cast<float>(olds), static_cast<float>(old), s ? static_cast<float>(s->sky.version) : 0.f, behind ? 1.f : 0.f);
        four(2, static_cast<float>(size), s ? 1.f : 0.f, static_cast<float>(std::fmod(g.clock, 4096.0)), static_cast<float>(lamps.size()));
        four(3, w, hh, 1 / w, 1 / hh);
        // the picture's values
        const auto col = [&](int i, int c) { std::memcpy(h[i], v.color[c], 16); };
        if (s) four(48, s->p[P::Sky::Strength_], rad(s->p[P::Sky::Rotation_]), s->p[P::Sky::Visible_], s->p[P::Sky::Blur_]);
        col(49, P::ViewColor::Background_);
        four(50, p[W::FogDensity_], p[W::FogStart_], p[W::FogHeight_], p[W::FogFalloff_]);
        col(51, P::ViewColor::Fog_);
        four(52, p[W::FogSun_], std::exp2(p[W::Exposure_]), p[W::ToneCurve_], p[W::Contrast_]);
        four(53, p[W::Saturation_], p[W::Temperature_], p[W::Bloom_], p[W::BloomSize_]);
        four(54, p[W::Occlusion_], p[W::OcclusionRadius_], p[W::OcclusionQuality_], p[W::Refraction_]);
        four(55, p[W::FocusDistance_], p[W::FocusBlur_], p[W::Vignette_], p[W::Grain_]);
        four(56, p[W::Blur_], p[W::Outline_] * p[W::Scale_], p[W::SmoothEdges_], 0);
        col(57, P::ViewColor::Vignette_);
        col(58, P::ViewColor::Outline_);
        warmth(p[W::Temperature_], h[60], h[61], h[62]);
        std::memcpy(&blob[0], h, sizeof h);
        return 0;
    }

    // ---- the script asks for what it doesn't have yet. All of these return how many bytes they need, and write when there is room
    // copies 0 with a node: for the skinning shader. copies 1 with a node: its pose right now
    int mesh(int id, int copies, const Node* n, std::uint8_t* out, std::size_t room)
    {
        if (id < 1 || id >= static_cast<int>(parts.size()) || !ref(id).mesh) return fail(P::Error::InvalidHandle_, "no such part");
        if (partOf(id).even.size() != partOf(id).pos.size()) evenNormals(*ref(id).mesh);
        const Part& p = partOf(id);
        const bool skin = n && copies == 0, posed = n && copies != 0;
        copies = n ? 1 : std::clamp(copies, 1, kCopies);
        const std::size_t stride = skin ? 88 : 68, one = p.idx.size() * stride, need = one * static_cast<std::size_t>(copies);
        if (need > 0x7fffffff) return fail(P::Error::OutOfMemory_, "a part with too many triangles");
        if (need > room) return static_cast<int>(need);
        std::vector<float> pos, nrm, tan;
        if (posed) skinVertices(*n, p, pos, &nrm, &tan);
        const float* ps = posed ? pos.data() : p.pos.data();
        const float* nr = posed && !nrm.empty() ? nrm.data() : p.nrm.data();
        const float* tn = posed && !tan.empty() ? tan.data() : p.tan.size() / 4 == p.pos.size() / 3 ? p.tan.data() : nullptr;
        std::vector<int> slot;
        if (skin)
        {
            const auto& j = jointsOf(id);
            if (!j.empty()) slot.resize(static_cast<std::size_t>(j.back()) + 1, 0);
            for (std::size_t i = 0; i < j.size(); ++i) slot[static_cast<std::size_t>(j[i])] = static_cast<int>(i);
        }
        std::uint8_t* o = out;
        for (const std::uint32_t i : p.idx)
        {
            const std::uint32_t white = 0xffffffffu;
            const float none[2] = {};
            const float* uv = p.uv0.empty() ? none : &p.uv0[i * 2];
            const float* uv1 = p.uv1.empty() ? uv : &p.uv1[i * 2];
            float t[4] = {1, 0, 0, 1};
            if (tn) std::memcpy(t, tn + i * 4, 16);
            else { const V3 a{nr[i * 3], nr[i * 3 + 1], nr[i * 3 + 2]}, b = normal(cross(std::fabs(a.y) < 0.9f ? V3{0, 1, 0} : V3{1, 0, 0}, a)); t[0] = b.x; t[1] = b.y; t[2] = b.z; }
            // z: which copy. w: the mean normal for outlines, in 3 bytes, seen from this corner's own directions: it bends along with them
            const V3 N{p.nrm[i * 3], p.nrm[i * 3 + 1], p.nrm[i * 3 + 2]}, E{p.even[i * 3], p.even[i * 3 + 1], p.even[i * 3 + 2]};
            V3 T{t[0], t[1], t[2]};
            if (posed && p.tan.size() / 4 == p.pos.size() / 3) T = {p.tan[i * 4], p.tan[i * 4 + 1], p.tan[i * 4 + 2]};
            const auto byte = [](float f) { return std::floor(std::clamp(f, -1.f, 1.f) * 127.f + 127.5f); };
            const float more[4] = {uv1[0], uv1[1], 0, byte(dot(E, T)) * 65536.f + byte(dot(E, cross(N, T))) * 256.f + byte(dot(E, N))};
            std::memcpy(o, ps + i * 3, 12);
            std::memcpy(o + 12, nr + i * 3, 12);
            std::memcpy(o + 24, p.col.empty() ? &white : &p.col[i], 4);
            std::memcpy(o + 28, uv, 8);
            std::memcpy(o + 36, t, 16);
            std::memcpy(o + 52, more, 16);
            if (skin)
            {
                const std::uint16_t* j = &p.joints[i * 4];
                for (int k = 0; k < 4; ++k) o[68 + k] = static_cast<std::uint8_t>(j[k] < slot.size() ? slot[j[k]] : 0);
                std::memcpy(o + 72, &p.weights[i * 4], 16);
            }
            o += stride;
        }
        for (int c = 1; c < copies; ++c)
        {
            std::uint8_t* q = out + one * static_cast<std::size_t>(c);
            std::memcpy(q, out, one);
            const float k = static_cast<float>(c);
            for (std::size_t i = 0; i < p.idx.size(); ++i) std::memcpy(q + i * stride + 60, &k, 4);
        }
        return static_cast<int>(need);
    }
    // 12 vec4 for the shader (source/shaders/frame.glsl), 5 x (texture, version, repeats, smooth), then kind, alpha mode, double
    // sided, depth write, outline width, version
    int material(int id, std::uint8_t* out, std::size_t room)
    {
        constexpr int kFloats = 12 * 4 + 20 + 6;
        if (id < 1 || id >= static_cast<int>(materials.size()) || !materials[static_cast<std::size_t>(id)]) return fail(P::Error::InvalidHandle_, "no such material");
        if (room < kFloats * 4) return kFloats * 4;
        namespace M = P::MaterialParam;
        const Material& m = *materials[static_cast<std::size_t>(id)];
        const float* p = m.p;
        float o[kFloats] = {};
        const auto four = [&](int i, float a, float b, float c, float d) { o[i * 4] = a; o[i * 4 + 1] = b; o[i * 4 + 2] = c; o[i * 4 + 3] = d; };
        const auto has = [&](int i) { return m.tex[i] ? 1.f : 0.f; };
        const auto uv = [&](int i) { return static_cast<float>(m.uvSet[i]); };
        const float gl = p[M::GlowStrength_], k = 2 * kPi / std::max(p[M::WaveLength_], 0.01f);
        four(0, m.color[0][0], m.color[0][1], m.color[0][2], p[M::Alpha_]);
        four(1, m.color[1][0] * gl, m.color[1][1] * gl, m.color[1][2] * gl, static_cast<float>(m.type));
        four(2, p[M::Metal_], p[M::Roughness_], p[M::Specular_], p[M::Occlusion_]);
        four(3, p[M::NormalStrength_], p[M::VertexColor_], p[M::AlphaMode_] == 1 ? p[M::AlphaCutoff_] : 0.f, p[M::AlphaMode_]);
        four(4, p[M::TileX_], p[M::TileY_], p[M::OffsetX_] + m.uvAdd[0], p[M::OffsetY_] + m.uvAdd[1]);
        four(5, uv(0), uv(1), uv(2), uv(3));
        four(6, p[M::ClearCoat_], p[M::ClearCoatRoughness_], p[M::Transmission_], std::max(p[M::Ior_], 1.f));
        four(7, m.color[3][0], m.color[3][1], m.color[3][2], std::max(p[M::Thickness_], 0.001f));
        four(8, m.color[2][0], m.color[2][1], m.color[2][2], p[M::OutlineWidth_]);
        four(9, p[M::WaveHeight_], k, p[M::WaveSpeed_] * std::sqrt(k), p[M::ToonSteps_]);
        four(10, has(0), has(1), has(2), has(3));
        four(11, has(4), uv(4), p[M::DoubleSided_], 0);
        float* t = o + 48;
        for (int i = 0; i < 5; ++i, t += 4)
            if (m.tex[i]) { t[0] = static_cast<float>(idOf(*m.tex[i])); t[1] = static_cast<float>(m.tex[i]->version); t[2] = m.tex[i]->repeats ? 1.f : 0.f; t[3] = m.tex[i]->smooth ? 1.f : 0.f; }
        t[0] = static_cast<float>(m.type); t[1] = p[M::AlphaMode_]; t[2] = p[M::DoubleSided_]; t[3] = p[M::DepthWrite_]; t[4] = p[M::OutlineWidth_]; t[5] = static_cast<float>(m.version);
        std::memcpy(out, o, sizeof o);
        return sizeof o;
    }
    // width and height (s32), 8 bytes, then r g b a
    int texture(int id, std::uint8_t* out, std::size_t room)
    {
        if (id < 1 || id >= static_cast<int>(textures.size()) || !textures[static_cast<std::size_t>(id)]) return fail(P::Error::InvalidHandle_, "no such texture");
        const Texture& t = *textures[static_cast<std::size_t>(id)];
#if defined(OS_IOS) || defined(__EMSCRIPTEN__)
        // GameMaker draws with OpenGL ES 2 or WebGL 1 here: a picture that repeats or has smaller copies of itself is black there
        // unless its sides are powers of two
        const auto two = [](int v) { int p = 1; while (p < v && p < 4096) p *= 2; return p; };
        const int w = two(t.w), h = two(t.h);
#else
        const int w = t.w, h = t.h;
#endif
        const std::size_t need = 16 + static_cast<std::size_t>(w) * static_cast<std::size_t>(h) * 4;
        if (room < need) return static_cast<int>(need);
        const std::int32_t size[4] = {w, h, 0, 0};
#if defined(__EMSCRIPTEN__)
        std::memcpy(out + need - 16, size, 16);   // at the end: buffer_set_surface only reads from offset 0 in a browser
#else
        std::memcpy(out, size, 16);
        out += 16;
#endif
        if (w == t.w && h == t.h) { std::memcpy(out, t.px.data(), t.px.size()); return static_cast<int>(need); }
        for (int y = 0; y < h; ++y)
        {
            const float fy = std::max(0.0f, (static_cast<float>(y) + 0.5f) * static_cast<float>(t.h) / static_cast<float>(h) - 0.5f);
            const int y0 = std::min(static_cast<int>(fy), t.h - 1), y1 = std::min(y0 + 1, t.h - 1);
            for (int x = 0; x < w; ++x)
            {
                const float fx = std::max(0.0f, (static_cast<float>(x) + 0.5f) * static_cast<float>(t.w) / static_cast<float>(w) - 0.5f);
                const int x0 = std::min(static_cast<int>(fx), t.w - 1), x1 = std::min(x0 + 1, t.w - 1);
                const float ax = fx - static_cast<float>(x0), ay = fy - static_cast<float>(y0);
                const auto at = [&](int px, int py, int c) { return static_cast<float>(t.px[(static_cast<std::size_t>(py) * static_cast<std::size_t>(t.w) + static_cast<std::size_t>(px)) * 4 + static_cast<std::size_t>(c)]); };
                for (int c = 0; c < 4; ++c)
                    out[(static_cast<std::size_t>(y) * static_cast<std::size_t>(w) + static_cast<std::size_t>(x)) * 4 + static_cast<std::size_t>(c)] = static_cast<std::uint8_t>(
                        (at(x0, y0, c) * (1 - ax) + at(x1, y0, c) * ax) * (1 - ay) + (at(x0, y1, c) * (1 - ax) + at(x1, y1, c) * ax) * ay + 0.5f);
            }
        }
        return static_cast<int>(need);
    }
};
LightBackend* light()
{
    if (!g.ready || g.path != P::Path::Light_) { fail(P::Error::NotReady_, "the light path does not draw"); return nullptr; }
    return static_cast<LightBackend*>(g.back);
}
}  // namespace

Backend* makeLight() { return new LightBackend; }
}  // namespace r3

using namespace r3;
namespace
{
std::uint8_t* to(gm::wire::GMBuffer& b) { return static_cast<std::uint8_t*>(b.data()); }
std::size_t room(gm::wire::GMBuffer& b) { return b.data() ? static_cast<std::size_t>(b.length()) : 0; }
// n: how much there is to write; nothing is written when the buffer is smaller
std::int32_t wrote(gm::wire::GMBuffer& b, std::int32_t n) { if (n > 0 && static_cast<std::size_t>(n) <= room(b)) webWritten(to(b), static_cast<std::size_t>(n)); return n; }
}  // namespace
std::int32_t __render3d_light_frame(double view, gm::wire::GMBuffer b)
{
    LightBackend* l = light();
    if (!l) return g.errorCode;
    const Obj* o = handleGet(view);
    if (!o || o->kind != P::Kind::View_) return fail(P::Error::InvalidHandle_, "no such view");
    if (l->blob.size() <= room(b)) std::memcpy(to(b), l->blob.data(), l->blob.size());
    return wrote(b, static_cast<std::int32_t>(l->blob.size()));
}
std::int32_t __render3d_light_mesh(double part, std::int32_t copies, double node, gm::wire::GMBuffer b)
{
    LightBackend* l = light();
    if (!l) return g.errorCode;
    Obj* n = node != 0 ? handleGet(node) : nullptr;
    if (node != 0 && (!n || n->kind != P::Kind::Node_)) return fail(P::Error::InvalidHandle_, "no such node");
    return wrote(b, l->mesh(static_cast<int>(part), copies, static_cast<Node*>(n), to(b), room(b)));
}
std::int32_t __render3d_light_material(double material, gm::wire::GMBuffer b) { LightBackend* l = light(); return l ? wrote(b, l->material(static_cast<int>(material), to(b), room(b))) : g.errorCode; }
std::int32_t __render3d_light_texture(double texture, gm::wire::GMBuffer b) { LightBackend* l = light(); return l ? wrote(b, l->texture(static_cast<int>(texture), to(b), room(b))) : g.errorCode; }
std::int32_t __render3d_light_sky(double scene, gm::wire::GMBuffer b)
{
    if (!light()) return g.errorCode;
    Obj* o = handleGet(scene);
    if (!o || o->kind != P::Kind::Scene_) return fail(P::Error::InvalidHandle_, "no such scene");
    constexpr std::size_t kSize = 1024u * 1280u * 4u;
    if (room(b) >= kSize) skyAtlas(static_cast<Scene*>(o)->sky, to(b));
    return wrote(b, static_cast<std::int32_t>(kSize));
}
