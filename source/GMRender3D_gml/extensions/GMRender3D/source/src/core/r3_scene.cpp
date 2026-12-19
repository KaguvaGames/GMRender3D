// Nodes, instances of models, animation, motion, rays.
#include "r3_core.h"

#include <chrono>
#include <cstring>
#include <unordered_map>

namespace r3
{
State g;
double nowMs() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

// ---------------------------------------------------------------------------------------------------------------- handles
namespace
{
struct SlotH { ObjP obj; std::uint32_t turn = 0; };
std::vector<SlotH>& slots() { static std::vector<SlotH> s(1); return s; }
std::vector<std::uint32_t>& freeSlots() { static std::vector<std::uint32_t> f; return f; }
constexpr double kTurn = 4194304.0;   // 2^22 things at once
}  // namespace
double handleNew(ObjP o)
{
    auto& s = slots();
    std::uint32_t i;
    if (!freeSlots().empty()) { i = freeSlots().back(); freeSlots().pop_back(); }
    else { i = static_cast<std::uint32_t>(s.size()); s.emplace_back(); }
    o->handle = i + s[i].turn * kTurn;
    s[i].obj = std::move(o);
    return s[i].obj->handle;
}
const ObjP& handleShared(double h)
{
    static const ObjP none;
    if (!(h >= 1) || h > 9e15 || h != std::floor(h)) return none;
    const double turn = std::floor(h / kTurn);
    const auto i = static_cast<std::size_t>(h - turn * kTurn);
    auto& s = slots();
    if (i >= s.size() || !s[i].obj || s[i].turn != turn) return none;
    return s[i].obj;
}
Obj* handleGet(double h) { return handleShared(h).get(); }
void handleFree(double h)
{
    if (!handleGet(h)) return;
    const auto i = static_cast<std::size_t>(std::fmod(h, kTurn));
    ObjP keep = std::move(slots()[i].obj);
    slots()[i].obj = nullptr;
    ++slots()[i].turn;
    freeSlots().push_back(static_cast<std::uint32_t>(i));
    keep->handle = 0;
}
int fail(int code, const std::string& text) { g.errorCode = code; g.error = text; return code; }
int ok() { return 0; }

// everything that is left, at the end: handles of the next start are other ones
void handleClear()
{
    for (std::size_t i = 1; i < slots().size(); ++i) if (slots()[i].obj) handleFree(slots()[i].obj->handle);
}

Mesh::~Mesh() { if (gpu && g.back) g.back->meshGone(gpu); }
Texture::~Texture() { if (gpu && g.back) g.back->textureGone(gpu); }
Material::~Material() { if (gpu && g.back) g.back->materialGone(gpu); }
Material::Material(int t) : type(t)
{
    namespace M = P::MaterialParam;
    p[M::Roughness_] = t == P::Material::Glass_ || t == P::Material::Water_ ? 0.02f : 0.6f;
    p[M::Specular_] = 0.5f; p[M::Alpha_] = 1; p[M::AlphaCutoff_] = 0.5f; p[M::NormalStrength_] = 1; p[M::Occlusion_] = 1; p[M::GlowStrength_] = 1;
    p[M::ClearCoatRoughness_] = 0.1f; p[M::Transmission_] = t == P::Material::Glass_ ? 1.f : t == P::Material::Water_ ? 0.75f : 0.f; p[M::Ior_] = t == P::Material::Water_ ? 1.33f : 1.5f; p[M::Thickness_] = 0.1f;
    p[M::TileX_] = p[M::TileY_] = 1; p[M::ToonSteps_] = 3; p[M::WaveHeight_] = 0.05f; p[M::WaveLength_] = 2; p[M::WaveSpeed_] = 0.6f; p[M::DepthWrite_] = 1; p[M::VertexColor_] = 1;
    if (t == P::Material::Water_) { const float c[3] = {0.25f, 0.62f, 0.6f}, d[3] = {0.01f, 0.09f, 0.13f}; std::copy(c, c + 3, color[0]); std::copy(d, d + 3, color[3]); }
}
std::shared_ptr<Material> plainMaterial()
{
    static std::weak_ptr<Material> keep;
    auto m = keep.lock();
    if (!m) { m = std::make_shared<Material>(0); m->kind = P::Kind::Material_; m->name = "plain"; for (float& c : m->color[0]) c = 0.6f; keep = m; handleNew(m); }
    return m;
}

// ---------------------------------------------------------------------------------------------------------------- nodes
Node* nodeNew(Scene* s, Node* parent)
{
    auto p = std::make_shared<Node>();
    p->kind = P::Kind::Node_;
    p->scene = s;
    p->parent = parent;
    Node* n = p.get();
    handleNew(std::move(p));
    (parent ? parent->children : s->roots).push_back(n);
    ++g.nodes;
    nodeTouch(n);
    return n;
}
void nodeTouch(Node* n)
{
    n->dirty = true;
    if (!n->queued) { n->queued = true; n->scene->queue.push_back(n); }
}
namespace
{
template <class T> void drop(std::vector<T>& v, const T& x) { v.erase(std::remove(v.begin(), v.end(), x), v.end()); }
void leaveList(Node* n)
{
    if (n->sceneIndex < 0) return;
    auto& l = n->mesh ? n->scene->draws : n->scene->lights;
    l[n->sceneIndex] = l.back();
    l[n->sceneIndex]->sceneIndex = n->sceneIndex;
    l.pop_back();
    n->sceneIndex = -1;
}
void destroyTree(Node* n)
{
    for (Node* c : n->children) destroyTree(c);
    if (g.back && (n->mesh || n->light)) g.back->nodeGone(*n);
    leaveList(n);
    if (n->queued) drop(n->scene->queue, n);
    if (n->moves) drop(n->scene->movers, n);
    if (n->inst)
    {
        if (n->instNode >= 0) n->inst->nodes[n->instNode] = nullptr;
        if (n->inst->root == n) { drop(n->scene->instances, n->inst); n->inst->root = nullptr; }
    }
    --g.nodes;
    handleFree(n->handle);   // deletes it
}
void join(Node* n)
{
    auto& l = n->mesh ? n->scene->draws : n->scene->lights;
    n->sceneIndex = static_cast<int>(l.size());
    l.push_back(n);
}
}  // namespace
void nodeDestroy(Node* n)
{
    drop(n->parent ? n->parent->children : n->scene->roots, n);
    destroyTree(n);
}
void nodeSetMesh(Node* n, const std::shared_ptr<Mesh>& m, const std::vector<std::shared_ptr<Material>>& mats)
{
    n->mesh = m;
    n->mats = mats;
    n->mats.resize(m->parts.size());
    for (auto& x : n->mats) if (!x) x = plainMaterial();
    n->morph = m->morphRest;
    n->morphDirty = !n->morph.empty();
    join(n);
    if (g.back) g.back->nodeNew(*n);
    nodeTouch(n);
}

Node* instantiate(Scene* s, const std::shared_ptr<Model>& m)
{
    const auto& d = m->data;
    auto in = std::make_shared<Instance>();
    in->model = m;
    Node* root = nodeNew(s, nullptr);
    root->inst = in;
    in->root = root;
    in->nodes.assign(d.nodes.size(), nullptr);
    // only the file's own scene
    std::vector<char> in_scene(d.nodes.size(), 0);
    for (int i : d.scenes.empty() ? std::vector<int>() : d.scenes[static_cast<std::size_t>(std::clamp(d.scene, 0, static_cast<int>(d.scenes.size()) - 1))].roots) in_scene[i] = 1;
    for (int i : d.order)
    {
        const auto& f = d.nodes[i];
        if (f.parent >= 0 ? !in->nodes[f.parent] : !(d.scenes.empty() || in_scene[i])) continue;
        Node* n = nodeNew(s, f.parent >= 0 ? in->nodes[f.parent] : root);
        in->nodes[i] = n;
        n->inst = in;
        n->instNode = i;
        n->name = f.name;
        n->t = {f.t[0], f.t[1], f.t[2]}; n->r = {f.r[0], f.r[1], f.r[2], f.r[3]}; n->s = {f.s[0], f.s[1], f.s[2]};
        if (f.light >= 0)
        {
            const auto& l = d.lights[f.light];
            n->light = std::make_unique<Light>();
            n->light->type = l.type;
            std::copy(l.color, l.color + 3, n->light->color);
            // candela and lux by the exporters' rule of 683 lumens per watt
            n->light->p[0] = l.type == 0 ? l.intensity / 683.f : l.intensity * 4 * kPi / 683.f;
            n->light->p[1] = l.range;
            if (l.type == 0) n->light->p[2] = 0.5f;
            n->light->p[3] = static_cast<float>(deg(l.outer_cone * 2));
            n->light->p[4] = l.outer_cone > 0 ? 1 - l.inner_cone / l.outer_cone : 0;
            join(n);
            if (g.back) g.back->nodeNew(*n);
        }
        if (f.mesh < 0 || m->meshes[f.mesh]->parts.empty()) continue;
        if (n->light) continue;
        const auto& mesh = m->meshes[f.mesh];
        bool weighted = false;
        std::vector<std::shared_ptr<Material>> mats;
        for (const Part& p : mesh->parts) { mats.push_back(p.material >= 0 ? m->materials[p.material] : nullptr); weighted |= !p.joints.empty(); }
        if (f.skin >= 0 && weighted) { n->skin = f.skin; n->bones.resize(d.skins[f.skin].joints.size()); n->skinBox = mesh->box; in->hasSkin = true; }
        nodeSetMesh(n, mesh, mats);
        if (f.weights.size() == n->morph.size()) n->morph = f.weights;
    }
    gltfx::pose_reset(d, in->pose);
    s->instances.push_back(in);
    root->name = d.scenes.empty() ? "" : d.scenes[0].name;
    return root;
}

namespace
{
M4 localOf(const Node* n)
{
    if (n->matrixLocal) return n->local;
    return place(n->t, n->hasExtra ? n->r * n->extra : n->r, n->s);
}
void refresh(Node* n)
{
    const Node* p = n->parent;
    n->local = localOf(n);
    n->world = p ? p->world * n->local : n->local;
    const bool v = n->visible && (!p || p->eVisible), c = n->cast && (!p || p->eCast), r = n->receive && (!p || p->eReceive), k = n->pickable && (!p || p->ePickable);
    const std::uint32_t m = n->mask ? n->mask : p ? p->eMask : 1;
    n->eVisible = v; n->eCast = c; n->eReceive = r; n->ePickable = k; n->eMask = m;
    n->dirty = false;
    if (n->inst) n->inst->skinDirty = true;
    if (g.back && (n->mesh || n->light)) g.back->nodeMoved(*n);
    for (Node* x : n->children) refresh(x);
}
void bonesOf(Node* n)
{
    const auto& sk = n->inst->model->data.skins[n->skin];
    const M4 inv = inverse(n->world);
    Box b;
    for (std::size_t j = 0; j < sk.joints.size(); ++j)
    {
        const Node* jn = n->inst->nodes[sk.joints[j]];
        M4 ibm;
        std::memcpy(ibm.m, &sk.inverse_bind[j * 16], 64);
        n->bones[j] = jn ? inv * jn->world * ibm : M4();
    }
    for (const Part& p : n->mesh->parts)
    {
        if (p.jointBoxes.empty()) b.add(p.box);
        for (std::size_t j = 0; j < p.jointBoxes.size() && j < n->bones.size(); ++j) b.add(p.jointBoxes[j].moved(n->bones[j]));
    }
    n->skinBox = b.empty() ? n->mesh->box : b;
    if (g.back) g.back->nodeBones(*n);
}
}  // namespace

M4 worldOf(Node* n)
{
    M4 m = localOf(n);
    for (Node* p = n->parent; p; p = p->parent)
    {
        bool dirty = false;
        for (Node* q = p; q && !dirty; q = q->parent) dirty = q->dirty;
        if (!dirty) return p->world * m;
        m = localOf(p) * m;
    }
    return m;
}
void setLocal(Node* n, const M4& m)
{
    takeApart(m, n->t, n->r, n->s);
    const M4 back = place(n->t, n->r, n->s);
    float d = 0;
    for (int i = 0; i < 12; ++i) d = std::max(d, std::fabs(back.m[i] - m.m[i]));
    n->matrixLocal = d > 1e-3f * (1 + length(n->s));
    if (n->matrixLocal) n->local = m;
    nodeTouch(n);
}

void flush(Scene* s)
{
    for (std::size_t i = 0; i < s->queue.size(); ++i)
    {
        Node* n = s->queue[i];
        n->queued = false;
        if (!n->dirty) continue;
        Node* top = n;
        for (Node* p = n->parent; p; p = p->parent) if (p->dirty) top = p;
        refresh(top);
    }
    s->queue.clear();
    for (const auto& in : s->instances)
    {
        if (!in->hasSkin || !in->skinDirty) continue;
        in->skinDirty = false;
        for (Node* n : in->nodes) if (n && n->skin >= 0) bonesOf(n);
    }
    if (g.back) for (Node* n : s->draws) if (n->morphDirty) { n->morphDirty = false; g.back->nodeMorph(*n); }
}

// ---------------------------------------------------------------------------------------------------------------- animation
namespace
{
double clipTime(const gltfx::Animation& a, double t, bool loop)
{
    const double d = a.duration - a.start;
    if (d <= 0) return a.start;
    if (loop) { t = std::fmod(t, d); if (t < 0) t += d; }
    else t = std::clamp(t, 0.0, d);
    return a.start + t;
}
void animate(Instance& in, double dt)
{
    if (in.clip < 0 || (!in.playing && !in.changed)) return;
    in.changed = false;
    const auto& d = in.model->data;
    const auto& a = d.animations[in.clip];
    const double len = a.duration - a.start;
    bool ended = false;
    if (in.playing)
    {
        in.time += dt * in.speed;
        if (!in.loop && (in.speed >= 0 ? in.time >= len : in.time <= 0)) { in.time = in.speed >= 0 ? len : 0; in.playing = false; ended = true; }
        if (in.loop && len > 0 && (in.time >= len || in.time < 0)) { in.time = std::fmod(in.time, len); if (in.time < 0) in.time += len; }
    }
    gltfx::pose_reset(d, in.pose);
    float k = 1;
    if (in.fromClip >= 0 && in.fadeLeft > 0)
    {
        in.fromTime += dt * in.fromSpeed;
        in.fadeLeft -= dt;
        k = in.fade > 0 ? static_cast<float>(1 - std::max(in.fadeLeft, 0.0) / in.fade) : 1;
        gltfx::pose_apply(d, in.pose, in.fromClip, clipTime(d.animations[in.fromClip], in.fromTime, in.fromLoop), 1, false);
        if (in.fadeLeft <= 0) in.fromClip = -1;
    }
    // what only the new clip moves comes from the rest pose; what only the old one moves goes back to it
    if (k < 1)
    {
        gltfx::pose_reset(d, in.from);
        gltfx::pose_apply(d, in.from, in.clip, clipTime(a, in.time, false), 1, false);
        for (std::size_t i = 0; i < d.nodes.size(); ++i)
        {
            for (int c = 0; c < 3; ++c) { in.pose.t[i * 3 + c] += (in.from.t[i * 3 + c] - in.pose.t[i * 3 + c]) * k; in.pose.s[i * 3 + c] += (in.from.s[i * 3 + c] - in.pose.s[i * 3 + c]) * k; }
            const Q q = slerp({in.pose.r[i * 4], in.pose.r[i * 4 + 1], in.pose.r[i * 4 + 2], in.pose.r[i * 4 + 3]}, {in.from.r[i * 4], in.from.r[i * 4 + 1], in.from.r[i * 4 + 2], in.from.r[i * 4 + 3]}, k);
            in.pose.r[i * 4] = q.x; in.pose.r[i * 4 + 1] = q.y; in.pose.r[i * 4 + 2] = q.z; in.pose.r[i * 4 + 3] = q.w;
            for (std::size_t w = 0; w < in.pose.weights[i].size() && w < in.from.weights[i].size(); ++w) in.pose.weights[i][w] += (in.from.weights[i][w] - in.pose.weights[i][w]) * k;
        }
    }
    else gltfx::pose_apply(d, in.pose, in.clip, clipTime(a, in.time, false), 1, false);
    // only nodes that one of the two clips moves: the game's own changes to the others stay
    const auto give = [&](int clip) {
        if (clip < 0) return;
        for (const auto& c : d.animations[clip].channels)
        {
            Node* n = c.node >= 0 ? in.nodes[c.node] : nullptr;
            if (!n) continue;
            const std::size_t i = static_cast<std::size_t>(c.node);
            if (c.path == gltfx::kPathTranslation) n->t = {in.pose.t[i * 3], in.pose.t[i * 3 + 1], in.pose.t[i * 3 + 2]};
            else if (c.path == gltfx::kPathRotation) n->r = {in.pose.r[i * 4], in.pose.r[i * 4 + 1], in.pose.r[i * 4 + 2], in.pose.r[i * 4 + 3]};
            else if (c.path == gltfx::kPathScale) n->s = {in.pose.s[i * 3], in.pose.s[i * 3 + 1], in.pose.s[i * 3 + 2]};
            else { if (n->morph.size() == in.pose.weights[i].size()) { n->morph = in.pose.weights[i]; n->morphDirty = true; } continue; }
            n->matrixLocal = false;
            nodeTouch(n);
        }
    };
    give(in.clip);
    give(in.fromClip);
    if (ended && in.onEnd && in.root) { const auto f = in.onEnd; f(in.root->handle, in.clip); }
}
}  // namespace

void update(double dt)
{
    const double t0 = nowMs();
    g.clock += dt;
    for (Scene* s : g.scenes)
    {
        for (Node* n : s->movers)
        {
            const auto k = static_cast<float>(dt);
            n->t += n->speed * k;
            const V3 w = n->spin * k;
            const float a = length(w);
            if (a > 0) n->r = normal(turn(w * (1 / a), a) * n->r);
            n->matrixLocal = false;
            nodeTouch(n);
        }
        const auto list = s->instances;   // a callback comes later, but stay safe
        for (const auto& in : list) animate(*in, dt);
    }
    if (g.back) g.back->tick();
    g.stat[P::Stat::UpdateMs_] = nowMs() - t0;
}

// ---------------------------------------------------------------------------------------------------------------- rays
// The mean normal of all corners at the same place, over all parts of a mesh
void evenNormals(Mesh& m)
{
    struct Key { std::uint32_t k[3]; bool operator==(const Key& o) const { return !std::memcmp(k, o.k, 12); } };
    struct Hash { std::size_t operator()(const Key& a) const { return (a.k[0] * 73856093u) ^ (a.k[1] * 19349663u) ^ (a.k[2] * 83492791u); } };
    std::unordered_map<Key, V3, Hash> sum;
    const auto key = [](const Part& p, std::size_t i) { Key k; const float f[3] = {p.pos[i * 3] + 0.f, p.pos[i * 3 + 1] + 0.f, p.pos[i * 3 + 2] + 0.f}; std::memcpy(k.k, f, 12); return k; };
    const auto at = [](const Part& p, std::size_t i) { return V3{p.pos[i * 3], p.pos[i * 3 + 1], p.pos[i * 3 + 2]}; };
    for (const Part& p : m.parts)
        for (std::size_t t = 0; t + 2 < p.idx.size(); t += 3)
        {
            const V3 c[3] = {at(p, p.idx[t]), at(p, p.idx[t + 1]), at(p, p.idx[t + 2])};
            const V3 face = normal(cross(c[1] - c[0], c[2] - c[0]));
            for (int i = 0; i < 3; ++i)
            {
                // as much as its angle there: so it doesn't matter how a face was cut into triangles
                const float d = std::clamp(dot(normal(c[(i + 1) % 3] - c[i]), normal(c[(i + 2) % 3] - c[i])), -1.f, 1.f);
                V3& s = sum[key(p, p.idx[t + static_cast<std::size_t>(i)])];
                s = s + face * std::acos(d);
            }
        }
    for (Part& p : m.parts)
    {
        p.even = p.nrm;
        for (std::size_t i = 0; i < static_cast<std::size_t>(p.vertices()); ++i)
        {
            const auto f = sum.find(key(p, i));
            if (f == sum.end() || dot(f->second, f->second) < 1e-12f) continue;
            const V3 n = normal(f->second);
            p.even[i * 3] = n.x; p.even[i * 3 + 1] = n.y; p.even[i * 3 + 2] = n.z;
        }
    }
}
void skinVertices(const Node& n, const Part& p, std::vector<float>& pos, std::vector<float>* nrm, std::vector<float>* tan)
{
    pos = p.pos;
    if (nrm) *nrm = p.nrm;
    if (tan) *tan = p.tan;
    for (std::size_t k = 0; k < p.targets.size() && k < n.morph.size(); ++k)
    {
        const float w = n.morph[k];
        if (w == 0) continue;
        for (std::size_t i = 0; i < pos.size() && i < p.targets[k].pos.size(); ++i) pos[i] += p.targets[k].pos[i] * w;
        if (nrm) for (std::size_t i = 0; i < nrm->size() && i < p.targets[k].nrm.size(); ++i) (*nrm)[i] += p.targets[k].nrm[i] * w;
    }
    if (n.skin < 0 || p.joints.empty()) return;
    for (int v = 0; v < p.vertices(); ++v)
    {
        M4 m;
        for (float& x : m.m) x = 0;
        for (int j = 0; j < 4; ++j)
        {
            const float w = p.weights[v * 4 + j];
            const std::size_t b = p.joints[v * 4 + j];
            if (w == 0 || b >= n.bones.size()) continue;
            for (int i = 0; i < 16; ++i) m.m[i] += n.bones[b].m[i] * w;
        }
        const V3 a = m.point({pos[v * 3], pos[v * 3 + 1], pos[v * 3 + 2]});
        pos[v * 3] = a.x; pos[v * 3 + 1] = a.y; pos[v * 3 + 2] = a.z;
        if (nrm) { const V3 b = normal(m.dir({(*nrm)[v * 3], (*nrm)[v * 3 + 1], (*nrm)[v * 3 + 2]})); (*nrm)[v * 3] = b.x; (*nrm)[v * 3 + 1] = b.y; (*nrm)[v * 3 + 2] = b.z; }
        if (tan && !tan->empty()) { const V3 b = normal(m.dir({(*tan)[v * 4], (*tan)[v * 4 + 1], (*tan)[v * 4 + 2]})); (*tan)[v * 4] = b.x; (*tan)[v * 4 + 1] = b.y; (*tan)[v * 4 + 2] = b.z; }
    }
}
namespace
{
void buildBvh(Part& p)
{
    const std::size_t n = p.idx.size() / 3;
    p.tri.resize(n);
    std::vector<Box> boxes(n);
    std::vector<V3> mid(n);
    for (std::size_t i = 0; i < n; ++i)
    {
        p.tri[i] = static_cast<std::uint32_t>(i);
        for (int k = 0; k < 3; ++k) { const float* v = &p.pos[p.idx[i * 3 + k] * 3]; boxes[i].add(V3{v[0], v[1], v[2]}); }
        mid[i] = (boxes[i].lo + boxes[i].hi) * 0.5f;
    }
    p.bvh.clear();
    p.bvh.push_back({Box(), 0, static_cast<int>(n)});
    for (std::size_t at = 0; at < p.bvh.size(); ++at)
    {
        const int first = p.bvh[at].left, count = p.bvh[at].count;
        Box b, c;
        for (int i = first; i < first + count; ++i) { b.add(boxes[p.tri[i]]); c.add(mid[p.tri[i]]); }
        p.bvh[at].box = b;
        if (count <= 8) continue;
        const V3 e = c.hi - c.lo;
        const int ax = e.x > e.y && e.x > e.z ? 0 : e.y > e.z ? 1 : 2;
        const int half = count / 2;
        std::nth_element(p.tri.begin() + first, p.tri.begin() + first + half, p.tri.begin() + first + count, [&](std::uint32_t a, std::uint32_t d) { return mid[a][ax] < mid[d][ax]; });
        const int l = static_cast<int>(p.bvh.size());
        p.bvh[at].left = l;
        p.bvh[at].count = 0;
        p.bvh.push_back({Box(), first, half});
        p.bvh.push_back({Box(), first + half, count - half});
    }
}
// o, d in the mesh's space; d isn't 1 long, so that t is the distance in the scene
bool triangle(const float* pos, const std::uint32_t* i, V3 o, V3 d, float& far, float& u, float& v)
{
    const V3 a{pos[i[0] * 3], pos[i[0] * 3 + 1], pos[i[0] * 3 + 2]}, e1 = V3{pos[i[1] * 3], pos[i[1] * 3 + 1], pos[i[1] * 3 + 2]} - a, e2 = V3{pos[i[2] * 3], pos[i[2] * 3 + 1], pos[i[2] * 3 + 2]} - a;
    const V3 p = cross(d, e2);
    const float det = dot(e1, p);
    if (std::fabs(det) < 1e-20f) return false;
    const float k = 1 / det;
    const V3 s = o - a;
    const float uu = dot(s, p) * k;
    if (uu < 0 || uu > 1) return false;
    const V3 q = cross(s, e1);
    const float vv = dot(d, q) * k;
    if (vv < 0 || uu + vv > 1) return false;
    const float t = dot(e2, q) * k;
    if (t < 0 || t >= far) return false;
    far = t; u = uu; v = vv;
    return true;
}
}  // namespace

bool raycast(Scene* s, V3 o, V3 d, float far, std::uint32_t mask, Hit& hit)
{
    flush(s);
    d = normal(d);
    const V3 inv{1 / (d.x ? d.x : 1e-30f), 1 / (d.y ? d.y : 1e-30f), 1 / (d.z ? d.z : 1e-30f)};
    for (Node* n : s->draws)
    {
        if (!n->eVisible || !n->ePickable || !(n->eMask & mask) || !n->box().moved(n->world).ray(o, inv, far)) continue;
        const M4 m = inverse(n->world);
        const V3 lo = m.point(o), ld = m.dir(d);
        const V3 li{1 / (ld.x ? ld.x : 1e-30f), 1 / (ld.y ? ld.y : 1e-30f), 1 / (ld.z ? ld.z : 1e-30f)};
        std::vector<float> posed;
        for (std::size_t k = 0; k < n->mesh->parts.size(); ++k)
        {
            Part& p = n->mesh->parts[k];
            int best = -1;
            float u = 0, v = 0;
            const bool live = (n->skin >= 0 && !p.joints.empty()) || (!p.targets.empty() && !n->morph.empty());
            if (live)
            {
                skinVertices(*n, p, posed, nullptr, nullptr);
                for (std::size_t i = 0; i + 2 < p.idx.size(); i += 3) if (triangle(posed.data(), &p.idx[i], lo, ld, far, u, v)) best = static_cast<int>(i / 3);
            }
            else
            {
                if (p.bvh.empty()) buildBvh(p);
                int stack[64], top = 0;
                stack[top++] = 0;
                while (top)
                {
                    const auto& b = p.bvh[stack[--top]];
                    if (!b.box.ray(lo, li, far)) continue;
                    if (b.count == 0 && top < 62) { stack[top++] = b.left; stack[top++] = b.left + 1; continue; }
                    for (int i = b.left; i < b.left + b.count; ++i) if (triangle(p.pos.data(), &p.idx[p.tri[i] * 3], lo, ld, far, u, v)) best = static_cast<int>(p.tri[i]);
                }
            }
            if (best < 0) continue;
            const std::vector<float>& pos = live ? posed : p.pos;
            const std::uint32_t* i = &p.idx[best * 3];
            const auto at = [&](int c) { return V3{pos[i[c] * 3], pos[i[c] * 3 + 1], pos[i[c] * 3 + 2]}; };
            // the surface's direction: of the triangle itself, towards where the ray came from
            V3 nn = normal(cross(n->world.dir(at(1) - at(0)), n->world.dir(at(2) - at(0))));
            if (dot(nn, d) > 0) nn = -nn;
            hit.node = n; hit.distance = far; hit.at = o + d * far; hit.normal = nn; hit.part = static_cast<int>(k); hit.triangle = best;
            hit.u = hit.v = 0;
            if (!p.uv0.empty())
                for (int c = 0; c < 2; ++c) (c ? hit.v : hit.u) = p.uv0[i[0] * 2 + c] * (1 - u - v) + p.uv0[i[1] * 2 + c] * u + p.uv0[i[2] * 2 + c] * v;
        }
    }
    return hit.node != nullptr;
}

Box boundsOf(Node* n)
{
    Box b = n->mesh ? n->box().moved(n->world) : Box();
    for (Node* c : n->children) b.add(boundsOf(c));
    return b;
}

// ---------------------------------------------------------------------------------------------------------------- views
M4 View::camera() const
{
    if (node)
        if (Obj* o = handleGet(node))
        {
            M4 m = worldOf(static_cast<Node*>(o));
            const V3 z = normal(m.col(2), {0, 0, 1}), x = normal(cross(m.col(1), z), {1, 0, 0});   // without its scale
            m.col(0, x); m.col(1, cross(z, x)); m.col(2, z);
            return m;
        }
    const V3 z = normal(eye - to, {0, 0, 1});
    V3 x = cross(up, z);
    if (length(x) < 1e-5f) x = cross(std::fabs(z.y) > 0.9f ? V3{0, 0, z.y > 0 ? -1.f : 1.f} : V3{0, 1, 0}, z);   // straight down or up
    x = normal(x, {1, 0, 0});
    M4 m;
    m.col(0, x); m.col(1, cross(z, x)); m.col(2, z); m.col(3, eye);
    return m;
}
void View::projection(float* m) const
{
    std::fill(m, m + 16, 0.f);
    const float a = static_cast<float>(w) / static_cast<float>(std::max(h, 1));
    if (tall > 0)
    {
        m[0] = 2 / (tall * a); m[5] = 2 / tall; m[10] = -2 / (farD - nearD); m[14] = -(farD + nearD) / (farD - nearD); m[15] = 1;
        return;
    }
    const float f = 1 / std::tan(rad(angle) / 2);
    m[0] = f / a; m[5] = f; m[10] = (farD + nearD) / (nearD - farD); m[11] = -1; m[14] = 2 * farD * nearD / (nearD - farD);
}
void viewQuality(View& v, int q)
{
    namespace W = P::View;
    float* p = v.p;
    p[W::SmoothEdges_] = 1; p[W::Samples_] = q >= 3 ? 4.f : 1.f; p[W::Temporal_] = 0;
    p[W::Shadows_] = 1; p[W::ShadowKind_] = q == 0 ? P::Shadow::Hard_ : q == 1 ? P::Shadow::Soft_ : P::Shadow::Real_;
    p[W::Bloom_] = q >= 1 ? 0.1f : 0; p[W::BloomSize_] = 6;
    p[W::Occlusion_] = q >= 2 ? 1.f : 0; p[W::OcclusionQuality_] = q >= 3 ? 3.f : 1.f;
    p[W::Reflections_] = q >= 3 ? 1.f : 0; p[W::Refraction_] = q >= 1 ? 1.f : 0;
    ++v.version;
}
}  // namespace r3
