// GMRender3D's own scenes: nodes, models, materials, lights, animation, cameras and rays. Both paths share all of it; a
// Backend draws (src/filament), or scripts/GMRender3D_Light does with the lists of r3_light.cpp.
// Plain C++ without GameMaker or Filament: the HTML5 build compiles it to WebAssembly.
// One thread (the game's), except load_model_data().
#pragma once
#include "r3_math.h"
#include "r3_params.h"
#include "gltf/gltfx_model.h"

#include <functional>
#include <memory>
#include <string>
#include <vector>

namespace r3
{
constexpr const char* kVersion = "1.0.0";

// ---- handles: slot + a counter, so that a number is never used twice
struct Obj
{
    int kind = 0;
    double handle = 0;
    void* gpu = nullptr;   // the backend's
    virtual ~Obj() = default;
};
using ObjP = std::shared_ptr<Obj>;
double handleNew(ObjP o);
void handleFree(double h);
void handleClear();
Obj* handleGet(double h);
const ObjP& handleShared(double h);

// ---- errors
int fail(int code, const std::string& text);   // returns code
int ok();

// ---- what is drawn
struct Part   // the triangles of one material
{
    std::vector<float> pos, nrm, tan, uv0, uv1;   // 3 3 4 2 2
    std::vector<std::uint32_t> col;               // r g b a bytes
    std::vector<float> even;                      // 3: the mean normal of all corners at the same place, for outlines (evenNormals)
    std::vector<std::uint16_t> joints;            // 4
    std::vector<float> weights;                   // 4
    std::vector<std::uint32_t> idx;               // counter-clockwise is the front
    struct Target { std::vector<float> pos, nrm; };
    std::vector<Target> targets;
    Box box;
    int material = -1;
    std::vector<Box> jointBoxes;                  // what each bone moves, in the mesh's space
    struct Bvh { Box box; int left, count; };     // count > 0: triangles tri[left .. left + count)
    std::vector<Bvh> bvh;
    std::vector<std::uint32_t> tri;
    int vertices() const { return static_cast<int>(pos.size() / 3); }
};
struct Mesh : Obj
{
    std::vector<Part> parts;
    std::vector<std::string> morphNames;
    std::vector<float> morphRest;
    Box box;
    int version = 1, format = 0;
    ~Mesh() override;
};
struct Texture : Obj
{
    int w = 0, h = 0, version = 1;
    bool repeats = true, smooth = true, alpha = false;
    std::vector<std::uint8_t> px;   // r g b a, the top row first
    ~Texture() override;
};
struct Material : Obj
{
    int type = 0, version = 1;
    std::string name;
    float p[32] = {};
    float color[4][3] = {{1, 1, 1}, {0, 0, 0}, {0, 0, 0}, {1, 1, 1}};   // linear light
    std::shared_ptr<Texture> tex[5];
    int uvSet[5] = {};
    float uvAdd[2] = {};            // what scrolling added
    Material(int t = 0);
    ~Material() override;
};

struct Model : Obj
{
    gltfx::Model data;              // nodes, skins, animations; its vertices and pictures are moved out
    std::vector<std::shared_ptr<Mesh>> meshes;
    std::vector<std::shared_ptr<Material>> materials;
    std::vector<std::shared_ptr<Texture>> textures;
    Box box;
    int vertices = 0, triangles = 0;
};

struct Light
{
    int type = 1;
    float color[3] = {1, 1, 1};
    float p[10] = {10, 0, 0.05f, 45, 0.15f, 1, 1024, 0, 0, 1};
};

struct Scene;
struct Node;
struct Instance   // a model in a scene
{
    std::shared_ptr<Model> model;
    Node* root = nullptr;
    std::vector<Node*> nodes;       // by the model's node number; nullptr: destroyed
    gltfx::Pose pose, from;
    int clip = -1, fromClip = -1;
    double time = 0, fromTime = 0, speed = 1, fromSpeed = 1, fade = 0, fadeLeft = 0;
    bool loop = true, fromLoop = true, playing = false, skinDirty = true, hasSkin = false, changed = false;
    std::function<void(double, int)> onEnd;
};

struct Node : Obj
{
    Scene* scene = nullptr;
    Node* parent = nullptr;
    std::vector<Node*> children;
    std::string name;
    V3 t, s{1, 1, 1};
    Q r, extra;
    M4 local, world;
    bool matrixLocal = false;       // local was given as a matrix
    bool dirty = true, queued = false, hasExtra = false;
    // own values, and what counts with the parents' (effective)
    bool visible = true, cast = true, receive = true, pickable = true, eVisible = true, eCast = true, eReceive = true, ePickable = true;
    std::uint32_t mask = 0, eMask = 1;
    double user = 0;
    std::shared_ptr<Mesh> mesh;
    std::vector<std::shared_ptr<Material>> mats;   // one per part
    std::unique_ptr<Light> light;
    std::vector<float> morph;
    bool morphDirty = false;
    std::shared_ptr<Instance> inst;                // of every node a model made
    int instNode = -1, skin = -1;
    std::vector<M4> bones;                         // mesh space -> world of the node, per joint
    Box skinBox;
    bool moves = false;
    V3 speed, spin;
    int sceneIndex = -1;                           // in scene->draws or scene->lights
    Box box() const { return skin >= 0 ? skinBox : mesh ? mesh->box : Box(); }
};

struct Sky
{
    // 6 faces (+x -x +y -y +z -z) in linear light, 3 floats per pixel; level 0 is the mirror, the others are rougher
    int size = 0, levels = 0;
    std::vector<std::vector<float>> level;
    int bigSize = 0;                // the sky itself, as sharp as it goes
    std::vector<float> big;
    float sh[9][3] = {};            // light from all sides: 1, y, z, x, yx, yz, 3zz-1, zx, xx-yy
    int version = 0;
};
struct Scene : Obj
{
    std::vector<Node*> roots, draws, lights, queue, movers;
    std::vector<std::shared_ptr<Instance>> instances;
    Sky sky;
    float p[4] = {1, 0, 1, 0};
    int skyParams = 1;
};

struct View : Obj
{
    Scene* scene = nullptr;
    int w = 0, h = 0;
    float p[40] = {};
    float color[4][4] = {{0, 0, 0, 1}, {0.5f, 0.6f, 0.7f, 1}, {0, 0, 0, 1}, {0, 0, 0, 1}};
    V3 eye{0, 2, 6}, to{0, 0, 0}, up{0, 1, 0};
    double node = 0;
    float angle = 60, nearD = 0.1f, farD = 200, tall = 0;   // tall > 0: no perspective
    int version = 1;
    long long frame = 0;
    int delay = 0;
    M4 camera() const;       // where the camera is: it looks along -z
    void projection(float* m16) const;   // OpenGL's: -1..1, right-handed
};

struct Hit { Node* node = nullptr; float distance = 0, u = 0, v = 0; V3 at, normal; int part = 0, triangle = 0; };

// ---- who draws
struct Backend
{
    virtual ~Backend() = default;
    virtual std::string card() = 0;
    virtual void meshGone(void* gpu) = 0;
    virtual void textureGone(void* gpu) = 0;
    virtual void materialGone(void* gpu) = 0;
    virtual void sceneNew(Scene&) = 0;
    virtual void sceneGone(Scene&) = 0;
    virtual void nodeNew(Node&) = 0;       // it has a mesh or a light now
    virtual void nodeGone(Node&) = 0;
    virtual void nodeMoved(Node&) = 0;     // its world matrix or flags changed
    virtual void nodeBones(Node&) = 0;
    virtual void nodeMorph(Node&) = 0;
    virtual void nodeMaterial(Node&, int part) = 0;
    virtual void lightChanged(Node&) = 0;
    virtual int viewNew(View&) = 0;
    virtual void viewGone(View&) = 0;
    virtual int render(View&) = 0;         // an error code
    virtual int blit(View&) = 0;           // over GameMaker's render target
    virtual void prepare(std::function<void()> done) = 0;
    virtual void tick() = 0;               // once per render3d_update
};
struct Files { std::string work, save; std::vector<std::uint8_t> (*read)(const std::string&) = nullptr; };
std::vector<std::uint8_t> readFile(const std::string& path);   // also looks beside the game and in its save folder

struct State
{
    Backend* back = nullptr;
    bool ready = false;
    int path = 0, errorCode = 0;
    std::string error;
    Files files;
    double stat[16] = {}, clock = 0;
    int nodes = 0;
    std::vector<Scene*> scenes;
    std::vector<View*> views;
};
extern State g;
double nowMs();

// ---- models (r3_model.cpp)
std::shared_ptr<Model> loadModelData(const std::string& path, const std::uint8_t* data, std::size_t size, std::string& error);   // any thread
void registerModel(const std::shared_ptr<Model>& m);   // gives handles
std::shared_ptr<Texture> decodePicture(const std::uint8_t* data, std::size_t size);
void finishPart(Part& p, bool tangents);   // box, normals when missing
std::shared_ptr<Mesh> makeBox(V3 size);
std::shared_ptr<Mesh> makeSphere(float r, int seg);
std::shared_ptr<Mesh> makePlane(float sx, float sy, float ru, float rv, int parts);
std::shared_ptr<Mesh> makeCylinder(float r0, float r1, float h, int seg);
std::shared_ptr<Mesh> makeCapsule(float r, float h, int seg);
std::shared_ptr<Mesh> makeTorus(float r, float tube, int seg);
int meshFromVertices(Mesh& m, const std::uint8_t* v, int count, int format, const std::uint8_t* idx, int indexCount, int indexType);
int vertexBytes(int format);

// ---- scenes (r3_scene.cpp)
Node* nodeNew(Scene* s, Node* parent);
void nodeDestroy(Node* n);
void nodeTouch(Node* n);                  // its placement or flags changed
void nodeSetMesh(Node* n, const std::shared_ptr<Mesh>& m, const std::vector<std::shared_ptr<Material>>& mats);
Node* instantiate(Scene* s, const std::shared_ptr<Model>& m);
M4 worldOf(Node* n);                      // right now, also before flush()
void setLocal(Node* n, const M4& m);      // kept as a matrix when it can't be taken apart
void flush(Scene* s);                     // world matrices, bones, morphs -> backend
void update(double seconds);
bool raycast(Scene* s, V3 o, V3 d, float far, std::uint32_t mask, Hit& hit);
Box boundsOf(Node* n);
void evenNormals(Mesh& m);   // fills Part::even
void skinVertices(const Node& n, const Part& p, std::vector<float>& pos, std::vector<float>* nrm, std::vector<float>* tan);
std::shared_ptr<Material> plainMaterial();

// ---- sky (r3_sky.cpp)
void skyFromColors(Sky& s, V3 top, V3 horizon, V3 ground);
std::vector<float> skyBlurred(const Sky& s, float blur);
bool skyFromPicture(Sky& s, const std::uint8_t* data, std::size_t size);

void skyAtlas(const Sky& s, std::uint8_t* rgba);   // 1024 x 1280, for the light path
Backend* makeLight();

void viewQuality(View& v, int q);

// ---- operations that GameMaker calls (r3_ops.cpp) are declared by extgen's GMRender3DInternal_native.h
}  // namespace r3
