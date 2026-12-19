// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMRender3DInternal_native.h"
#include "GMRender3DInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRender3D_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRender3D_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE____render3d_set_graphics(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: device, type: Int64
    std::int64_t device = gm::wire::codec::readValue<std::int64_t>(__br);

    // field: context, type: Int64
    std::int64_t context = gm::wire::codec::readValue<std::int64_t>(__br);

    auto&& __result = __render3d_set_graphics(device, context);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_set_files(char* working_folder, char* save_folder)
{
    auto&& __result = __render3d_set_files(working_folder, save_folder);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_init(double path)
{
    auto&& __result = __render3d_init(static_cast<std::int32_t>(path));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_supports(double path)
{
    auto&& __result = __render3d_supports(static_cast<std::int32_t>(path));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_shutdown()
{
    auto&& __result = render3d_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_is_ready()
{
    auto&& __result = render3d_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_get_path()
{
    auto&& __result = render3d_get_path();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__render3d_get_version()
{
    static std::string __result;
    __result = render3d_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__render3d_get_card()
{
    static std::string __result;
    __result = render3d_get_card();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__render3d_last_error()
{
    static std::string __result;
    __result = render3d_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__render3d_last_error_code()
{
    auto&& __result = render3d_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_is_valid(double handle)
{
    auto&& __result = render3d_is_valid(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_handle_kind(double handle)
{
    auto&& __result = render3d_handle_kind(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_update(double seconds)
{
    auto&& __result = render3d_update(static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_get_stat(double stat)
{
    auto&& __result = render3d_get_stat(static_cast<std::int32_t>(stat));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_prepare(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = render3d_prepare(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_scene_create()
{
    auto&& __result = render3d_scene_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_scene_destroy(double scene)
{
    auto&& __result = render3d_scene_destroy(static_cast<double>(scene));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_scene_set(double scene, double param, double value)
{
    auto&& __result = render3d_scene_set(static_cast<double>(scene), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_scene_get(double scene, double param)
{
    auto&& __result = render3d_scene_get(static_cast<double>(scene), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_scene_set_sky_colors(double scene, double top, double horizon, double ground)
{
    auto&& __result = render3d_scene_set_sky_colors(static_cast<double>(scene), static_cast<double>(top), static_cast<double>(horizon), static_cast<double>(ground));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_scene_load_sky(double scene, char* path)
{
    auto&& __result = render3d_scene_load_sky(static_cast<double>(scene), path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_scene_load_sky_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: scene, type: Float64
    double scene = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_scene_load_sky_buffer(scene, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_scene_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: scene, type: Float64
    double scene = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: distance, type: Float64
    double distance = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    auto&& __result = render3d_scene_raycast(scene, x, y, z, dx, dy, dz, distance, mask);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DHit>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__render3d_model_load(char* path)
{
    auto&& __result = render3d_model_load(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_model_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_model_load_buffer(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_model_load_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = render3d_model_load_async(path, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_model_destroy(double model)
{
    auto&& __result = render3d_model_destroy(static_cast<double>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_model_get_info(double model, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = render3d_model_get_info(static_cast<double>(model));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DModelInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__render3d_model_get_bounds(double model, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = render3d_model_get_bounds(static_cast<double>(model));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DBounds>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__render3d_model_get_clip_name(double model, double clip)
{
    static std::string __result;
    __result = render3d_model_get_clip_name(static_cast<double>(model), static_cast<std::int32_t>(clip));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__render3d_model_get_clip_seconds(double model, double clip)
{
    auto&& __result = render3d_model_get_clip_seconds(static_cast<double>(model), static_cast<std::int32_t>(clip));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_model_find_clip(double model, char* name)
{
    auto&& __result = render3d_model_find_clip(static_cast<double>(model), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_model_get_material(double model, double index)
{
    auto&& __result = render3d_model_get_material(static_cast<double>(model), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_model_find_material(double model, char* name)
{
    auto&& __result = render3d_model_find_material(static_cast<double>(model), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_create_box(double size_x, double size_y, double size_z)
{
    auto&& __result = render3d_mesh_create_box(static_cast<double>(size_x), static_cast<double>(size_y), static_cast<double>(size_z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_create_sphere(double radius, double segments)
{
    auto&& __result = render3d_mesh_create_sphere(static_cast<double>(radius), static_cast<std::int32_t>(segments));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_create_plane(double size_x, double size_y, double repeat_x, double repeat_y, double parts)
{
    auto&& __result = render3d_mesh_create_plane(static_cast<double>(size_x), static_cast<double>(size_y), static_cast<double>(repeat_x), static_cast<double>(repeat_y), static_cast<std::int32_t>(parts));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_create_cylinder(double radius_bottom, double radius_top, double height, double segments)
{
    auto&& __result = render3d_mesh_create_cylinder(static_cast<double>(radius_bottom), static_cast<double>(radius_top), static_cast<double>(height), static_cast<std::int32_t>(segments));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_create_capsule(double radius, double height, double segments)
{
    auto&& __result = render3d_mesh_create_capsule(static_cast<double>(radius), static_cast<double>(height), static_cast<std::int32_t>(segments));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_create_torus(double radius, double tube, double segments)
{
    auto&& __result = render3d_mesh_create_torus(static_cast<double>(radius), static_cast<double>(tube), static_cast<std::int32_t>(segments));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_create_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: vertices, type: Buffer
    gm::wire::GMBuffer vertices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: Int32
    std::int32_t format = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: indices, type: Buffer
    gm::wire::GMBuffer indices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: index_offset, type: Int32
    std::int32_t index_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: index_count, type: Int32
    std::int32_t index_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: index_type, type: Int32
    std::int32_t index_type = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_mesh_create_buffer(vertices, offset, count, format, indices, index_offset, index_count, index_type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_update(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: mesh, type: Float64
    double mesh = gm::wire::codec::readValue<double>(__br);

    // field: vertices, type: Buffer
    gm::wire::GMBuffer vertices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_mesh_update(mesh, vertices, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_destroy(double mesh)
{
    auto&& __result = render3d_mesh_destroy(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_mesh_get_bounds(double mesh, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = render3d_mesh_get_bounds(static_cast<double>(mesh));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DBounds>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__render3d_node_create(double scene, double parent)
{
    auto&& __result = render3d_node_create(static_cast<double>(scene), static_cast<double>(parent));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_create_model(double scene, double model)
{
    auto&& __result = render3d_node_create_model(static_cast<double>(scene), static_cast<double>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_create_mesh(double scene, double mesh, double material)
{
    auto&& __result = render3d_node_create_mesh(static_cast<double>(scene), static_cast<double>(mesh), static_cast<double>(material));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_create_light(double scene, double kind)
{
    auto&& __result = render3d_node_create_light(static_cast<double>(scene), static_cast<std::int32_t>(kind));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_create_many(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: scene, type: Float64
    double scene = gm::wire::codec::readValue<double>(__br);

    // field: source, type: Float64
    double source = gm::wire::codec::readValue<double>(__br);

    // field: material, type: Float64
    double material = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: handles, type: Buffer
    gm::wire::GMBuffer handles = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_node_create_many(scene, source, material, count, handles, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_destroy(double node)
{
    auto&& __result = render3d_node_destroy(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_position(double node, double x, double y, double z)
{
    auto&& __result = render3d_node_set_position(static_cast<double>(node), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_rotation(double node, double xrotation, double yrotation, double zrotation)
{
    auto&& __result = render3d_node_set_rotation(static_cast<double>(node), static_cast<double>(xrotation), static_cast<double>(yrotation), static_cast<double>(zrotation));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_quaternion(double node, double x, double y, double z, double w)
{
    auto&& __result = render3d_node_set_quaternion(static_cast<double>(node), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(w));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_scale(double node, double x, double y, double z)
{
    auto&& __result = render3d_node_set_scale(static_cast<double>(node), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_transform(double node, double x, double y, double z, double xrotation, double yrotation, double zrotation, double xscale, double yscale, double zscale)
{
    auto&& __result = render3d_node_set_transform(static_cast<double>(node), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(xrotation), static_cast<double>(yrotation), static_cast<double>(zrotation), static_cast<double>(xscale), static_cast<double>(yscale), static_cast<double>(zscale));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_look_at(double node, double x, double y, double z)
{
    auto&& __result = render3d_node_look_at(static_cast<double>(node), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_extra_rotation(double node, double xrotation, double yrotation, double zrotation)
{
    auto&& __result = render3d_node_set_extra_rotation(static_cast<double>(node), static_cast<double>(xrotation), static_cast<double>(yrotation), static_cast<double>(zrotation));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_motion(double node, double x, double y, double z, double spin_x, double spin_y, double spin_z)
{
    auto&& __result = render3d_node_set_motion(static_cast<double>(node), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(spin_x), static_cast<double>(spin_y), static_cast<double>(spin_z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set(double node, double param, double value)
{
    auto&& __result = render3d_node_set(static_cast<double>(node), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_get(double node, double param)
{
    auto&& __result = render3d_node_get(static_cast<double>(node), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_to_world(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: node, type: Float64
    double node = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    auto&& __result = render3d_node_to_world(node, x, y, z);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DVector>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_parent(double node, double parent, double keep)
{
    auto&& __result = render3d_node_set_parent(static_cast<double>(node), static_cast<double>(parent), static_cast<bool>(keep));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_get_parent(double node)
{
    auto&& __result = render3d_node_get_parent(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_get_scene(double node)
{
    auto&& __result = render3d_node_get_scene(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_count_children(double node)
{
    auto&& __result = render3d_node_count_children(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_get_child(double node, double index)
{
    auto&& __result = render3d_node_get_child(static_cast<double>(node), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_find(double node, char* name)
{
    auto&& __result = render3d_node_find(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__render3d_node_get_name(double node)
{
    static std::string __result;
    __result = render3d_node_get_name(static_cast<double>(node));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_name(double node, char* name)
{
    auto&& __result = render3d_node_set_name(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_get_bounds(double node, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = render3d_node_get_bounds(static_cast<double>(node));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DBounds>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_material(double node, double part, double material)
{
    auto&& __result = render3d_node_set_material(static_cast<double>(node), static_cast<std::int32_t>(part), static_cast<double>(material));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_get_material(double node, double part)
{
    auto&& __result = render3d_node_get_material(static_cast<double>(node), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_set_morph(double node, double index, double weight)
{
    auto&& __result = render3d_node_set_morph(static_cast<double>(node), static_cast<std::int32_t>(index), static_cast<double>(weight));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_node_find_morph(double node, char* name)
{
    auto&& __result = render3d_node_find_morph(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_nodes_set_transforms(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handles, type: Buffer
    gm::wire::GMBuffer handles = __buffer_queue.front();
    __buffer_queue.pop();

    // field: handles_offset, type: Int32
    std::int32_t handles_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: layout, type: Int32
    std::int32_t layout = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: space, type: Int32
    std::int32_t space = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_nodes_set_transforms(handles, handles_offset, count, buffer, offset, stride, layout, space);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_nodes_set_motions(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handles, type: Buffer
    gm::wire::GMBuffer handles = __buffer_queue.front();
    __buffer_queue.pop();

    // field: handles_offset, type: Int32
    std::int32_t handles_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_nodes_set_motions(handles, handles_offset, count, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_nodes_write_matrices(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handles, type: Buffer
    gm::wire::GMBuffer handles = __buffer_queue.front();
    __buffer_queue.pop();

    // field: handles_offset, type: Int32
    std::int32_t handles_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: space, type: Int32
    std::int32_t space = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_nodes_write_matrices(handles, handles_offset, count, buffer, offset, space);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_anim_play(double node, double clip, double loop, double speed, double fade)
{
    auto&& __result = render3d_anim_play(static_cast<double>(node), static_cast<std::int32_t>(clip), static_cast<bool>(loop), static_cast<double>(speed), static_cast<double>(fade));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_anim_stop(double node)
{
    auto&& __result = render3d_anim_stop(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_anim_set(double node, double param, double value)
{
    auto&& __result = render3d_anim_set(static_cast<double>(node), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_anim_get(double node, double param)
{
    auto&& __result = render3d_anim_get(static_cast<double>(node), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_anim_on_end(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: node, type: Float64
    double node = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = render3d_anim_on_end(node, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_light_set(double node, double param, double value)
{
    auto&& __result = render3d_light_set(static_cast<double>(node), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_light_get(double node, double param)
{
    auto&& __result = render3d_light_get(static_cast<double>(node), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_light_set_color(double node, double color)
{
    auto&& __result = render3d_light_set_color(static_cast<double>(node), static_cast<double>(color));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_material_create(double kind)
{
    auto&& __result = render3d_material_create(static_cast<std::int32_t>(kind));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_material_clone(double material)
{
    auto&& __result = render3d_material_clone(static_cast<double>(material));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_material_destroy(double material)
{
    auto&& __result = render3d_material_destroy(static_cast<double>(material));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_material_set(double material, double param, double value)
{
    auto&& __result = render3d_material_set(static_cast<double>(material), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_material_get(double material, double param)
{
    auto&& __result = render3d_material_get(static_cast<double>(material), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_material_set_color(double material, double param, double color)
{
    auto&& __result = render3d_material_set_color(static_cast<double>(material), static_cast<std::int32_t>(param), static_cast<double>(color));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_material_set_texture(double material, double picture, double texture)
{
    auto&& __result = render3d_material_set_texture(static_cast<double>(material), static_cast<std::int32_t>(picture), static_cast<double>(texture));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_texture_load(char* path)
{
    auto&& __result = render3d_texture_load(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_texture_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_texture_load_buffer(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_texture_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_texture_create(buffer, offset, width, height);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_texture_update(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: texture, type: Float64
    double texture = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_texture_update(texture, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_texture_destroy(double texture)
{
    auto&& __result = render3d_texture_destroy(static_cast<double>(texture));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_texture_set_sampling(double texture, double repeats, double smooth)
{
    auto&& __result = render3d_texture_set_sampling(static_cast<double>(texture), static_cast<bool>(repeats), static_cast<bool>(smooth));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_create(double scene, double width, double height)
{
    auto&& __result = render3d_view_create(static_cast<double>(scene), static_cast<std::int32_t>(width), static_cast<std::int32_t>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_view_destroy(double view)
{
    auto&& __result = __render3d_view_destroy(static_cast<double>(view));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_size(double view, double width, double height)
{
    auto&& __result = render3d_view_set_size(static_cast<double>(view), static_cast<std::int32_t>(width), static_cast<std::int32_t>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_get_width(double view)
{
    auto&& __result = render3d_view_get_width(static_cast<double>(view));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_get_height(double view)
{
    auto&& __result = render3d_view_get_height(static_cast<double>(view));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_get_scene(double view)
{
    auto&& __result = render3d_view_get_scene(static_cast<double>(view));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_scene(double view, double scene)
{
    auto&& __result = render3d_view_set_scene(static_cast<double>(view), static_cast<double>(scene));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_camera(double view, double x, double y, double z, double to_x, double to_y, double to_z)
{
    auto&& __result = render3d_view_set_camera(static_cast<double>(view), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(to_x), static_cast<double>(to_y), static_cast<double>(to_z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_up(double view, double x, double y, double z)
{
    auto&& __result = render3d_view_set_up(static_cast<double>(view), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_camera_node(double view, double node)
{
    auto&& __result = render3d_view_set_camera_node(static_cast<double>(view), static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_lens(double view, double angle, double near_distance, double far_distance)
{
    auto&& __result = render3d_view_set_lens(static_cast<double>(view), static_cast<double>(angle), static_cast<double>(near_distance), static_cast<double>(far_distance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_ortho(double view, double height, double near_distance, double far_distance)
{
    auto&& __result = render3d_view_set_ortho(static_cast<double>(view), static_cast<double>(height), static_cast<double>(near_distance), static_cast<double>(far_distance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set(double view, double param, double value)
{
    auto&& __result = render3d_view_set(static_cast<double>(view), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_get(double view, double param)
{
    auto&& __result = render3d_view_get(static_cast<double>(view), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_color(double view, double param, double color, double alpha)
{
    auto&& __result = render3d_view_set_color(static_cast<double>(view), static_cast<std::int32_t>(param), static_cast<double>(color), static_cast<double>(alpha));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_set_quality(double view, double quality)
{
    auto&& __result = render3d_view_set_quality(static_cast<double>(view), static_cast<std::int32_t>(quality));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__render3d_view_to_screen(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: view, type: Float64
    double view = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    auto&& __result = render3d_view_to_screen(view, x, y, z);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DPoint>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__render3d_view_to_ray(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: view, type: Float64
    double view = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    auto&& __result = render3d_view_to_ray(view, x, y);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DRay>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__render3d_view_pick(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: view, type: Float64
    double view = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    auto&& __result = render3d_view_pick(view, x, y, mask);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct Render3DHit>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__render3d_view_write_matrices(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: view, type: Float64
    double view = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = render3d_view_write_matrices(view, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_view_render(double view)
{
    auto&& __result = __render3d_view_render(static_cast<double>(view));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_view_blit(double view)
{
    auto&& __result = __render3d_view_blit(static_cast<double>(view));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_light_frame(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: view, type: Float64
    double view = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __render3d_light_frame(view, buffer);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_light_mesh(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: part, type: Float64
    double part = gm::wire::codec::readValue<double>(__br);

    // field: copies, type: Int32
    std::int32_t copies = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: node, type: Float64
    double node = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __render3d_light_mesh(part, copies, node, buffer);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_light_material(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: material, type: Float64
    double material = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __render3d_light_material(material, buffer);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_light_texture(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: texture, type: Float64
    double texture = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __render3d_light_texture(texture, buffer);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____render3d_light_sky(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: scene, type: Float64
    double scene = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __render3d_light_sky(scene, buffer);
    return static_cast<double>(__result);
}

