// What GameMaker calls (declared by extgen). Everything comes in and goes out in GameMaker's axes, degrees and colours here.
#include "GMRender3DInternal_native.h"
#include "r3_web.h"
#include "r3_core.h"

#include <atomic>
#include <mutex>
#include <thread>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#undef near
#undef far
#endif

namespace r3
{
Backend* makeFilament(std::string& error);   // src/filament; nullptr when this build has none
bool filamentPossible();
void setGraphics(void* device, void* context);
#if defined(__ANDROID__)
std::vector<std::uint8_t> readAsset(const std::string& path);
#endif
#ifndef R3_FILAMENT
Backend* makeFilament(std::string& error) { error = "this platform has only the light path"; return nullptr; }
bool filamentPossible() { return false; }
void setGraphics(void*, void*) {}
#endif
}  // namespace r3

using namespace r3;
using Str = std::string_view;
using Buf = gm::wire::GMBuffer;
using Fn = gm::wire::GMFunction;
namespace E = r3::P::Error;
namespace K = r3::P::Kind;

namespace
{
std::vector<std::uint8_t> readDisk(const std::string& path)
{
    std::vector<std::uint8_t> d;
#ifdef _WIN32
    const int n = MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, nullptr, 0);
    std::wstring w(static_cast<std::size_t>(std::max(n, 1)), L'\0');
    MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, w.data(), n);
    std::FILE* f = nullptr;
    if (_wfopen_s(&f, w.c_str(), L"rb")) f = nullptr;
#else
    std::FILE* f = std::fopen(path.c_str(), "rb");
#endif
#if defined(__ANDROID__)
    if (!f) return readAsset(path);
#endif
    if (!f) return d;
    std::fseek(f, 0, SEEK_END);
    const long size = std::ftell(f);
    std::fseek(f, 0, SEEK_SET);
    if (size > 0) { d.resize(static_cast<std::size_t>(size)); if (std::fread(d.data(), 1, d.size(), f) != d.size()) d.clear(); }
    std::fclose(f);
    return d;
}

const char* const kNames[] = {"nothing", "scene", "view", "model", "node", "material", "mesh", "texture"};
template <class T> T* need(double h, int kind)
{
    if (!g.ready) { fail(E::NotReady_, "render3d_init has not been called"); return nullptr; }
    Obj* o = handleGet(h);
    if (!o) { fail(E::InvalidHandle_, std::string("this ") + kNames[kind] + " does not exist (any more)"); return nullptr; }
    if (o->kind != kind) { fail(E::WrongKind_, std::string("a ") + kNames[kind] + " is needed, this is a " + kNames[o->kind]); return nullptr; }
    return static_cast<T*>(o);
}
template <class T> std::shared_ptr<T> shared(double h, int kind) { return need<T>(h, kind) ? std::static_pointer_cast<T>(handleShared(h)) : nullptr; }
bool ready() { if (!g.ready) fail(E::NotReady_, "render3d_init has not been called"); return g.ready; }
bool finite(std::initializer_list<double> v) { for (double x : v) if (!std::isfinite(x) || std::fabs(x) > 1e15) { fail(E::InvalidArgument_, "a number is not a number, or far too big"); return false; } return true; }
bool within(int v, int n, const char* what) { if (v >= 0 && v < n) return true; fail(E::InvalidArgument_, std::string(what) + " " + std::to_string(v) + " does not exist"); return false; }
std::uint8_t* bytes(Buf& b, int offset, std::uint64_t n)
{
    if (offset < 0) { fail(E::InvalidArgument_, "the offset is below 0"); return nullptr; }
    if (!b.data() || static_cast<std::uint64_t>(offset) + n > b.length())
    {
        fail(E::BufferTooSmall_, std::to_string(n) + " bytes are needed from " + std::to_string(offset) + " on, the buffer has " + std::to_string(b.length()));
        return nullptr;
    }
    std::uint8_t* d = static_cast<std::uint8_t*>(b.data()) + offset;
    webReading(d, static_cast<std::size_t>(n));
    return d;
}
std::uint32_t bits(double m) { return std::isfinite(m) ? static_cast<std::uint32_t>(static_cast<std::int64_t>(m)) : 0xffffffffu; }
gm_structs::Render3DBounds boxOut(const Box& b) { return b.empty() ? gm_structs::Render3DBounds{} : gm_structs::Render3DBounds{b.lo.x, b.lo.z, b.lo.y, b.hi.x, b.hi.z, b.hi.y}; }
Node* parentOf(Scene* s, double parent, bool& good)
{
    good = true;
    if (parent == 0) return nullptr;
    Node* p = need<Node>(parent, K::Node_);
    good = p != nullptr;
    if (p && p->scene != s) { fail(E::InvalidArgument_, "the parent is in another scene"); good = false; }
    return p;
}
template <class F> void below(Node* n, F f) { f(n); for (Node* c : n->children) below(c, f); }

// ---- loading beside the game
struct Job { std::shared_ptr<Model> model; std::string error, path; Fn done; std::atomic<bool> ready{false}; std::thread thread; };
std::vector<std::unique_ptr<Job>> g_jobs;
std::vector<std::weak_ptr<Material>> g_scroll;
void finishJobs()
{
    for (std::size_t i = 0; i < g_jobs.size();)
    {
        if (!g_jobs[i]->ready) { ++i; continue; }
        auto j = std::move(g_jobs[i]);
        g_jobs.erase(g_jobs.begin() + static_cast<std::ptrdiff_t>(i));
        if (j->thread.joinable()) j->thread.join();
        if (j->model) registerModel(j->model);
        j->done.call(j->model ? j->model->handle : 0.0, j->error);
    }
}
double loadModel(const std::string& path, const std::uint8_t* d, std::size_t n)
{
    std::string why;
    auto m = loadModelData(path, d, n, why);
    if (!m) { fail(why.find("can't open") != std::string::npos ? E::NotFound_ : E::InvalidData_, why); return 0; }
    registerModel(m);
    return m->handle;
}
double give(const std::shared_ptr<Mesh>& m) { return handleNew(m); }
bool size(double v) { if (std::isfinite(v) && v > 0 && v < 1e7) return true; fail(E::InvalidArgument_, "a size has to be more than 0"); return false; }
int steps(int s, int low, int usual) { return s <= 0 ? usual : std::clamp(s, low, 512); }
}  // namespace

// ================================================================================================================ system
std::int32_t __render3d_set_graphics(std::int64_t device, std::int64_t context) { setGraphics(reinterpret_cast<void*>(device), reinterpret_cast<void*>(context)); return 0; }
std::int32_t __render3d_set_files(Str work, Str save)
{
    const auto folder = [](Str s) { std::string r(s); if (!r.empty() && r.back() != '/' && r.back() != '\\') r += '/'; return r; };
    g.files = {folder(work), folder(save), readDisk};
    return 0;
}
bool __render3d_supports(std::int32_t path) { return path == P::Path::Light_ || path == P::Path::Best_ || (path == P::Path::Filament_ && filamentPossible()); }
std::int32_t __render3d_init(std::int32_t path)
{
    if (g.ready) return fail(E::InvalidArgument_, "render3d_init was already called: render3d_shutdown first");
    if (!within(path, 3, "this path")) return g.errorCode;
    g.back = nullptr;
    if (path != P::Path::Light_)
    {
        std::string why;
        g.back = makeFilament(why);
        if (!g.back && path == P::Path::Filament_) return fail(filamentPossible() ? E::Graphics_ : E::NotSupported_, why);
        if (!g.back) fail(E::Graphics_, why);   // to be read, though the light path takes over
    }
    g.path = g.back ? P::Path::Filament_ : P::Path::Light_;
    if (!g.back) g.back = makeLight();
    g.ready = true;
    g.clock = 0;
    return 0;
}
std::int32_t render3d_shutdown()
{
    if (!g.ready) return 0;
    for (auto& j : g_jobs) if (j->thread.joinable()) j->thread.join();
    g_jobs.clear();
    g_scroll.clear();
    while (!g.views.empty()) __render3d_view_destroy(g.views.back()->handle);
    while (!g.scenes.empty()) render3d_scene_destroy(g.scenes.back()->handle);
    handleClear();
    delete g.back;
    g.back = nullptr;
    g.ready = false;
    return 0;
}
bool render3d_is_ready() { return g.ready; }
std::int32_t render3d_get_path() { return g.path; }
std::string render3d_get_version() { return kVersion; }
std::string render3d_get_card() { return !ready() ? "" : g.back ? g.back->card() : "GameMaker's shaders"; }
std::string render3d_last_error() { return g.error; }
std::int32_t render3d_last_error_code() { return g.errorCode; }
bool render3d_is_valid(double h) { return handleGet(h) != nullptr; }
std::int32_t render3d_handle_kind(double h) { const Obj* o = handleGet(h); return o ? o->kind : 0; }
std::int32_t render3d_update(double seconds)
{
    if (!ready()) return E::NotReady_;
    if (!finite({seconds})) return g.errorCode;
    if (seconds < 0) return fail(E::InvalidArgument_, "the seconds are below 0");
    finishJobs();
    namespace M = P::MaterialParam;
    for (auto& w : g_scroll)
        if (auto m = w.lock())
        {
            for (int i = 0; i < 2; ++i) m->uvAdd[i] = static_cast<float>(std::fmod(m->uvAdd[i] + m->p[M::ScrollX_ + i] * seconds, 1.0));
            ++m->version;
        }
    update(seconds);
    return 0;
}
double render3d_get_stat(std::int32_t s) { if (!within(s, 9, "this value")) return 0; return s == P::Stat::Nodes_ ? g.nodes : g.stat[s]; }
std::int32_t render3d_prepare(const std::optional<Fn>& callback)
{
    if (!ready()) return E::NotReady_;
    const Fn f = callback.value_or(Fn());
    const auto done = [f] { if (f) f.call(); };
    if (g.back) { for (Scene* s : g.scenes) flush(s); g.back->prepare(done); }
    else done();
    return 0;
}

// ================================================================================================================ scenes
double render3d_scene_create()
{
    if (!ready()) return 0;
    auto s = std::make_shared<Scene>();
    s->kind = K::Scene_;
    skyFromColors(s->sky, color(0xE08F4D), color(0xF7E6D8), color(0x5A6670));
    Scene* p = s.get();
    handleNew(std::move(s));
    g.scenes.push_back(p);
    if (g.back) g.back->sceneNew(*p);
    return p->handle;
}
std::int32_t render3d_scene_destroy(double scene)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    if (!s) return g.errorCode;
    for (View* v : g.views) if (v->scene == s) { v->scene = nullptr; ++v->version; }
    while (!s->roots.empty()) nodeDestroy(s->roots.back());
    if (g.back) g.back->sceneGone(*s);
    g.scenes.erase(std::remove(g.scenes.begin(), g.scenes.end(), s), g.scenes.end());
    handleFree(scene);
    return 0;
}
std::int32_t render3d_scene_set(double scene, std::int32_t p, double v)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    if (!s || !within(p, 4, "this sky value") || !finite({v})) return g.errorCode;
    s->p[p] = static_cast<float>(p == P::Sky::Strength_ ? std::max(v, 0.0) : p == P::Sky::Blur_ ? std::clamp(v, 0.0, 1.0) : v);
    ++s->skyParams;
    return 0;
}
double render3d_scene_get(double scene, std::int32_t p) { Scene* s = need<Scene>(scene, K::Scene_); return s && within(p, 4, "this sky value") ? s->p[p] : 0; }
std::int32_t render3d_scene_set_sky_colors(double scene, double top, double horizon, double ground)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    if (!s || !finite({top, horizon, ground})) return g.errorCode;
    skyFromColors(s->sky, color(top), color(horizon), color(ground));
    return 0;
}
namespace
{
int loadSky(Scene* s, const std::uint8_t* d, std::size_t n)
{
    return skyFromPicture(s->sky, d, n) ? 0 : fail(E::InvalidData_, "this is no .hdr, .png or .jpg picture");
}
}  // namespace
std::int32_t render3d_scene_load_sky(double scene, Str path)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    if (!s) return g.errorCode;
    const auto d = readFile(std::string(path));
    if (d.empty()) return fail(E::NotFound_, "can't open " + std::string(path));
    return loadSky(s, d.data(), d.size());
}
std::int32_t render3d_scene_load_sky_buffer(double scene, Buf b, std::int32_t offset, std::int32_t size)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    const std::uint8_t* d = s ? bytes(b, offset, static_cast<std::uint64_t>(std::max(size, 0))) : nullptr;
    return d ? loadSky(s, d, static_cast<std::size_t>(std::max(size, 0))) : g.errorCode;
}
namespace
{
std::optional<gm_structs::Render3DHit> rayOut(Scene* s, V3 o, V3 d, double far, double mask)
{
    Hit h;
    if (length(d) < 1e-12f) { fail(E::InvalidArgument_, "the ray has no direction"); return std::nullopt; }
    if (!raycast(s, o, d, far > 0 ? static_cast<float>(far) : 1e30f, bits(mask), h)) return std::nullopt;
    const Node* root = h.node->inst && h.node->inst->root ? h.node->inst->root : h.node;
    return gm_structs::Render3DHit{h.node->handle, root->handle, h.distance, h.at.x, h.at.z, h.at.y, h.normal.x, h.normal.z, h.normal.y, h.u, h.v, h.part, h.triangle};
}
}  // namespace
std::optional<gm_structs::Render3DHit> render3d_scene_raycast(double scene, double x, double y, double z, double dx, double dy, double dz, double distance, double mask)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    if (!s || !finite({x, y, z, dx, dy, dz})) return std::nullopt;
    return rayOut(s, gmv(x, y, z), gmv(dx, dy, dz), distance, mask);
}

// ================================================================================================================ models
double render3d_model_load(Str path) { return ready() ? loadModel(std::string(path), nullptr, 0) : 0; }
double render3d_model_load_buffer(Buf b, std::int32_t offset, std::int32_t size)
{
    if (!ready()) return 0;
    const std::uint8_t* d = bytes(b, offset, static_cast<std::uint64_t>(std::max(size, 0)));
    return d ? loadModel("", d, static_cast<std::size_t>(std::max(size, 0))) : 0;
}
std::int32_t render3d_model_load_async(Str path, const Fn& callback)
{
    if (!ready()) return E::NotReady_;
    g_jobs.push_back(std::make_unique<Job>());
    Job* j = g_jobs.back().get();
    j->path = std::string(path);
    j->done = callback;
    const auto work = [j] {
        j->model = loadModelData(j->path, nullptr, 0, j->error);
        if (!j->model && j->error.empty()) j->error = "can't read " + j->path;
        j->ready = true;
    };
#ifdef __EMSCRIPTEN__
    work();
#else
    j->thread = std::thread(work);
#endif
    return 0;
}
std::int32_t render3d_model_destroy(double model)
{
    auto m = shared<Model>(model, K::Model_);
    if (!m) return g.errorCode;
    for (auto& x : m->meshes) handleFree(x->handle);
    for (auto& x : m->materials) handleFree(x->handle);
    for (auto& x : m->textures) if (x) handleFree(x->handle);
    handleFree(model);
    return 0;
}
std::optional<gm_structs::Render3DModelInfo> render3d_model_get_info(double model)
{
    Model* m = need<Model>(model, K::Model_);
    if (!m) return std::nullopt;
    int bones = 0, morphs = 0;
    for (const auto& s : m->data.skins) bones += static_cast<int>(s.joints.size());
    for (const auto& x : m->meshes) morphs = std::max(morphs, static_cast<int>(x->morphRest.size()));
    const auto n = [](const auto& v) { return static_cast<std::int32_t>(v.size()); };
    return gm_structs::Render3DModelInfo{n(m->data.nodes), n(m->meshes), n(m->materials), n(m->textures), n(m->data.animations), bones, morphs, n(m->data.lights), n(m->data.cameras), m->vertices, m->triangles};
}
std::optional<gm_structs::Render3DBounds> render3d_model_get_bounds(double model) { Model* m = need<Model>(model, K::Model_); if (!m) return std::nullopt; return boxOut(m->box); }
namespace { const gltfx::Animation* clipOf(double model, int c) { Model* m = need<Model>(model, K::Model_); return m && within(c, static_cast<int>(m->data.animations.size()), "clip") ? &m->data.animations[static_cast<std::size_t>(c)] : nullptr; } }
std::string render3d_model_get_clip_name(double model, std::int32_t clip) { const auto* c = clipOf(model, clip); return c ? c->name : ""; }
double render3d_model_get_clip_seconds(double model, std::int32_t clip) { const auto* c = clipOf(model, clip); return c ? static_cast<double>(c->duration - c->start) : 0; }
std::int32_t render3d_model_find_clip(double model, Str name)
{
    Model* m = need<Model>(model, K::Model_);
    if (!m) return -1;
    for (std::size_t i = 0; i < m->data.animations.size(); ++i) if (m->data.animations[i].name == name) return static_cast<std::int32_t>(i);
    fail(E::NotFound_, "no clip " + std::string(name));
    return -1;
}
double render3d_model_get_material(double model, std::int32_t i) { Model* m = need<Model>(model, K::Model_); return m && within(i, static_cast<int>(m->materials.size()), "material") ? m->materials[static_cast<std::size_t>(i)]->handle : 0; }
double render3d_model_find_material(double model, Str name)
{
    Model* m = need<Model>(model, K::Model_);
    if (!m) return 0;
    for (const auto& x : m->materials) if (x->name == name) return x->handle;
    fail(E::NotFound_, "no material " + std::string(name));
    return 0;
}

// ================================================================================================================ meshes
double render3d_mesh_create_box(double x, double y, double z) { return ready() && size(x) && size(y) && size(z) ? give(makeBox(gmv(x, y, z))) : 0; }
double render3d_mesh_create_sphere(double r, std::int32_t s) { return ready() && size(r) ? give(makeSphere(static_cast<float>(r), steps(s, 4, 32))) : 0; }
double render3d_mesh_create_plane(double x, double y, double ru, double rv, std::int32_t parts) { return ready() && size(x) && size(y) && finite({ru, rv}) ? give(makePlane(static_cast<float>(x), static_cast<float>(y), static_cast<float>(ru), static_cast<float>(rv), steps(parts, 1, 1))) : 0; }
double render3d_mesh_create_cylinder(double r0, double r1, double h, std::int32_t s)
{
    if (!ready() || !size(h) || !size(std::max(r0, r1)) || !finite({r0, r1})) return 0;
    return give(makeCylinder(static_cast<float>(std::max(r0, 0.0)), static_cast<float>(std::max(r1, 0.0)), static_cast<float>(h), steps(s, 3, 32)));
}
double render3d_mesh_create_capsule(double r, double h, std::int32_t s) { return ready() && size(r) && size(h) ? give(makeCapsule(static_cast<float>(r), static_cast<float>(h), steps(s, 4, 32))) : 0; }
double render3d_mesh_create_torus(double r, double t, std::int32_t s) { return ready() && size(r) && size(t) ? give(makeTorus(static_cast<float>(r), static_cast<float>(t), steps(s, 4, 48))) : 0; }
double render3d_mesh_create_buffer(Buf vb, std::int32_t offset, std::int32_t count, std::int32_t format, Buf ib, std::int32_t iOffset, std::int32_t iCount, std::int32_t iType)
{
    if (!ready() || !within(iType, 3, "index type")) return 0;
    if (!(format & P::Vertex::Position_) || format > 63 || count < 3) { fail(E::InvalidArgument_, "a mesh needs positions and 3 corners"); return 0; }
    const std::uint8_t* v = bytes(vb, offset, static_cast<std::uint64_t>(count) * static_cast<std::uint64_t>(vertexBytes(format)));
    const std::uint8_t* i = nullptr;
    if (v && iType && !(i = bytes(ib, iOffset, static_cast<std::uint64_t>(std::max(iCount, 0)) * (iType == P::Index::U16_ ? 2u : 4u)))) return 0;
    if (!v) return 0;
    auto m = std::make_shared<Mesh>();
    m->kind = K::Mesh_;
    if (meshFromVertices(*m, v, count, format, i, iCount, iType)) return 0;
    return give(m);
}
std::int32_t render3d_mesh_update(double mesh, Buf vb, std::int32_t offset)
{
    Mesh* m = need<Mesh>(mesh, K::Mesh_);
    if (!m) return g.errorCode;
    if (!m->format) return fail(E::InvalidArgument_, "only meshes of render3d_mesh_create_buffer can get new corners");
    const int n = m->parts[0].vertices();
    const std::uint8_t* v = bytes(vb, offset, static_cast<std::uint64_t>(n) * static_cast<std::uint64_t>(vertexBytes(m->format)));
    if (!v) return g.errorCode;
    meshFromVertices(*m, v, n, m->format, nullptr, 0, 0);
    for (Part& p : m->parts) p.even.clear();
    for (Scene* s : g.scenes) for (Node* d : s->draws) if (d->mesh.get() == m) nodeTouch(d);   // its box is another one
    return 0;
}
std::int32_t render3d_mesh_destroy(double mesh) { if (!need<Mesh>(mesh, K::Mesh_)) return g.errorCode; handleFree(mesh); return 0; }
std::optional<gm_structs::Render3DBounds> render3d_mesh_get_bounds(double mesh) { Mesh* m = need<Mesh>(mesh, K::Mesh_); if (!m) return std::nullopt; return boxOut(m->box); }

// ================================================================================================================ nodes
double render3d_node_create(double scene, double parent)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    bool good = false;
    Node* p = s ? parentOf(s, parent, good) : nullptr;
    return good ? nodeNew(s, p)->handle : 0;
}
double render3d_node_create_model(double scene, double model)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    auto m = s ? shared<Model>(model, K::Model_) : nullptr;
    return m ? instantiate(s, m)->handle : 0;
}
namespace
{
Node* meshNode(Scene* s, const std::shared_ptr<Mesh>& m, const std::shared_ptr<Material>& mat)
{
    Node* n = nodeNew(s, nullptr);
    nodeSetMesh(n, m, std::vector<std::shared_ptr<Material>>(m->parts.size(), mat));
    return n;
}
}  // namespace
double render3d_node_create_mesh(double scene, double mesh, double material)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    auto m = s ? shared<Mesh>(mesh, K::Mesh_) : nullptr;
    auto x = m && material != 0 ? shared<Material>(material, K::Material_) : nullptr;
    return m && (x || material == 0) ? meshNode(s, m, x)->handle : 0;
}
double render3d_node_create_light(double scene, std::int32_t kind)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    if (!s || !within(kind, 3, "this kind of light")) return 0;
    Node* n = nodeNew(s, nullptr);
    n->light = std::make_unique<Light>();
    n->light->type = kind;
    namespace L = P::LightParam;
    float* p = n->light->p;
    p[L::Strength_] = kind == P::Light::Sun_ ? 3.f : kind == P::Light::Point_ ? 100.f : 200.f;
    p[L::Radius_] = kind == P::Light::Sun_ ? 0.53f : 0.05f;
    p[L::ShadowSize_] = kind == P::Light::Sun_ ? 2048.f : 1024.f;
    n->r = turn({1, 0, 0}, -kPi / 2);   // it shines down
    if (kind == P::Light::Sun_) n->r = turn({0, 1, 0}, 0.6f) * turn({1, 0, 0}, -0.9f);
    n->sceneIndex = static_cast<int>(s->lights.size());
    s->lights.push_back(n);
    if (g.back) g.back->nodeNew(*n);
    return n->handle;
}
std::int32_t render3d_node_create_many(double scene, double source, double material, std::int32_t count, Buf handles, std::int32_t offset)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    if (!s) return g.errorCode;
    if (count < 0 || count > 1000000) return fail(E::InvalidArgument_, "the count has to be 0 to 1000000");
    std::uint8_t* out = bytes(handles, offset, static_cast<std::uint64_t>(count) * 8);
    if (!out) return g.errorCode;
    const ObjP& o = handleShared(source);
    auto x = material != 0 ? shared<Material>(material, K::Material_) : nullptr;
    if (material != 0 && !x) return g.errorCode;
    if (!o || (o->kind != K::Model_ && o->kind != K::Mesh_)) return fail(o ? E::WrongKind_ : E::InvalidHandle_, "the source has to be a model or a mesh");
    const ObjP keep = o;
    for (int i = 0; i < count; ++i)
    {
        Node* n = keep->kind == K::Model_ ? instantiate(s, std::static_pointer_cast<Model>(keep)) : meshNode(s, std::static_pointer_cast<Mesh>(keep), x);
        if (x && keep->kind == K::Model_) below(n, [&](Node* c) { for (std::size_t k = 0; k < c->mats.size(); ++k) { c->mats[k] = x; if (g.back) g.back->nodeMaterial(*c, static_cast<int>(k)); } });
        std::memcpy(out + i * 8, &n->handle, 8);
    }
    webWritten(out, static_cast<std::size_t>(count) * 8);
    return count;
}
std::int32_t render3d_node_destroy(double node) { Node* n = need<Node>(node, K::Node_); if (!n) return g.errorCode; nodeDestroy(n); return 0; }
#define NODE(...) Node* n = need<Node>(node, K::Node_); if (!n || !finite({__VA_ARGS__})) return g.errorCode;
namespace { int moved(Node* n) { n->matrixLocal = false; nodeTouch(n); return 0; } }
std::int32_t render3d_node_set_position(double node, double x, double y, double z)
{
    NODE(x, y, z)
    n->t = gmv(x, y, z);
    if (n->matrixLocal) { n->local.col(3, n->t); nodeTouch(n); return 0; }
    return moved(n);
}
std::int32_t render3d_node_set_rotation(double node, double x, double y, double z) { NODE(x, y, z) n->r = fromAngles(x, y, z); return moved(n); }
std::int32_t render3d_node_set_quaternion(double node, double x, double y, double z, double w) { NODE(x, y, z, w) n->r = gmq(x, y, z, w); return moved(n); }
std::int32_t render3d_node_set_scale(double node, double x, double y, double z) { NODE(x, y, z) n->s = gmv(x, y, z); return moved(n); }
std::int32_t render3d_node_set_transform(double node, double x, double y, double z, double rx, double ry, double rz, double sx, double sy, double sz)
{
    NODE(x, y, z, rx, ry, rz, sx, sy, sz)
    n->t = gmv(x, y, z); n->r = fromAngles(rx, ry, rz); n->s = gmv(sx, sy, sz);
    return moved(n);
}
std::int32_t render3d_node_look_at(double node, double x, double y, double z)
{
    NODE(x, y, z)
    const V3 dir = gmv(x, y, z) - worldOf(n).col(3);
    if (length(dir) < 1e-6f) return fail(E::InvalidArgument_, "the place is where the node is");
    const V3 f = normal(dir) * (n->light || (n->inst && n->instNode >= 0 && n->inst->model->data.nodes[static_cast<std::size_t>(n->instNode)].camera >= 0) ? -1.f : 1.f);
    const V3 side = normal(cross(std::fabs(f.y) > 0.9999f ? V3{0, 0, -1} : V3{0, 1, 0}, f));
    Q q = rotationOf(side, cross(f, side), f);
    if (n->parent) { V3 t, s; Q r; takeApart(worldOf(n->parent), t, r, s); q = r.inverse() * q; }
    n->r = normal(q);
    return moved(n);
}
std::int32_t render3d_node_set_extra_rotation(double node, double x, double y, double z) { NODE(x, y, z) n->extra = fromAngles(x, y, z); n->hasExtra = x != 0 || y != 0 || z != 0; nodeTouch(n); return 0; }
namespace
{
void setMotion(Node* n, V3 speed, V3 spin)
{
    n->speed = speed; n->spin = spin;
    const bool on = length(speed) > 0 || length(spin) > 0;
    if (on && !n->moves) n->scene->movers.push_back(n);
    if (!on && n->moves) n->scene->movers.erase(std::remove(n->scene->movers.begin(), n->scene->movers.end(), n), n->scene->movers.end());
    n->moves = on;
}
V3 spinIn(double x, double y, double z) { return {rad(x), rad(z), rad(y)}; }   // angles grow the other way in GameMaker, and the swap of y and z turns them round once more
}  // namespace
std::int32_t render3d_node_set_motion(double node, double x, double y, double z, double sx, double sy, double sz)
{
    NODE(x, y, z, sx, sy, sz)
    setMotion(n, gmv(x, y, z), spinIn(sx, sy, sz));
    return 0;
}
std::int32_t render3d_node_set(double node, std::int32_t p, double v)
{
    NODE(v)
    namespace N = P::Node;
    const float f = static_cast<float>(v);
    const int axis[3] = {0, 2, 1};
    if (p >= N::X_ && p <= N::Z_) { n->t[axis[p]] = f; if (n->matrixLocal) { n->local.col(3, n->t); nodeTouch(n); return 0; } return moved(n); }
    if (p >= N::RotationX_ && p <= N::RotationZ_) { double r[3]; toAngles(n->r, r[0], r[1], r[2]); r[p - N::RotationX_] = v; n->r = fromAngles(r[0], r[1], r[2]); return moved(n); }
    if (p >= N::ScaleX_ && p <= N::ScaleZ_) { n->s[axis[p - N::ScaleX_]] = f; return moved(n); }
    const bool on = v >= 0.5;
    switch (p)
    {
        case N::Visible_: n->visible = on; break;
        case N::CastShadow_: n->cast = on; break;
        case N::ReceiveShadow_: n->receive = on; break;
        case N::Pickable_: n->pickable = on; break;
        case N::Mask_: n->mask = bits(v); break;
        case N::User_: n->user = v; return 0;
        default: return fail(E::InvalidArgument_, "this value can't be set");
    }
    nodeTouch(n);
    return 0;
}
double render3d_node_get(double node, std::int32_t p)
{
    Node* n = need<Node>(node, K::Node_);
    if (!n) return 0;
    namespace N = P::Node;
    const int axis[3] = {0, 2, 1};
    if (p >= N::X_ && p <= N::Z_) return n->t[axis[p]];
    if (p >= N::RotationX_ && p <= N::RotationZ_) { double r[3]; toAngles(n->r, r[0], r[1], r[2]); return r[p - N::RotationX_]; }
    if (p >= N::ScaleX_ && p <= N::ScaleZ_) return n->s[axis[p - N::ScaleX_]];
    if (p >= N::WorldX_ && p <= N::WorldZ_) return worldOf(n).col(3)[axis[p - N::WorldX_]];
    switch (p)
    {
        case N::Visible_: return n->visible;
        case N::CastShadow_: return n->cast;
        case N::ReceiveShadow_: return n->receive;
        case N::Pickable_: return n->pickable;
        case N::Mask_: { std::uint32_t m = 1; for (Node* q = n; q; q = q->parent) if (q->mask) { m = q->mask; break; } return m; }
        case N::User_: return n->user;
        default: fail(E::InvalidArgument_, "this value does not exist"); return 0;
    }
}
std::optional<gm_structs::Render3DVector> render3d_node_to_world(double node, double x, double y, double z)
{
    Node* n = need<Node>(node, K::Node_);
    if (!n || !finite({x, y, z})) return std::nullopt;
    const V3 p = worldOf(n).point(gmv(x, y, z));
    return gm_structs::Render3DVector{p.x, p.z, p.y};
}
std::int32_t render3d_node_set_parent(double node, double parent, bool keep)
{
    NODE(parent)
    bool good = false;
    Node* p = parentOf(n->scene, parent, good);
    if (!good) return g.errorCode;
    for (Node* q = p; q; q = q->parent) if (q == n) return fail(E::InvalidArgument_, "a node can't be below itself");
    if (n->inst && n->inst->root != n) return fail(E::InvalidArgument_, "parts of a model stay in it");
    const M4 w = worldOf(n);
    auto& from = n->parent ? n->parent->children : n->scene->roots;
    from.erase(std::remove(from.begin(), from.end(), n), from.end());
    n->parent = p;
    (p ? p->children : n->scene->roots).push_back(n);
    if (keep) setLocal(n, p ? inverse(worldOf(p)) * w : w);
    nodeTouch(n);
    return 0;
}
double render3d_node_get_parent(double node) { Node* n = need<Node>(node, K::Node_); return n && n->parent ? n->parent->handle : 0; }
double render3d_node_get_scene(double node) { const Node* n = need<Node>(node, K::Node_); return n ? n->scene->handle : 0; }
std::int32_t render3d_node_count_children(double node) { Node* n = need<Node>(node, K::Node_); return n ? static_cast<std::int32_t>(n->children.size()) : 0; }
double render3d_node_get_child(double node, std::int32_t i) { Node* n = need<Node>(node, K::Node_); return n && within(i, static_cast<int>(n->children.size()), "child") ? n->children[static_cast<std::size_t>(i)]->handle : 0; }
double render3d_node_find(double node, Str name)
{
    Node* n = need<Node>(node, K::Node_);
    if (!n) return 0;
    std::vector<Node*> level = n->children;   // the nearest one
    for (std::size_t i = 0; i < level.size(); ++i)
    {
        if (level[i]->name == name) return level[i]->handle;
        level.insert(level.end(), level[i]->children.begin(), level[i]->children.end());
    }
    fail(E::NotFound_, "no node " + std::string(name));
    return 0;
}
std::string render3d_node_get_name(double node) { Node* n = need<Node>(node, K::Node_); return n ? n->name : ""; }
std::int32_t render3d_node_set_name(double node, Str name) { NODE(0) n->name = std::string(name); return 0; }
std::optional<gm_structs::Render3DBounds> render3d_node_get_bounds(double node)
{
    Node* n = need<Node>(node, K::Node_);
    if (!n) return std::nullopt;
    flush(n->scene);
    return boxOut(boundsOf(n));
}
std::int32_t render3d_node_set_material(double node, std::int32_t part, double material)
{
    NODE(material)
    auto x = material != 0 ? shared<Material>(material, K::Material_) : plainMaterial();
    if (!x) return g.errorCode;
    if (part >= 0)
    {
        if (!within(part, static_cast<int>(n->mats.size()), "part")) return g.errorCode;
        n->mats[static_cast<std::size_t>(part)] = x;
        if (g.back) g.back->nodeMaterial(*n, part);
        return 0;
    }
    below(n, [&](Node* c) { for (std::size_t k = 0; k < c->mats.size(); ++k) { c->mats[k] = x; if (g.back) g.back->nodeMaterial(*c, static_cast<int>(k)); } });
    return 0;
}
double render3d_node_get_material(double node, std::int32_t part) { Node* n = need<Node>(node, K::Node_); return n && within(part, static_cast<int>(n->mats.size()), "part") ? n->mats[static_cast<std::size_t>(part)]->handle : 0; }
std::int32_t render3d_node_set_morph(double node, std::int32_t i, double weight)
{
    NODE(weight)
    bool any = false;
    below(n, [&](Node* c) { if (i >= 0 && static_cast<std::size_t>(i) < c->morph.size()) { c->morph[static_cast<std::size_t>(i)] = static_cast<float>(weight); c->morphDirty = any = true; } });
    return any ? 0 : fail(E::NotFound_, "no morph target " + std::to_string(i));
}
std::int32_t render3d_node_find_morph(double node, Str name)
{
    Node* n = need<Node>(node, K::Node_);
    int found = -1;
    if (n) below(n, [&](Node* c) { if (c->mesh && found < 0) for (std::size_t i = 0; i < c->mesh->morphNames.size(); ++i) if (c->mesh->morphNames[i] == name) { found = static_cast<int>(i); break; } });
    if (n && found < 0) fail(E::NotFound_, "no morph target " + std::string(name));
    return found;
}
namespace
{
const int kFloats[6] = {16, 12, 3, 7, 9, 10};
Node* nodeAt(const std::uint8_t* h, int i)
{
    double v;
    std::memcpy(&v, h + i * 8, 8);
    Obj* o = handleGet(v);
    return o && o->kind == K::Node_ ? static_cast<Node*>(o) : nullptr;
}
}  // namespace
std::int32_t render3d_nodes_set_transforms(Buf handles, std::int32_t hOffset, std::int32_t count, Buf buffer, std::int32_t offset, std::int32_t stride, std::int32_t layout, std::int32_t space)
{
    if (!ready() || !within(layout, 6, "layout") || !within(space, 3, "space")) return g.errorCode;
    const int nf = kFloats[layout];
    if (stride == 0) stride = nf * 4;
    if (count < 0 || stride < nf * 4) return fail(E::InvalidArgument_, "the count or the stride is too small");
    if (!count) return 0;
    const std::uint8_t* h = bytes(handles, hOffset, static_cast<std::uint64_t>(count) * 8);
    const std::uint8_t* d = h ? bytes(buffer, offset, static_cast<std::uint64_t>(count - 1) * static_cast<std::uint64_t>(stride) + static_cast<std::uint64_t>(nf) * 4) : nullptr;
    if (!d) return g.errorCode;
    namespace L = P::Layout;
    int done = 0;
    for (int i = 0; i < count; ++i)
    {
        Node* n = nodeAt(h, i);
        float f[16];
        std::memcpy(f, d + static_cast<std::ptrdiff_t>(i) * stride, static_cast<std::size_t>(nf) * 4);
        bool good = n != nullptr;
        for (int k = 0; k < nf; ++k) good = good && std::isfinite(f[k]);
        if (!good) continue;
        ++done;
        const bool own = space == P::Space::Parent_ || (!n->parent && space == P::Space::World_);
        V3 t = gmv(f[0], f[1], f[2]), s = n->s;
        Q r = n->r;
        if (layout == L::Matrix_ || layout == L::Matrix3x4_)
        {
            M4 a;
            if (layout == L::Matrix_) std::memcpy(a.m, f, 64);
            else for (int c = 0; c < 4; ++c) a.col(c, {f[c * 3], f[c * 3 + 1], f[c * 3 + 2]});
            a = gmv(a);
            if (own) { setLocal(n, a); continue; }
            takeApart(a, t, r, s);
        }
        else if (layout == L::PositionQuaternion_ || layout == L::PositionQuaternionScale_) r = gmq(f[3], f[4], f[5], f[6]);
        else if (layout == L::PositionRotationScale_) { r = fromAngles(f[3], f[4], f[5]); s = gmv(f[6], f[7], f[8]); }
        if (layout == L::PositionQuaternionScale_) s = gmv(f[7], f[8], f[9]);
        if (own) { n->t = t; n->r = r; n->s = s; moved(n); continue; }
        M4 base;
        if (space == P::Space::Model_) { Node* root = n; if (n->inst && n->inst->root) root = n->inst->root; else while (root->parent) root = root->parent; base = worldOf(root); }
        if (layout == L::Position_)   // the rest stays as it is
        {
            const V3 w = base.point(t);
            n->t = n->parent ? inverse(worldOf(n->parent)).point(w) : w;
            if (n->matrixLocal) { n->local.col(3, n->t); nodeTouch(n); } else moved(n);
            continue;
        }
        const M4 w = base * place(t, r, s);
        setLocal(n, n->parent ? inverse(worldOf(n->parent)) * w : w);
    }
    return done;
}
std::int32_t render3d_nodes_set_motions(Buf handles, std::int32_t hOffset, std::int32_t count, Buf buffer, std::int32_t offset)
{
    if (!ready()) return g.errorCode;
    if (count < 0) return fail(E::InvalidArgument_, "the count is below 0");
    const std::uint8_t* h = bytes(handles, hOffset, static_cast<std::uint64_t>(count) * 8);
    const std::uint8_t* d = h ? bytes(buffer, offset, static_cast<std::uint64_t>(count) * 24) : nullptr;
    if (!d) return g.errorCode;
    int done = 0;
    for (int i = 0; i < count; ++i)
    {
        Node* n = nodeAt(h, i);
        float f[6];
        std::memcpy(f, d + i * 24, 24);
        bool good = n != nullptr;
        for (float x : f) good = good && std::isfinite(x);
        if (!good) continue;
        setMotion(n, gmv(f[0], f[1], f[2]), spinIn(f[3], f[4], f[5]));
        ++done;
    }
    return done;
}
std::int32_t render3d_nodes_write_matrices(Buf handles, std::int32_t hOffset, std::int32_t count, Buf buffer, std::int32_t offset, std::int32_t space)
{
    if (!ready() || !within(space, 3, "space")) return g.errorCode;
    if (count < 0) return fail(E::InvalidArgument_, "the count is below 0");
    const std::uint8_t* h = bytes(handles, hOffset, static_cast<std::uint64_t>(count) * 8);
    std::uint8_t* d = h ? bytes(buffer, offset, static_cast<std::uint64_t>(count) * 64) : nullptr;
    if (!d) return g.errorCode;
    int done = 0;
    for (int i = 0; i < count; ++i)
    {
        Node* n = nodeAt(h, i);
        M4 m;
        if (n)
        {
            m = worldOf(n);
            if (space == P::Space::Parent_ && n->parent) m = inverse(worldOf(n->parent)) * m;
            if (space == P::Space::Model_) { Node* root = n; if (n->inst && n->inst->root) root = n->inst->root; else while (root->parent) root = root->parent; m = inverse(worldOf(root)) * m; }
            ++done;
        }
        m = gmv(m);
        std::memcpy(d + i * 64, m.m, 64);
    }
    webWritten(d, static_cast<std::size_t>(count) * 64);
    return done;
}

// ================================================================================================================ animation
namespace
{
Instance* instOf(double node)
{
    Node* n = need<Node>(node, K::Node_);
    if (!n) return nullptr;
    if (!n->inst) { fail(E::WrongKind_, "this node is no model"); return nullptr; }
    return n->inst.get();
}
double clipLen(const Instance& in, int c) { if (c < 0) return 0; const auto& a = in.model->data.animations[static_cast<std::size_t>(c)]; return static_cast<double>(a.duration - a.start); }
}  // namespace
std::int32_t render3d_anim_play(double node, std::int32_t clip, bool loop, double speed, double fade)
{
    Instance* in = instOf(node);
    if (!in || !within(clip, static_cast<int>(in->model->data.animations.size()), "clip") || !finite({speed, fade})) return g.errorCode;
    in->fromClip = -1;
    if (fade > 0 && in->clip >= 0) { in->fromClip = in->clip; in->fromTime = in->time; in->fromSpeed = in->playing ? in->speed : 0; in->fromLoop = in->loop; in->fade = in->fadeLeft = fade; }
    in->clip = clip; in->loop = loop; in->speed = speed; in->time = speed < 0 ? clipLen(*in, clip) : 0; in->playing = in->changed = true;
    return 0;
}
std::int32_t render3d_anim_stop(double node) { Instance* in = instOf(node); if (!in) return g.errorCode; in->playing = false; in->fromClip = -1; return 0; }
std::int32_t render3d_anim_set(double node, std::int32_t p, double v)
{
    Instance* in = instOf(node);
    if (!in || !finite({v})) return g.errorCode;
    if (p == P::Anim::Time_) { in->time = v; in->changed = true; in->fromClip = -1; }
    else if (p == P::Anim::Speed_) in->speed = v;
    else if (p == P::Anim::Loop_) in->loop = v >= 0.5;
    else return fail(E::InvalidArgument_, "this value can't be set");
    return 0;
}
double render3d_anim_get(double node, std::int32_t p)
{
    Instance* in = instOf(node);
    if (!in || !within(p, 6, "this value")) return 0;
    const double v[6] = {in->time, in->speed, in->loop ? 1.0 : 0.0, static_cast<double>(in->clip), clipLen(*in, in->clip), in->playing ? 1.0 : 0.0};
    return v[p];
}
std::int32_t render3d_anim_on_end(double node, const std::optional<Fn>& callback)
{
    Instance* in = instOf(node);
    if (!in) return g.errorCode;
    if (callback && *callback) { const Fn f = *callback; in->onEnd = [f](double n, int clip) { f.call(n, static_cast<std::int32_t>(clip)); }; }
    else in->onEnd = nullptr;
    return 0;
}

// ================================================================================================================ lights
namespace
{
Node* lightOf(double node)
{
    Node* n = need<Node>(node, K::Node_);
    if (n && !n->light) { fail(E::WrongKind_, "this node is no light"); return nullptr; }
    return n;
}
}  // namespace
std::int32_t render3d_light_set(double node, std::int32_t p, double v)
{
    Node* n = lightOf(node);
    if (!n || !within(p, 10, "this light value") || !finite({v})) return g.errorCode;
    namespace L = P::LightParam;
    const double lo[10] = {0, 0, 0, 1, 0, 0, 64, 0, 0, 1}, hi[10] = {1e9, 1e6, 100, 179, 1, 1, 4096, 10, 1e6, 4};
    n->light->p[p] = static_cast<float>(std::clamp(v, lo[p], hi[p]));
    if (g.back) g.back->lightChanged(*n);
    return 0;
}
double render3d_light_get(double node, std::int32_t p) { Node* n = lightOf(node); return n && within(p, 10, "this light value") ? n->light->p[p] : 0; }
std::int32_t render3d_light_set_color(double node, double c)
{
    Node* n = lightOf(node);
    if (!n || !finite({c})) return g.errorCode;
    const V3 k = color(c);
    for (int i = 0; i < 3; ++i) n->light->color[i] = k[i];
    if (g.back) g.back->lightChanged(*n);
    return 0;
}

// ================================================================================================================ materials
double render3d_material_create(std::int32_t kind)
{
    if (!ready() || !within(kind, 5, "this kind of material")) return 0;
    auto m = std::make_shared<Material>(kind);
    m->kind = K::Material_;
    return handleNew(m);
}
double render3d_material_clone(double material)
{
    Material* a = need<Material>(material, K::Material_);
    if (!a) return 0;
    auto m = std::make_shared<Material>(*a);
    m->gpu = nullptr;
    if (m->p[P::MaterialParam::ScrollX_] != 0 || m->p[P::MaterialParam::ScrollY_] != 0) g_scroll.push_back(m);
    return handleNew(m);
}
std::int32_t render3d_material_destroy(double material) { if (!need<Material>(material, K::Material_)) return g.errorCode; handleFree(material); return 0; }
std::int32_t render3d_material_set(double material, std::int32_t p, double v)
{
    auto m = shared<Material>(material, K::Material_);
    namespace M = P::MaterialParam;
    if (!m || !within(p, 28, "this material value") || !finite({v})) return g.errorCode;
    const bool unit = p == M::Metal_ || p == M::Roughness_ || p == M::Specular_ || p == M::Alpha_ || p == M::AlphaCutoff_ || p == M::Occlusion_ || p == M::ClearCoat_ || p == M::ClearCoatRoughness_ || p == M::Transmission_;
    if (unit) v = std::clamp(v, 0.0, 1.0);
    if (p == M::AlphaMode_) v = std::clamp(std::floor(v), 0.0, 2.0);
    if (p == M::ToonSteps_) v = std::clamp(v, 2.0, 8.0);
    if (p == M::AlphaMode_ && v == 2 && m->p[p] != 2) m->p[M::DepthWrite_] = 0;
    m->p[p] = static_cast<float>(v);
    if ((p == M::ScrollX_ || p == M::ScrollY_) && v != 0)
    {
        bool have = false;
        for (auto& w : g_scroll) have |= w.lock() == m;
        if (!have) g_scroll.push_back(m);
    }
    ++m->version;
    return 0;
}
double render3d_material_get(double material, std::int32_t p) { Material* m = need<Material>(material, K::Material_); if (!m || !within(p, 28, "this material value")) return 0; const int o = p - P::MaterialParam::OffsetX_; return m->p[p] + (o == 0 || o == 1 ? m->uvAdd[o] : 0.f); }
std::int32_t render3d_material_set_color(double material, std::int32_t p, double c)
{
    Material* m = need<Material>(material, K::Material_);
    if (!m || !within(p, 4, "this colour") || !finite({c})) return g.errorCode;
    const V3 k = color(c);
    for (int i = 0; i < 3; ++i) m->color[p][i] = k[i];
    ++m->version;
    return 0;
}
std::int32_t render3d_material_set_texture(double material, std::int32_t slot, double texture)
{
    Material* m = need<Material>(material, K::Material_);
    if (!m || !within(slot, 5, "this picture")) return g.errorCode;
    auto t = texture != 0 ? shared<Texture>(texture, K::Texture_) : nullptr;
    if (texture != 0 && !t) return g.errorCode;
    m->tex[slot] = t;
    m->uvSet[slot] = 0;
    ++m->version;
    return 0;
}

// ================================================================================================================ textures
namespace { double giveTexture(const std::uint8_t* d, std::size_t n) { auto t = decodePicture(d, n); if (!t) { fail(E::InvalidData_, "this is no .png or .jpg picture"); return 0; } return handleNew(t); } }
double render3d_texture_load(Str path)
{
    if (!ready()) return 0;
    const auto d = readFile(std::string(path));
    if (d.empty()) { fail(E::NotFound_, "can't open " + std::string(path)); return 0; }
    return giveTexture(d.data(), d.size());
}
double render3d_texture_load_buffer(Buf b, std::int32_t offset, std::int32_t size)
{
    const std::uint8_t* d = ready() ? bytes(b, offset, static_cast<std::uint64_t>(std::max(size, 0))) : nullptr;
    return d ? giveTexture(d, static_cast<std::size_t>(std::max(size, 0))) : 0;
}
double render3d_texture_create(Buf b, std::int32_t offset, std::int32_t w, std::int32_t h)
{
    if (!ready()) return 0;
    if (w < 1 || h < 1 || w > 8192 || h > 8192) { fail(E::InvalidArgument_, "a texture has 1 to 8192 pixels a side"); return 0; }
    const std::size_t n = static_cast<std::size_t>(w) * static_cast<std::size_t>(h) * 4;
    const std::uint8_t* d = bytes(b, offset, n);
    if (!d) return 0;
    auto t = std::make_shared<Texture>();
    t->kind = K::Texture_;
    t->w = w; t->h = h;
    t->px.assign(d, d + n);
    return handleNew(t);
}
std::int32_t render3d_texture_update(double texture, Buf b, std::int32_t offset)
{
    Texture* t = need<Texture>(texture, K::Texture_);
    const std::uint8_t* d = t ? bytes(b, offset, t->px.size()) : nullptr;
    if (!d) return g.errorCode;
    std::memcpy(t->px.data(), d, t->px.size());
    ++t->version;
    return 0;
}
std::int32_t render3d_texture_destroy(double texture) { if (!need<Texture>(texture, K::Texture_)) return g.errorCode; handleFree(texture); return 0; }
std::int32_t render3d_texture_set_sampling(double texture, bool repeats, bool smooth)
{
    Texture* t = need<Texture>(texture, K::Texture_);
    if (!t) return g.errorCode;
    t->repeats = repeats; t->smooth = smooth;
    ++t->version;
    return 0;
}

// ================================================================================================================ views
double render3d_view_create(double scene, std::int32_t w, std::int32_t h)
{
    Scene* s = need<Scene>(scene, K::Scene_);
    if (!s) return 0;
    if (w < 1 || h < 1 || w > 8192 || h > 8192) { fail(E::InvalidArgument_, "a view has 1 to 8192 pixels a side"); return 0; }
    auto p = std::make_shared<View>();
    View* v = p.get();
    v->kind = K::View_;
    v->scene = s; v->w = w; v->h = h;
    namespace W = P::View;
    viewQuality(*v, P::Quality::High_);
    v->p[W::Contrast_] = v->p[W::Saturation_] = v->p[W::Scale_] = v->p[W::ShadowSoftness_] = v->p[W::Delay_] = 1;
    v->p[W::OcclusionRadius_] = 0.35f; v->p[W::FocusDistance_] = 10; v->p[W::FogSun_] = 0.2f; v->p[W::Mask_] = -1;
    handleNew(std::move(p));
    g.views.push_back(v);
    if (g.back && g.back->viewNew(*v)) { const double handle = v->handle; g.views.pop_back(); handleFree(handle); return 0; }
    return v->handle;
}
std::int32_t __render3d_view_destroy(double view)
{
    View* v = need<View>(view, K::View_);
    if (!v) return g.errorCode;
    if (g.back) g.back->viewGone(*v);
    g.views.erase(std::remove(g.views.begin(), g.views.end(), v), g.views.end());
    handleFree(view);
    return 0;
}
#define VIEW(...) View* v = need<View>(view, K::View_); if (!v || !finite({__VA_ARGS__})) return g.errorCode; ++v->version;
std::int32_t render3d_view_set_size(double view, std::int32_t w, std::int32_t h)
{
    VIEW(0)
    if (w < 1 || h < 1 || w > 8192 || h > 8192) return fail(E::InvalidArgument_, "a view has 1 to 8192 pixels a side");
    v->w = w; v->h = h;
    return 0;
}
std::int32_t render3d_view_get_width(double view) { const View* v = need<View>(view, K::View_); return v ? v->w : 0; }
std::int32_t render3d_view_get_height(double view) { const View* v = need<View>(view, K::View_); return v ? v->h : 0; }
double render3d_view_get_scene(double view) { const View* v = need<View>(view, K::View_); return v && v->scene ? v->scene->handle : 0; }
std::int32_t render3d_view_set_scene(double view, double scene) { VIEW(scene) Scene* s = scene != 0 ? need<Scene>(scene, K::Scene_) : nullptr; if (scene != 0 && !s) return g.errorCode; v->scene = s; return 0; }
std::int32_t render3d_view_set_camera(double view, double x, double y, double z, double tx, double ty, double tz) { VIEW(x, y, z, tx, ty, tz) v->eye = gmv(x, y, z); v->to = gmv(tx, ty, tz); v->node = 0; return 0; }
std::int32_t render3d_view_set_up(double view, double x, double y, double z) { VIEW(x, y, z) v->up = normal(gmv(x, y, z)); return 0; }
std::int32_t render3d_view_set_camera_node(double view, double node) { VIEW(node) if (node != 0 && !need<Node>(node, K::Node_)) return g.errorCode; v->node = node; return 0; }
std::int32_t render3d_view_set_lens(double view, double angle, double n, double f)
{
    VIEW(angle, n, f)
    if (angle < 1 || angle > 170 || n <= 0 || f <= n) return fail(E::InvalidArgument_, "the angle has to be 1 to 170, the near distance above 0 and below the far one");
    v->angle = static_cast<float>(angle); v->nearD = static_cast<float>(n); v->farD = static_cast<float>(f); v->tall = 0;
    return 0;
}
std::int32_t render3d_view_set_ortho(double view, double height, double n, double f)
{
    VIEW(height, n, f)
    if (height <= 0 || f <= n) return fail(E::InvalidArgument_, "the height has to be above 0, the near distance below the far one");
    v->tall = static_cast<float>(height); v->nearD = static_cast<float>(n); v->farD = static_cast<float>(f);
    return 0;
}
std::int32_t render3d_view_set(double view, std::int32_t p, double value)
{
    VIEW(value)
    if (!within(p, 32, "this view value")) return g.errorCode;
    namespace W = P::View;
    if (p == W::Scale_) value = std::clamp(value, 0.25, 4.0);
    if (p == W::ToneCurve_ && !within(static_cast<int>(value), 5, "this tone curve")) return g.errorCode;
    if (p == W::ShadowKind_ && !within(static_cast<int>(value), 3, "this kind of shadow")) return g.errorCode;
    if (p != W::Exposure_ && p != W::Temperature_ && p != W::FogHeight_ && p != W::Mask_) value = std::max(value, 0.0);
    v->p[p] = static_cast<float>(value);
    return 0;
}
double render3d_view_get(double view, std::int32_t p) { View* v = need<View>(view, K::View_); return v && within(p, 32, "this view value") ? v->p[p] : 0; }
std::int32_t render3d_view_set_color(double view, std::int32_t p, double c, double alpha)
{
    VIEW(c, alpha)
    if (!within(p, 4, "this colour")) return g.errorCode;
    const V3 k = color(c);
    for (int i = 0; i < 3; ++i) v->color[p][i] = k[i];
    v->color[p][3] = static_cast<float>(std::clamp(alpha, 0.0, 1.0));
    return 0;
}
std::int32_t render3d_view_set_quality(double view, std::int32_t q) { VIEW(0) if (!within(q, 4, "this quality")) return g.errorCode; viewQuality(*v, q); return 0; }
std::optional<gm_structs::Render3DPoint> render3d_view_to_screen(double view, double x, double y, double z)
{
    View* v = need<View>(view, K::View_);
    if (!v || !finite({x, y, z})) return std::nullopt;
    const V3 p = inverse(v->camera()).point(gmv(x, y, z));
    float m[16];
    v->projection(m);
    const double w = m[11] * p.z + m[15], q = std::fabs(w) > 1e-9 ? 1 / w : 0;   // behind the camera w is below 0
    gm_structs::Render3DPoint o{(m[0] * p.x * q + 1) / 2 * v->w, (1 - m[5] * p.y * q) / 2 * v->h, -p.z, false};
    o.visible = o.depth >= v->nearD && o.depth <= v->farD && o.x >= 0 && o.y >= 0 && o.x <= v->w && o.y <= v->h;
    return o;
}
namespace
{
void viewRay(const View& v, double x, double y, V3& o, V3& d)
{
    const M4 c = v.camera();
    float m[16];
    v.projection(m);
    const float nx = static_cast<float>(x / v.w * 2 - 1), ny = static_cast<float>(1 - y / v.h * 2);
    if (v.tall > 0) { o = c.point({nx / m[0], ny / m[5], -v.nearD}); d = -c.col(2); }
    else { o = c.col(3); d = normal(c.dir({nx / m[0], ny / m[5], -1})); }
}
}  // namespace
std::optional<gm_structs::Render3DRay> render3d_view_to_ray(double view, double x, double y)
{
    View* v = need<View>(view, K::View_);
    if (!v || !finite({x, y})) return std::nullopt;
    V3 o, d;
    viewRay(*v, x, y, o, d);
    return gm_structs::Render3DRay{o.x, o.z, o.y, d.x, d.z, d.y};
}
std::optional<gm_structs::Render3DHit> render3d_view_pick(double view, double x, double y, double mask)
{
    View* v = need<View>(view, K::View_);
    if (!v || !finite({x, y})) return std::nullopt;
    if (!v->scene) { fail(E::InvalidArgument_, "the view has no scene"); return std::nullopt; }
    V3 o, d;
    viewRay(*v, x, y, o, d);
    return rayOut(v->scene, o, d, 0, mask);
}
std::int32_t render3d_view_write_matrices(double view, Buf buffer, std::int32_t offset)
{
    View* v = need<View>(view, K::View_);
    std::uint8_t* d = v ? bytes(buffer, offset, 128) : nullptr;
    if (!d) return g.errorCode;
    // GameMaker's camera looks along its +z, and depth goes from 0 to 1
    const M4 in = inverse(v->camera());
    M4 m;
    const int k[4] = {0, 2, 1, 3};
    for (int c = 0; c < 4; ++c) for (int r = 0; r < 4; ++r) m.m[c * 4 + r] = in.m[k[c] * 4 + r] * (r == 2 ? -1.f : 1.f);
    std::memcpy(d, m.m, 64);
    float p[16];
    v->projection(p);
    const float n = v->nearD, f = v->farD;
    if (v->tall > 0) { p[10] = 1 / (f - n); p[14] = -n / (f - n); }
    else { p[10] = f / (f - n); p[11] = 1; p[14] = -f * n / (f - n); }
    for (int c = 0; c < 4; ++c) p[c * 4 + 1] = -p[c * 4 + 1];   // in GameMaker y goes down in the picture
    std::memcpy(d + 64, p, 64);
    webWritten(d, 128);
    return 0;
}
std::int32_t __render3d_view_render(double view)
{
    View* v = need<View>(view, K::View_);
    if (!v) return g.errorCode;
    const double t = nowMs();
    if (v->scene) flush(v->scene);
    ++v->frame;
    const int r = g.back ? g.back->render(*v) : 0;
    g.stat[P::Stat::RenderMs_] = nowMs() - t;
    return r;
}
std::int32_t __render3d_view_blit(double view)
{
    View* v = need<View>(view, K::View_);
    if (!v) return g.errorCode;
    if (!g.back) return fail(E::NotSupported_, "the light path draws in GML");
    return g.back->blit(*v);
}
