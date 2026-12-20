// Draws the scenes of src/core with Google Filament. Nothing here decides anything: it mirrors what the core says.
#include "r3_share.h"

#include <utils/unwindows.h>  // windows.h macros (near, far, OPAQUE...) clash with Filament's names
#undef OPAQUE
#undef TRANSPARENT
#undef near
#undef far

#include "../core/r3_core.h"

#include <filament/Camera.h>
#include <filament/ColorGrading.h>
#include <filament/DebugRegistry.h>
#include <filament/IndexBuffer.h>
#include <filament/IndirectLight.h>
#include <filament/LightManager.h>
#include <filament/Material.h>
#include <filament/MaterialInstance.h>
#include <filament/MorphTargetBuffer.h>
#include <filament/RenderableManager.h>
#include <filament/Renderer.h>
#include <filament/Scene.h>
#include <filament/Skybox.h>
#include <filament/Texture.h>
#include <filament/TextureSampler.h>
#include <filament/ToneMapper.h>
#include <filament/TransformManager.h>
#include <filament/VertexBuffer.h>
#include <filament/View.h>
#include <filament/Viewport.h>
#include <geometry/SurfaceOrientation.h>
#include <math/mat4.h>
#include <math/norm.h>
#include <utils/EntityManager.h>

#include "r3_materials.h"   // made by CMakeLists.txt with matc: kMaterialData[] = {data, size}

#include <atomic>
#include <unordered_set>

namespace fl = filament;
using namespace filament::math;
using utils::Entity;

namespace r3
{
namespace
{
enum Look { kLit, kMasked, kBlend, kCoat, kUnlit, kUnlitMasked, kUnlitBlend, kGlass, kToon, kWater, kOutline, kLooks };

struct GMesh
{
    Mesh* of = nullptr;
    int version = 0;
    struct P { fl::VertexBuffer* vb = nullptr; fl::IndexBuffer* ib = nullptr; std::uint32_t count = 0, first = 0; };
    std::vector<P> parts;
    fl::MorphTargetBuffer* morph = nullptr;
};
struct GTexture { Texture* of = nullptr; int version[2] = {}; fl::Texture* t[2] = {}; };   // 0: numbers, 1: colours
struct GMaterial { Material* of = nullptr; int version = 0; Look look = kLit; fl::MaterialInstance* mi = nullptr; fl::MaterialInstance* line = nullptr; fl::MaterialInstance* still = nullptr; };   // still: the same for things that cast no shadow
struct GScene { fl::Scene* s = nullptr; float dim = 1; fl::IndirectLight* ibl = nullptr; fl::Skybox* sky = nullptr; fl::Texture* mirror = nullptr; fl::Texture* picture = nullptr; int version = 0, params = 0; float blur = -1; const View* shown = nullptr; float back[4] = {}; bool lined = false; };
struct GNode { Entity e; bool in = false, isLight = false; int outlined = 0; bool cast = true; };
struct GView
{
    fl::View* v = nullptr;
    fl::Renderer* r = nullptr;
    fl::Camera* cam = nullptr;
    Entity camE;
    fl::ColorGrading* grading = nullptr;
    std::unique_ptr<Target> target;
    int version = 0, w = 0, h = 0;
    bool clear = false;
    float dim = 1;         // drawn this much darker, and made brighter again at the end: see options()
    float graded[6] = {-1, 0, 0, 0, 0, 0};
    long long shown = -1;
    long long first = -1, last = -1;   // the frames drawn into this target; others never arrive: waiting for one stops the game
};

template <class T> void give(fl::Engine& e, fl::VertexBuffer* vb, int slot, const T* d, std::size_t n)
{
    auto* c = new T[n];
    std::memcpy(c, d, n * sizeof(T));
    vb->setBufferAt(e, static_cast<uint8_t>(slot), {c, n * sizeof(T), [](void* p, size_t, void*) { delete[] static_cast<T*>(p); }});
}
mat4f mat(const M4& m) { mat4f o; std::memcpy(&o, m.m, 64); return o; }
fl::Box box(const Box& b)
{
    if (b.empty()) return {{0, 0, 0}, {0.01f, 0.01f, 0.01f}};
    const V3 c = (b.lo + b.hi) * 0.5f, h = (b.hi - b.lo) * 0.5f;
    return {{c.x, c.y, c.z}, {std::max(h.x, 1e-4f), std::max(h.y, 1e-4f), std::max(h.z, 1e-4f)}};
}

struct FilamentBackend : Backend
{
    std::unique_ptr<Share> share;
    fl::Engine* e = nullptr;
    fl::Material* mats[kLooks] = {};
    fl::Texture* white = nullptr;
    fl::Texture* flat = nullptr;
    std::unordered_set<GMesh*> meshes;
    std::unordered_set<GTexture*> textures;
    std::unordered_set<GMaterial*> materials;
    std::unordered_set<GView*> views;
    // what nothing uses any more: thrown away before the next picture, when no node holds it either
    std::vector<GMesh*> oldMeshes;
    std::vector<GTexture*> oldTextures;
    std::vector<GMaterial*> oldMaterials;
    std::vector<fl::MaterialInstance*> oldInstances;
    std::shared_ptr<std::atomic<int>> waiting;

    bool start(std::string& error)
    {
        share = makeShare();
        if (!share->start(error)) return false;
        fl::Engine::Config c;
        e = fl::Engine::Builder().backend(share->backend()).platform(share->platform()).sharedContext(share->sharedContext()).config(&c).build();
        if (!e) { error = "Filament did not start on this graphics card"; return false; }
        e->setAutomaticInstancingEnabled(true);
        const std::uint32_t w = 0xffffffffu, n = 0xffff8080u;
        white = pixel(w);
        flat = pixel(n);
        return true;
    }
    fl::Texture* pixel(std::uint32_t c)
    {
        auto* t = fl::Texture::Builder().width(1).height(1).levels(1).format(fl::Texture::InternalFormat::RGBA8).build(*e);
        auto* p = new std::uint32_t(c);
        t->setImage(*e, 0, {p, 4, fl::Texture::Format::RGBA, fl::Texture::Type::UBYTE, [](void* q, size_t, void*) { delete static_cast<std::uint32_t*>(q); }});
        return t;
    }
    ~FilamentBackend() override
    {
        if (!e) return;
        clean();
        for (auto* i : {lineAll, lineNone}) if (i) e->destroy(i);
        for (auto* t : {white, flat}) e->destroy(t);
        for (auto* m : mats) if (m) e->destroy(m);
        fl::Engine::destroy(&e);
    }
    std::string card() override { return share->card(); }
    fl::Material* material(Look l)
    {
        if (!mats[l]) mats[l] = fl::Material::Builder().package(kMaterialData[l].data, kMaterialData[l].size).build(*e);
        return mats[l];
    }

    // ------------------------------------------------------------------------------------------------ meshes
    void fill(GMesh& m)
    {
        Mesh& k = *m.of;
        evenNormals(k);
        std::size_t total = 0;
        const std::size_t targets = std::min<std::size_t>(k.parts.empty() ? 0 : k.parts[0].targets.size(), 256);
        const bool fresh = m.parts.empty();
        if (fresh) m.parts.resize(k.parts.size());
        for (std::size_t i = 0; i < k.parts.size(); ++i)
        {
            const Part& p = k.parts[i];
            GMesh::P& q = m.parts[i];
            const auto n = static_cast<std::size_t>(p.vertices());
            const bool skin = !p.joints.empty();
            if (fresh)
            {
                fl::VertexBuffer::Builder b;
                using A = fl::VertexAttribute;
                using T = fl::VertexBuffer::AttributeType;
                b.vertexCount(static_cast<uint32_t>(n)).bufferCount(skin ? 8 : 6)
                    .attribute(A::POSITION, 0, T::FLOAT3).attribute(A::TANGENTS, 1, T::SHORT4).normalized(A::TANGENTS)
                    .attribute(A::UV0, 2, T::FLOAT2).attribute(A::UV1, 3, T::FLOAT2).attribute(A::COLOR, 4, T::UBYTE4).normalized(A::COLOR);
                b.attribute(A::CUSTOM0, 5, T::BYTE4).normalized(A::CUSTOM0);   // the mean normal of all corners here, for outlines
                if (skin) b.attribute(A::BONE_INDICES, 6, T::USHORT4).attribute(A::BONE_WEIGHTS, 7, T::FLOAT4);
                q.vb = b.build(*e);
                q.ib = fl::IndexBuffer::Builder().indexCount(static_cast<uint32_t>(p.idx.size())).bufferType(fl::IndexBuffer::IndexType::UINT).build(*e);
                auto* idx = new std::uint32_t[p.idx.size()];
                std::memcpy(idx, p.idx.data(), p.idx.size() * 4);
                q.ib->setBuffer(*e, {idx, p.idx.size() * 4, [](void* x, size_t, void*) { delete[] static_cast<std::uint32_t*>(x); }});
                q.count = static_cast<std::uint32_t>(p.idx.size());
                if (skin) { give(*e, q.vb, 6, p.joints.data(), n * 4); give(*e, q.vb, 7, p.weights.data(), n * 4); }
            }
            q.first = static_cast<std::uint32_t>(total);
            total += n;
            give(*e, q.vb, 0, p.pos.data(), n * 3);
            const auto frames = turns(p, p.nrm.data());
            give(*e, q.vb, 1, frames.data(), n);
            const std::vector<float> none(p.uv0.empty() ? n * 2 : 0);
            const float* uv0 = p.uv0.empty() ? none.data() : p.uv0.data();
            give(*e, q.vb, 2, uv0, n * 2);
            give(*e, q.vb, 3, p.uv1.empty() ? uv0 : p.uv1.data(), n * 2);
            const std::vector<std::uint32_t> plain(p.col.empty() ? n : 0, 0xffffffffu);
            give(*e, q.vb, 4, p.col.empty() ? plain.data() : p.col.data(), n);
            std::vector<std::int8_t> even(n * 4, 0);
            for (std::size_t v = 0; v < n; ++v) for (std::size_t c = 0; c < 3; ++c) even[v * 4 + c] = static_cast<std::int8_t>(std::lround(std::clamp(p.even[v * 3 + c], -1.f, 1.f) * 127.f));
            give(*e, q.vb, 5, even.data(), n * 4);
        }
        if (fresh && targets && total)
        {
            m.morph = fl::MorphTargetBuffer::Builder().vertexCount(total).count(targets).build(*e);
            for (std::size_t i = 0; i < k.parts.size(); ++i)
            {
                const Part& p = k.parts[i];
                const auto n = static_cast<std::size_t>(p.vertices());
                for (std::size_t t = 0; t < targets && t < p.targets.size(); ++t)
                {
                    m.morph->setPositionsAt(*e, t, reinterpret_cast<const float3*>(p.targets[t].pos.data()), n, m.parts[i].first);
                    std::vector<float> nn = p.nrm;
                    for (std::size_t x = 0; x < nn.size(); ++x) nn[x] += p.targets[t].nrm[x];
                    const auto frames = turns(p, nn.data());
                    m.morph->setTangentsAt(*e, t, frames.data(), n, m.parts[i].first);
                }
            }
        }
        m.version = k.version;
    }
    static std::vector<short4> turns(const Part& p, const float* nrm)
    {
        const auto n = static_cast<std::size_t>(p.vertices());
        std::vector<float> unit(nrm, nrm + n * 3);
        for (std::size_t v = 0; v < n; ++v) { const V3 x = normal(V3{unit[v * 3], unit[v * 3 + 1], unit[v * 3 + 2]}); unit[v * 3] = x.x; unit[v * 3 + 1] = x.y; unit[v * 3 + 2] = x.z; }
        fl::geometry::SurfaceOrientation::Builder b;
        b.vertexCount(n).normals(reinterpret_cast<const float3*>(unit.data()));
        if (p.tan.size() == n * 4) b.tangents(reinterpret_cast<const float4*>(p.tan.data()));
        auto* o = b.build();
        std::vector<short4> q(n);
        o->getQuats(q.data(), n);
        delete o;
        return q;
    }
    GMesh* use(Mesh& m)
    {
        if (!m.gpu) { auto* q = new GMesh; q->of = &m; m.gpu = q; meshes.insert(q); fill(*q); }
        return static_cast<GMesh*>(m.gpu);
    }
    void meshGone(void* g) override { auto* m = static_cast<GMesh*>(g); m->of = nullptr; meshes.erase(m); oldMeshes.push_back(m); }

    // ------------------------------------------------------------------------------------------------ textures
    fl::Texture* use(Texture& t, int colours)
    {
        if (!t.gpu) { auto* q = new GTexture; q->of = &t; t.gpu = q; textures.insert(q); }
        auto* q = static_cast<GTexture*>(t.gpu);
        if (!q->t[colours])
        {
            const auto levels = static_cast<uint8_t>(std::floor(std::log2(std::max(t.w, t.h))) + 1);
            q->t[colours] = fl::Texture::Builder().width(static_cast<uint32_t>(t.w)).height(static_cast<uint32_t>(t.h)).levels(levels)
                .format(colours ? fl::Texture::InternalFormat::SRGB8_A8 : fl::Texture::InternalFormat::RGBA8)
                .usage(fl::Texture::Usage::DEFAULT | fl::Texture::Usage::GEN_MIPMAPPABLE).build(*e);
            q->version[colours] = 0;
        }
        if (q->version[colours] != t.version)
        {
            q->version[colours] = t.version;
            auto* p = new std::vector<std::uint8_t>(t.px);
            q->t[colours]->setImage(*e, 0, {p->data(), p->size(), fl::Texture::Format::RGBA, fl::Texture::Type::UBYTE, [](void*, size_t, void* u) { delete static_cast<std::vector<std::uint8_t>*>(u); }, p});
            q->t[colours]->generateMipmaps(*e);
        }
        return q->t[colours];
    }
    void textureGone(void* g) override { auto* t = static_cast<GTexture*>(g); t->of = nullptr; textures.erase(t); oldTextures.push_back(t); }

    // ------------------------------------------------------------------------------------------------ materials
    static Look lookOf(const Material& m)
    {
        const int a = static_cast<int>(m.p[P::MaterialParam::AlphaMode_]);
        switch (m.type)
        {
            case P::Material::Unlit_: return a == 2 ? kUnlitBlend : a == 1 ? kUnlitMasked : kUnlit;
            case P::Material::Glass_: return kGlass;
            case P::Material::Toon_: return kToon;
            case P::Material::Water_: return kWater;
            default: return a == 2 ? kBlend : a == 1 ? kMasked : m.p[P::MaterialParam::ClearCoat_] > 0 ? kCoat : kLit;
        }
    }
    void fill(GMaterial& g)
    {
        namespace M = P::MaterialParam;
        const Material& m = *g.of;
        const Look look = lookOf(m);
        if (!g.mi || look != g.look)
        {
            fl::MaterialInstance* old = g.mi;
            if (g.still) oldInstances.push_back(g.still);
            g.still = nullptr;
            g.look = look;
            g.mi = material(look)->createInstance();
            if (old)
            {
                oldInstances.push_back(old);
                for (Scene* s : r3::g.scenes) for (Node* n : s->draws) for (std::size_t k = 0; k < n->mats.size(); ++k) if (n->mats[k].get() == g.of) place(*n, static_cast<int>(k));
            }
        }
        g.version = m.version;
        set(g, g.mi, false);
        if (g.still) set(g, g.still, true);
        if (m.p[M::OutlineWidth_] > 0)
        {
            if (!g.line) g.line = material(kOutline)->createInstance();
            lineOf(g.line, m.color[2], m.p[M::OutlineWidth_], false);
        }
    }
    // With soft shadows Filament lets everything that receives shadows also cast them. What must not cast one gets a material
    // that shows nothing in the shadow picture.
    fl::MaterialInstance* instanceFor(const Node& n, GMaterial& g)
    {
        if (n.eCast) return g.mi;
        if (!g.still) { g.still = material(g.look)->createInstance(); set(g, g.still, true); }
        return g.still;
    }
    void set(GMaterial& g, fl::MaterialInstance* i, bool still)
    {
        namespace M = P::MaterialParam;
        const Material& m = *g.of;
        const Look look = g.look;
        const float* p = m.p;
        i->setParameter("baseColor", float4{m.color[0][0], m.color[0][1], m.color[0][2], p[M::Alpha_]});
        const float s = p[M::GlowStrength_];
        i->setParameter("glow", float4{m.color[1][0] * s, m.color[1][1] * s, m.color[1][2] * s, 0});
        i->setParameter("surface", float4{p[M::Metal_], std::max(p[M::Roughness_], 0.02f), p[M::Specular_], p[M::Occlusion_]});
        i->setParameter("more", float4{p[M::NormalStrength_], p[M::VertexColor_], static_cast<float>(m.uvSet[4]), static_cast<float>(m.uvSet[3])});
        i->setParameter("tile", float4{p[M::TileX_], p[M::TileY_], p[M::OffsetX_] + m.uvAdd[0], p[M::OffsetY_] + m.uvAdd[1]});
        i->setParameter("sets", float4{static_cast<float>(m.uvSet[0]), static_cast<float>(m.uvSet[1]), static_cast<float>(m.uvSet[2]), 0});
        i->setParameter("extra", float4{p[M::ClearCoat_], p[M::ClearCoatRoughness_], p[M::Transmission_], look == kToon ? p[M::ToonSteps_] : std::max(p[M::Ior_], 1.f)});
        i->setParameter("deep", float4{m.color[3][0], m.color[3][1], m.color[3][2], std::max(p[M::Thickness_], 0.001f)});
        if (look == kWater) waves(g, i);
        const char* names[5] = {"baseMap", "normalMap", "roughMap", "occlusionMap", "glowMap"};
        for (int k = 0; k < 5; ++k)
        {
            fl::TextureSampler sm(fl::TextureSampler::MinFilter::LINEAR, fl::TextureSampler::MagFilter::LINEAR);
            fl::Texture* t = k == 1 ? flat : white;
            if (m.tex[k])
            {
                t = use(*m.tex[k], k == 0 || k == 4);
                const bool sharp = !m.tex[k]->smooth;
                sm = fl::TextureSampler(sharp ? fl::TextureSampler::MinFilter::NEAREST_MIPMAP_LINEAR : fl::TextureSampler::MinFilter::LINEAR_MIPMAP_LINEAR, sharp ? fl::TextureSampler::MagFilter::NEAREST : fl::TextureSampler::MagFilter::LINEAR,
                                        m.tex[k]->repeats ? fl::TextureSampler::WrapMode::REPEAT : fl::TextureSampler::WrapMode::CLAMP_TO_EDGE);
                if (!sharp) sm.setAnisotropy(4);
            }
            i->setParameter(names[k], t, sm);
        }
        const bool both = p[M::DoubleSided_] > 0.5f;
        if (look != kUnlit && look != kUnlitBlend && look != kUnlitMasked) i->setDoubleSided(both);
        const auto side = both ? fl::backend::CullingMode::NONE : fl::backend::CullingMode::BACK;
        i->setCullingMode(side, still ? fl::backend::CullingMode::FRONT_AND_BACK : side);
        if (look == kMasked || look == kUnlitMasked) i->setMaskThreshold(p[M::AlphaCutoff_]);
        if (look == kBlend || look == kUnlitBlend) i->setDepthWrite(p[M::DepthWrite_] > 0.5f);
    }
    void lineOf(fl::MaterialInstance* i, const float* c, float width, bool far)
    {
        i->setParameter("baseColor", float4{c[0], c[1], c[2], 1});
        i->setCullingMode(i->getCullingMode(), fl::backend::CullingMode::FRONT_AND_BACK);   // a line casts no shadow
        i->setParameter("extra", float4{width, far ? 1.f : 0.f, 0, 0});
        const fl::TextureSampler sm(fl::TextureSampler::MinFilter::LINEAR, fl::TextureSampler::MagFilter::LINEAR);
        for (const char* k : {"baseMap", "normalMap", "roughMap", "occlusionMap", "glowMap"}) i->setParameter(k, white, sm);
    }
    void waves(GMaterial& g, fl::MaterialInstance* i)
    {
        namespace M = P::MaterialParam;
        const float* p = g.of->p;
        const float k = 2 * kPi / std::max(p[M::WaveLength_], 0.01f);
        i->setParameter("waves", float4{p[M::WaveHeight_], k, static_cast<float>(std::fmod(r3::g.clock * p[M::WaveSpeed_], 10000.0)) * std::sqrt(k), 0});
    }
    GMaterial* use(Material& m)
    {
        if (!m.gpu) { auto* q = new GMaterial; q->of = &m; m.gpu = q; materials.insert(q); fill(*q); }
        return static_cast<GMaterial*>(m.gpu);
    }
    void materialGone(void* g) override { auto* m = static_cast<GMaterial*>(g); m->of = nullptr; materials.erase(m); oldMaterials.push_back(m); }

    void clean()
    {
        for (auto* i : oldInstances) e->destroy(i);
        oldInstances.clear();
        for (auto* m : oldMaterials) { if (m->mi) e->destroy(m->mi); if (m->line) e->destroy(m->line); if (m->still) e->destroy(m->still); delete m; }
        oldMaterials.clear();
        for (auto* t : oldTextures) { for (auto* x : t->t) if (x) e->destroy(x); delete t; }
        oldTextures.clear();
        for (auto* m : oldMeshes) { for (auto& p : m->parts) { e->destroy(p.vb); e->destroy(p.ib); } if (m->morph) e->destroy(m->morph); delete m; }
        oldMeshes.clear();
    }

    // ------------------------------------------------------------------------------------------------ nodes
    static float p_(const View& v, int i) { return v.p[i]; }
    fl::MaterialInstance* lineAll = nullptr;
    static GNode* of(const Node& n) { return static_cast<GNode*>(n.gpu); }
    static fl::Scene* sceneOf(const Node& n) { return static_cast<GScene*>(n.scene->gpu)->s; }
    bool lined(const Node& n) { if (static_cast<GScene*>(n.scene->gpu)->lined) return true; for (const auto& m : n.mats) if (m->p[P::MaterialParam::OutlineWidth_] > 0) return true; return false; }
    void place(Node& n, int part)
    {
        GNode* q = of(n);
        if (!q || q->e.isNull()) return;
        auto& rm = e->getRenderableManager();
        const auto i = rm.getInstance(q->e);
        if (!i) return;
        if (static_cast<int>(lined(n)) != q->outlined) { build(n); return; }
        GMaterial* m = use(*n.mats[static_cast<std::size_t>(part)]);
        rm.setMaterialInstanceAt(i, static_cast<std::size_t>(part), instanceFor(n, *m));
        if (q->outlined) rm.setMaterialInstanceAt(i, n.mats.size() + static_cast<std::size_t>(part), lineFor(*m));
    }
    // a line is a bigger copy of the mesh, inside out: one would see it through glass
    fl::MaterialInstance* lineFor(const GMaterial& m)
    {
        if (m.line) return m.line;
        if (m.look != kBlend && m.look != kUnlitBlend && m.look != kGlass && m.look != kWater) return all();
        if (!lineNone) { lineNone = material(kOutline)->createInstance(); const float black[3] = {}; lineOf(lineNone, black, 0, true); lineNone->setCullingMode(fl::backend::CullingMode::FRONT_AND_BACK); }
        return lineNone;
    }
    fl::MaterialInstance* lineNone = nullptr;
    // the line round everything (Render3DView.Outline)
    fl::MaterialInstance* all() { if (!lineAll) { lineAll = material(kOutline)->createInstance(); const float black[3] = {}; lineOf(lineAll, black, 0, true); } return lineAll; }
    void build(Node& n)
    {
        GNode* q = of(n);
        GMesh* m = use(*n.mesh);
        const std::size_t parts = m->parts.size();
        q->outlined = lined(n);
        q->cast = n.eCast;
        fl::RenderableManager::Builder b(parts * (q->outlined ? 2 : 1));
        for (std::size_t k = 0; k < parts; ++k)
        {
            GMaterial* g = use(*n.mats[k]);
            for (std::size_t line = 0; line <= static_cast<std::size_t>(q->outlined); ++line)
                b.geometry(k + line * parts, fl::RenderableManager::PrimitiveType::TRIANGLES, m->parts[k].vb, m->parts[k].ib, 0, m->parts[k].count)
                    .material(k + line * parts, line ? lineFor(*g) : instanceFor(n, *g));
        }
        b.boundingBox(box(n.box())).castShadows(n.eCast).receiveShadows(n.eReceive);
        if (n.skin >= 0) b.skinning(std::min<std::size_t>(n.bones.size(), 256));
        if (m->morph)
        {
            b.morphing(m->morph);
            for (std::size_t k = 0; k < parts * (q->outlined ? 2 : 1); ++k) b.morphing(0, k, m->parts[k % parts].first);
        }
        b.build(*e, q->e);
        moved(n);
        if (n.skin >= 0) nodeBones(n);
        if (m->morph) nodeMorph(n);
    }
    void nodeNew(Node& n) override
    {
        auto* q = new GNode;
        n.gpu = q;
        q->e = utils::EntityManager::get().create();
        q->isLight = !n.mesh;
        if (n.mesh) build(n);
        else light(n);
    }
    void nodeGone(Node& n) override
    {
        GNode* q = of(n);
        if (!q) return;
        if (q->in) sceneOf(n)->remove(q->e);
        e->destroy(q->e);
        utils::EntityManager::get().destroy(q->e);
        delete q;
        n.gpu = nullptr;
    }
    void nodeMoved(Node& n) override { if (n.gpu) moved(n); }
    void moved(Node& n)
    {
        GNode* q = of(n);
        if (n.eVisible != q->in)
        {
            q->in = n.eVisible;
            if (q->in) sceneOf(n)->addEntity(q->e);
            else sceneOf(n)->remove(q->e);
        }
        if (q->isLight)
        {
            auto& lm = e->getLightManager();
            const auto i = lm.getInstance(q->e);
            const V3 p = n.world.col(3), d = normal(-n.world.col(2), {0, -1, 0});
            lm.setPosition(i, {p.x, p.y, p.z});
            lm.setDirection(i, {d.x, d.y, d.z});
            return;
        }
        auto& tm = e->getTransformManager();
        auto t = tm.getInstance(q->e);
        if (!t) { tm.create(q->e); t = tm.getInstance(q->e); }
        tm.setTransform(t, mat(n.world));
        auto& rm = e->getRenderableManager();
        const auto i = rm.getInstance(q->e);
        if (q->cast != n.eCast) { build(n); return; }   // other materials, see instanceFor
        rm.setReceiveShadows(i, n.eReceive);
        rm.setLayerMask(i, 0xff, static_cast<uint8_t>(n.eMask & 0xff));
        if (n.skin < 0) rm.setAxisAlignedBoundingBox(i, box(n.mesh->box));
    }
    void nodeBones(Node& n) override
    {
        if (!n.gpu) return;
        auto& rm = e->getRenderableManager();
        const auto i = rm.getInstance(of(n)->e);
        rm.setBones(i, reinterpret_cast<const mat4f*>(n.bones.data()), std::min<std::size_t>(n.bones.size(), 256));
        rm.setAxisAlignedBoundingBox(i, box(n.skinBox));
    }
    void nodeMorph(Node& n) override
    {
        if (!n.gpu || n.morph.empty()) return;
        auto& rm = e->getRenderableManager();
        rm.setMorphWeights(rm.getInstance(of(n)->e), n.morph.data(), std::min<std::size_t>(n.morph.size(), 256));
    }
    void nodeMaterial(Node& n, int part) override { place(n, part); }

    // ------------------------------------------------------------------------------------------------ lights
    void light(Node& n)
    {
        namespace L = P::LightParam;
        const Light& l = *n.light;
        GNode* q = of(n);
        using LM = fl::LightManager;
        const bool sun = l.type == P::Light::Sun_;
        LM::ShadowOptions o;
        o.mapSize = static_cast<uint32_t>(l.p[L::ShadowSize_]) / 8 * 8;
        o.constantBias = 0.001f + l.p[L::ShadowBias_];
        const float outer = rad(l.p[L::Angle_]) / 2;
        LM::Builder b(sun ? LM::Type::DIRECTIONAL : l.type == P::Light::Point_ ? LM::Type::POINT : LM::Type::FOCUSED_SPOT);
        b.color({l.color[0], l.color[1], l.color[2]}).castShadows(l.p[L::CastShadow_] > 0.5f);
        if (sun)
        {
            o.shadowCascades = static_cast<uint8_t>(std::clamp(l.p[L::ShadowSteps_], 1.f, 4.f));
            o.shadowFar = l.p[L::ShadowDistance_];
            if (o.shadowCascades > 1) LM::ShadowCascades::computePracticalSplits(o.cascadeSplitPositions, o.shadowCascades, 0.1f, o.shadowFar > 0 ? o.shadowFar : 100.f, 0.7f);
            o.shadowBulbRadius = std::max(std::tan(rad(l.p[L::Radius_]) / 2), 0.001f) * 4;   // not smaller than a pixel of the shadow picture
            b.intensity(l.p[L::Strength_]);
        }
        else
        {
            const float candela = l.p[L::Strength_] / (4 * kPi);
            o.shadowBulbRadius = std::max(l.p[L::Radius_], 0.001f);
            b.intensityCandela(candela).falloff(l.p[L::Range_] > 0 ? l.p[L::Range_] : std::clamp(std::sqrt(candela / 0.005f), 1.f, 500.f));
            if (l.type == P::Light::Spot_) b.spotLightCone(outer * (1 - l.p[L::Blend_]), outer);
        }
        b.shadowOptions(o).build(*e, q->e);
        moved(n);
    }
    void lightChanged(Node& n) override { if (n.gpu) light(n); }

    // ------------------------------------------------------------------------------------------------ scenes
    void sceneNew(Scene& s) override { auto* q = new GScene; q->s = e->createScene(); s.gpu = q; }
    void dropSky(GScene& q)
    {
        q.s->setIndirectLight(nullptr);
        q.s->setSkybox(nullptr);
        if (q.ibl) e->destroy(q.ibl);
        if (q.sky) e->destroy(q.sky);
        if (q.mirror) e->destroy(q.mirror);
        if (q.picture) e->destroy(q.picture);
        q.ibl = nullptr; q.sky = nullptr; q.mirror = q.picture = nullptr;
    }
    void sceneGone(Scene& s) override
    {
        auto* q = static_cast<GScene*>(s.gpu);
        dropSky(*q);
        for (auto* v : views) if (v->v->getScene() == q->s) v->v->setScene(nullptr);
        e->destroy(q->s);
        delete q;
        s.gpu = nullptr;
    }
    fl::Texture* cube(int size, int levels, const std::vector<const std::vector<float>*>& data)
    {
        auto* t = fl::Texture::Builder().width(static_cast<uint32_t>(size)).height(static_cast<uint32_t>(size)).levels(static_cast<uint8_t>(levels))
            .sampler(fl::Texture::Sampler::SAMPLER_CUBEMAP).format(fl::Texture::InternalFormat::RGBA16F).build(*e);
        for (int l = 0; l < levels; ++l)
        {
            const std::vector<float>& f = *data[static_cast<std::size_t>(l)];
            const std::size_t n = f.size() / 3;
            auto* p = new std::vector<half>(n * 4);
            for (std::size_t i = 0; i < n; ++i) { for (std::size_t c = 0; c < 3; ++c) (*p)[i * 4 + c] = half(std::min(f[i * 3 + c], 60000.f)); (*p)[i * 4 + 3] = half(1.f); }
            const auto s = static_cast<uint32_t>(std::max(size >> l, 1));
            t->setImage(*e, static_cast<size_t>(l), 0, 0, 0, s, s, 6, {p->data(), p->size() * 2, fl::Texture::Format::RGBA, fl::Texture::Type::HALF, [](void*, size_t, void* u) { delete static_cast<std::vector<half>*>(u); }, p});
        }
        return t;
    }
    void sky(Scene& s, const View& v, float dim)
    {
        auto& q = *static_cast<GScene*>(s.gpu);
        if (q.dim != dim) q.shown = nullptr;   // a plain background does not follow the exposure
        q.dim = dim;
        const float strength = s.p[P::Sky::Strength_], blur = s.p[P::Sky::Blur_];
        const bool fresh = q.version != s.sky.version;
        const float* c = v.color[P::ViewColor::Background_];
        if (!std::equal(c, c + 4, q.back)) { q.shown = nullptr; std::copy(c, c + 4, q.back); }
        if (!fresh && q.params == s.skyParams && q.shown == &v) return;
        if (fresh)
        {
            dropSky(q);
            std::vector<const std::vector<float>*> l;
            for (const auto& x : s.sky.level) l.push_back(&x);
            q.mirror = cube(s.sky.size, s.sky.levels, l);
            float3 sh[9];
            for (int i = 0; i < 9; ++i) sh[i] = {s.sky.sh[i][0], s.sky.sh[i][1], s.sky.sh[i][2]};
            q.ibl = fl::IndirectLight::Builder().reflections(q.mirror).irradiance(3, sh).intensity(strength).build(*e);
            q.s->setIndirectLight(q.ibl);
            q.version = s.sky.version;
            q.blur = -1;
        }
        q.ibl->setIntensity(strength);
        q.ibl->setRotation(mat3f::rotation(rad(s.p[P::Sky::Rotation_]), float3{0, 1, 0}));
        const bool visible = s.p[P::Sky::Visible_] > 0.5f;
        const float want = visible ? blur : -2;
        q.s->setSkybox(nullptr);
        if (q.sky) e->destroy(q.sky);
        q.sky = nullptr;
        if (visible)
        {
            if (q.blur != want)
            {
                if (q.picture) e->destroy(q.picture);
                const std::vector<float> soft = blur > 0 ? skyBlurred(s.sky, blur) : std::vector<float>();
                q.picture = blur > 0 ? cube(64, 1, {&soft}) : cube(s.sky.bigSize, 1, {&s.sky.big});
                q.blur = want;
            }
            q.sky = fl::Skybox::Builder().environment(q.picture).intensity(strength).build(*e);
        }
        else if (c[3] > 0) q.sky = fl::Skybox::Builder().color({c[0] * c[3] * dim, c[1] * c[3] * dim, c[2] * c[3] * dim, c[3]}).build(*e);
        q.s->setSkybox(q.sky);
        q.params = s.skyParams;
        q.shown = &v;
    }

    // ------------------------------------------------------------------------------------------------ views
    int viewNew(View& v) override
    {
        auto* q = new GView;
        v.gpu = q;
        views.insert(q);
        q->v = e->createView();
        q->r = e->createRenderer();
        // Colours as a part of the first drawing: on a Mac (M1, macOS 27) every 4th picture of Low quality was scrambled then.
        // Filament knows this name only after the first renderer was made.
        if (share->noSubpasses()) e->getDebugRegistry().setProperty("d.renderer.disable_subpasses", true);
        q->camE = utils::EntityManager::get().create();
        q->cam = e->createCamera(q->camE);
        q->v->setCamera(q->cam);
        return size(v);
    }
    static bool seeThrough(const View& v) { return v.color[P::ViewColor::Background_][3] < 1; }
    int size(View& v)
    {
        auto& q = *static_cast<GView*>(v.gpu);
        const float k = v.p[P::View::Scale_];
        const int w = std::clamp(static_cast<int>(std::lround(v.w * k)), 1, 8192), h = std::clamp(static_cast<int>(std::lround(v.h * k)), 1, 8192);
        const bool clear = seeThrough(v);
        if (q.target && q.w == w && q.h == h && q.clear == clear) return 0;
        if (q.target) { e->flushAndWait(); q.target = nullptr; }
        std::string why;
        q.target = share->target(*e, w, h, clear, why);
        if (!q.target) return fail(P::Error::Graphics_, "the pictures of the view: " + why);
        q.w = w; q.h = h; q.clear = clear; q.shown = q.first = q.last = -1;
        q.v->setViewport({0, 0, static_cast<uint32_t>(w), static_cast<uint32_t>(h)});
        return 0;
    }
    void viewGone(View& v) override
    {
        auto* q = static_cast<GView*>(v.gpu);
        if (!q) return;
        e->flushAndWait();
        q->target = nullptr;
        e->destroy(q->r);
        e->destroy(q->v);
        if (q->grading) e->destroy(q->grading);
        e->destroyCameraComponent(q->camE);
        utils::EntityManager::get().destroy(q->camE);
        for (Scene* s : g.scenes) if (static_cast<GScene*>(s->gpu)->shown == &v) static_cast<GScene*>(s->gpu)->shown = nullptr;
        views.erase(q);
        delete q;
        v.gpu = nullptr;
    }
    void options(const View& v, GView& q)
    {
        namespace W = P::View;
        const float* p = v.p;
        fl::View& f = *q.v;
        // Focus blur adds up many pixels. On phones the sum of a shiny highlight went over 65504, and bloom spread that as a white
        // picture. So there the scene is drawn 8 times darker, and the last step (the colours) makes up for it. Bloom then starts at 8 times
        // white instead of 1; without its threshold it would make the whole picture brighter.
        q.dim = p[W::FocusBlur_] > 0 && share->halfFloats() ? 1 / 8.f : 1.f;
        f.setMaterialGlobal(0, {q.dim, 0, 0, 0});
        f.setBlendMode(q.clear ? fl::BlendMode::TRANSLUCENT : fl::BlendMode::OPAQUE);
        fl::Renderer::ClearOptions co;
        co.clearColor = {0, 0, 0, q.clear ? 0.f : 1.f};
        co.clear = true;
        q.r->setClearOptions(co);
        f.setDithering(q.clear ? fl::Dithering::NONE : fl::Dithering::TEMPORAL);   // its noise would show where there is nothing
        f.setVisibleLayers(0xff, static_cast<uint8_t>(static_cast<std::int64_t>(p[W::Mask_]) & 0xff));
        f.setAntiAliasing(p[W::SmoothEdges_] > 0.5f ? fl::AntiAliasing::FXAA : fl::AntiAliasing::NONE);
        { fl::MultiSampleAntiAliasingOptions o; o.sampleCount = p[W::Samples_] >= 3 ? 4 : p[W::Samples_] >= 2 ? (share->twoSamples() ? 2 : 4) : 1; o.enabled = o.sampleCount > 1; f.setMultiSampleAntiAliasingOptions(o); }
        { fl::TemporalAntiAliasingOptions o; o.enabled = p[W::Temporal_] > 0.5f; f.setTemporalAntiAliasingOptions(o); }
        f.setShadowingEnabled(p[W::Shadows_] > 0.5f);
        const int kind = static_cast<int>(p[W::ShadowKind_]);
        f.setShadowType(kind == P::Shadow::Hard_ && share->hardShadows() ? fl::ShadowType::PCF : kind <= P::Shadow::Soft_ ? fl::ShadowType::DPCF : fl::ShadowType::PCSS);
        { fl::SoftShadowOptions o; o.penumbraScale = std::max(p[W::ShadowSoftness_], 0.01f); f.setSoftShadowOptions(o); }
                { fl::BloomOptions o; o.enabled = p[W::Bloom_] > 0; o.strength = std::min(p[W::Bloom_], 1.f); o.levels = static_cast<uint8_t>(std::clamp(p[W::BloomSize_] + 2, 3.f, 10.f)); f.setBloomOptions(o); }
        {
            fl::AmbientOcclusionOptions o;
            const int k = static_cast<int>(std::min(p[W::OcclusionQuality_], 3.f));
            o.enabled = p[W::Occlusion_] > 0; o.intensity = p[W::Occlusion_] * 1.2f; o.power = 1.3f; o.radius = std::max(p[W::OcclusionRadius_], 0.01f);
            o.quality = static_cast<fl::QualityLevel>(k); o.upsampling = k >= 1 ? fl::QualityLevel::HIGH : fl::QualityLevel::LOW; o.resolution = k >= 3 ? 1.f : 0.5f;
            f.setAmbientOcclusionOptions(o);
        }
        { fl::ScreenSpaceReflectionsOptions o; o.enabled = p[W::Reflections_] > 0.5f; o.maxDistance = 10; o.thickness = 0.2f; f.setScreenSpaceReflectionsOptions(o); }
        f.setScreenSpaceRefractionEnabled(p[W::Refraction_] > 0.5f);
        {
            fl::FogOptions o;
            const float* c = v.color[P::ViewColor::Fog_];
            o.enabled = p[W::FogDensity_] > 0; o.density = p[W::FogDensity_]; o.distance = p[W::FogStart_]; o.height = p[W::FogHeight_]; o.heightFalloff = p[W::FogFalloff_];
            o.color = {c[0], c[1], c[2]}; o.maximumOpacity = c[3];
            if (p[W::FogSun_] > 0) { o.inScatteringStart = p[W::FogStart_]; o.inScatteringSize = 2 + 60 * (1 - std::min(p[W::FogSun_], 1.f)); }
            f.setFogOptions(o);
        }
        { fl::DepthOfFieldOptions o; o.enabled = p[W::FocusBlur_] > 0; o.cocScale = p[W::FocusBlur_] * 3; f.setDepthOfFieldOptions(o); }
        {
            fl::VignetteOptions o;
            const float* c = v.color[P::ViewColor::Vignette_];
            const float k = std::min(p[W::Vignette_], 1.f);
            o.enabled = k > 0; o.midPoint = 0.8f - 0.5f * k; o.feather = 0.6f; o.color = {c[0], c[1], c[2], 1};
            f.setVignetteOptions(o);
        }
        const float graded[6] = {1, p[W::ToneCurve_], p[W::Contrast_], p[W::Saturation_], p[W::Temperature_], q.dim};
        if (std::memcmp(graded, q.graded, sizeof graded))
        {
            std::memcpy(q.graded, graded, sizeof graded);
            std::unique_ptr<fl::ToneMapper> t;
            switch (static_cast<int>(p[W::ToneCurve_]))
            {
                case P::Tone::Aces_: t = std::make_unique<fl::ACESLegacyToneMapper>(); break;
                case P::Tone::Filmic_: t = std::make_unique<fl::FilmicToneMapper>(); break;
                case P::Tone::Agx_: t = std::make_unique<fl::AgxToneMapper>(); break;
                case P::Tone::Linear_: t = std::make_unique<fl::LinearToneMapper>(); break;
                default: t = std::make_unique<fl::PBRNeutralToneMapper>();
            }
            auto* c = fl::ColorGrading::Builder().toneMapper(t.get()).contrast(std::clamp(p[W::Contrast_], 0.f, 2.f)).saturation(std::clamp(p[W::Saturation_], 0.f, 2.f))
                .whiteBalance(std::clamp(p[W::Temperature_], -1.f, 1.f), 0)
                .exposure(-std::log2(q.dim)).dimensions(q.dim == 1 ? 32 : 64).build(*e);
            f.setColorGrading(c);
            if (q.grading) e->destroy(q.grading);
            q.grading = c;
        }
    }
    int render(View& v) override
    {
        namespace W = P::View;
        auto& q = *static_cast<GView*>(v.gpu);
        if (q.version != v.version) { if (const int r = size(v)) return r; options(v, q); q.version = v.version; }
        if (!q.target) return fail(P::Error::Graphics_, "the view has no pictures");
        for (auto* t : textures) for (int c = 0; c < 2; ++c) if (t->t[c] && t->version[c] != t->of->version) use(*t->of, c);
        for (auto* m : meshes) if (m->version != m->of->version) fill(*m);
        for (auto* m : std::vector<GMaterial*>(materials.begin(), materials.end()))
        {
            if (m->version != m->of->version)
            {
                const bool line = m->line != nullptr;
                fill(*m);
                if (line != (m->line != nullptr)) for (Scene* s : g.scenes) for (Node* n : s->draws) if (n->gpu && static_cast<int>(lined(*n)) != of(*n)->outlined) build(*n);
            }
            else if (m->look == kWater) { waves(*m, m->mi); if (m->still) waves(*m, m->still); }
        }
        if (v.scene)
        {
            auto* s = static_cast<GScene*>(v.scene->gpu);
            const bool want = p_(v, W::Outline_) > 0;
            if (want != s->lined) { s->lined = want; for (Node* n : v.scene->draws) if (n->gpu && static_cast<int>(lined(*n)) != of(*n)->outlined) build(*n); }
            if (want) lineOf(all(), v.color[P::ViewColor::Outline_], p_(v, W::Outline_) * 2 / v.h * (v.tall > 0 ? v.tall / 2 : std::tan(v.angle * kPi / 360)), v.tall <= 0);
        }
        clean();
        if (v.scene) { sky(*v.scene, v, q.dim); q.v->setScene(static_cast<GScene*>(v.scene->gpu)->s); }
        else q.v->setScene(nullptr);
        const M4 c = v.camera();
        q.cam->setModelMatrix(mat4(mat(c)));
        const double aspect = static_cast<double>(v.w) / v.h;
        if (v.tall > 0) q.cam->setProjection(fl::Camera::Projection::ORTHO, -v.tall * aspect / 2, v.tall * aspect / 2, -v.tall / 2.0, v.tall / 2.0, v.nearD, v.farD);
        else q.cam->setProjection(v.angle, aspect, v.nearD, v.farD, fl::Camera::Fov::VERTICAL);
        // Filament limits the sensitivity to 10 and more, the shutter time to 60 seconds and less: brighter with one, darker with the other
        q.cam->setExposure(1, 1.2f * q.dim * std::exp2(std::min(v.p[W::Exposure_], 0.f)), 100 * std::exp2(std::max(v.p[W::Exposure_], 0.f)));   // setExposure(float) gives one over it in 1.81.2
        q.cam->setFocusDistance(std::max(v.p[W::FocusDistance_], 0.01f));

        const double t = nowMs();
        if (q.first >= 0 && v.frame - 2 >= q.first && v.frame - 2 <= q.last) q.target->waitDone(v.frame - 2);   // never more than one picture ahead
        fl::SwapChain* chain = q.target->begin(v.frame);
        g.stat[P::Stat::WaitMs_] = nowMs() - t;
        if (!chain) return fail(P::Error::Graphics_, "no free picture");
        q.r->beginFrame(chain);            // "behind" is no reason not to draw: the wait above keeps the pace
        q.r->render(q.v);
        q.r->endFrame();
        q.target->submitted();
        e->flush();
        if (q.first < 0) q.first = v.frame;
        q.last = v.frame;
        const auto info = q.r->getFrameInfoHistory(1);
        g.stat[P::Stat::GraphicsMs_] = !info.empty() && info[0].gpuFrameDuration > 0 ? static_cast<double>(info[0].gpuFrameDuration) / 1e6 : 0;
        g.stat[P::Stat::Drawn_] = v.scene ? static_cast<double>(static_cast<GScene*>(v.scene->gpu)->s->getRenderableCount()) : 0;
        return 0;
    }
    int blit(View& v) override
    {
        auto& q = *static_cast<GView*>(v.gpu);
        if (!q.target || q.last < 0) return fail(P::Error::NotReady_, "nothing is drawn yet");
        const double t = nowMs();
        // the first picture is always waited for: there is no older one to show
        const long long f = q.target->blit(v.p[P::View::Delay_] < 0.5f || q.shown < 0 ? q.last : -1);
        g.stat[P::Stat::WaitMs_] += nowMs() - t;
        if (f < 0) return fail(f == -1 ? P::Error::NotReady_ : P::Error::Graphics_, f == -1 ? "no picture is finished yet" : "the picture could not be shown");
        q.shown = f;
        g.stat[P::Stat::DelayFrames_] = static_cast<double>(v.frame - f);
        return 0;
    }

    void prepare(std::function<void()> done) override
    {
        for (Scene* s : g.scenes) for (Node* n : s->draws) for (auto& m : n->mats) use(*m);
        auto count = std::make_shared<int>(1);
        const auto one = [count, done] { if (--*count == 0) done(); };
        for (auto* m : mats)
            if (m)
            {
                ++*count;
                using F = fl::UserVariantFilterBit;
                m->compile(fl::Material::CompilerPriorityQueue::HIGH, F::DIRECTIONAL_LIGHTING | F::DYNAMIC_LIGHTING | F::SHADOW_RECEIVER | F::SKINNING | F::VSM | F::FOG | F::SSR, nullptr, [one](fl::Material*) { one(); });
            }
        e->flush();
        one();
    }
    void tick() override { e->pumpMessageQueues(); }
};
}  // namespace

Backend* makeFilament(std::string& error)
{
    auto* b = new FilamentBackend;
    if (b->start(error)) return b;
    delete b;
    return nullptr;
}
}  // namespace r3
