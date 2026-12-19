// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class Render3DError : std::int32_t
    {
        Ok = 0,
        NotReady = -1,
        InvalidHandle = -2,
        WrongKind = -3,
        InvalidArgument = -4,
        NotFound = -5,
        InvalidData = -6,
        NotSupported = -7,
        BufferTooSmall = -8,
        OutOfMemory = -9,
        Graphics = -10
    };

    enum class Render3DPath : std::int32_t
    {
        Filament = 0,
        Light = 1,
        Best = 2
    };

    enum class Render3DKind : std::int32_t
    {
        None = 0,
        Scene = 1,
        View = 2,
        Model = 3,
        Node = 4,
        Material = 5,
        Mesh = 6,
        Texture = 7
    };

    enum class Render3DSky : std::int32_t
    {
        Strength = 0,
        Rotation = 1,
        Visible = 2,
        Blur = 3
    };

    enum class Render3DNode : std::int32_t
    {
        X = 0,
        Y = 1,
        Z = 2,
        RotationX = 3,
        RotationY = 4,
        RotationZ = 5,
        ScaleX = 6,
        ScaleY = 7,
        ScaleZ = 8,
        WorldX = 9,
        WorldY = 10,
        WorldZ = 11,
        Visible = 12,
        CastShadow = 13,
        ReceiveShadow = 14,
        Pickable = 15,
        Mask = 16,
        User = 17
    };

    enum class Render3DSpace : std::int32_t
    {
        Parent = 0,
        Model = 1,
        World = 2
    };

    enum class Render3DLayout : std::int32_t
    {
        Matrix = 0,
        Matrix3x4 = 1,
        Position = 2,
        PositionQuaternion = 3,
        PositionRotationScale = 4,
        PositionQuaternionScale = 5
    };

    enum class Render3DLight : std::int32_t
    {
        Sun = 0,
        Point = 1,
        Spot = 2
    };

    enum class Render3DLightParam : std::int32_t
    {
        Strength = 0,
        Range = 1,
        Radius = 2,
        Angle = 3,
        Blend = 4,
        CastShadow = 5,
        ShadowSize = 6,
        ShadowBias = 7,
        ShadowDistance = 8,
        ShadowSteps = 9
    };

    enum class Render3DMaterial : std::int32_t
    {
        Lit = 0,
        Unlit = 1,
        Glass = 2,
        Toon = 3,
        Water = 4
    };

    enum class Render3DMaterialParam : std::int32_t
    {
        Metal = 0,
        Roughness = 1,
        Specular = 2,
        Alpha = 3,
        AlphaCutoff = 4,
        AlphaMode = 5,
        DoubleSided = 6,
        NormalStrength = 7,
        Occlusion = 8,
        GlowStrength = 9,
        ClearCoat = 10,
        ClearCoatRoughness = 11,
        Transmission = 12,
        Ior = 13,
        Thickness = 14,
        TileX = 15,
        TileY = 16,
        OffsetX = 17,
        OffsetY = 18,
        ScrollX = 19,
        ScrollY = 20,
        ToonSteps = 21,
        OutlineWidth = 22,
        WaveHeight = 23,
        WaveLength = 24,
        WaveSpeed = 25,
        DepthWrite = 26,
        VertexColor = 27
    };

    enum class Render3DMaterialColor : std::int32_t
    {
        Base = 0,
        Glow = 1,
        Outline = 2,
        Deep = 3
    };

    enum class Render3DPicture : std::int32_t
    {
        Base = 0,
        Normal = 1,
        MetalRoughness = 2,
        Occlusion = 3,
        Glow = 4
    };

    enum class Render3DAnim : std::int32_t
    {
        Time = 0,
        Speed = 1,
        Loop = 2,
        Clip = 3,
        Seconds = 4,
        Playing = 5
    };

    enum class Render3DQuality : std::int32_t
    {
        Low = 0,
        Medium = 1,
        High = 2,
        Ultra = 3
    };

    enum class Render3DView : std::int32_t
    {
        Exposure = 0,
        ToneCurve = 1,
        Contrast = 2,
        Saturation = 3,
        Temperature = 4,
        Scale = 5,
        SmoothEdges = 6,
        Samples = 7,
        Temporal = 8,
        Shadows = 9,
        ShadowKind = 10,
        ShadowSoftness = 11,
        Bloom = 12,
        BloomSize = 13,
        Occlusion = 14,
        OcclusionRadius = 15,
        OcclusionQuality = 16,
        Reflections = 17,
        Refraction = 18,
        FogDensity = 19,
        FogStart = 20,
        FogHeight = 21,
        FogFalloff = 22,
        FogSun = 23,
        FocusDistance = 24,
        FocusBlur = 25,
        Vignette = 26,
        Grain = 27,
        Blur = 28,
        Outline = 29,
        Delay = 30,
        Mask = 31
    };

    enum class Render3DViewColor : std::int32_t
    {
        Background = 0,
        Fog = 1,
        Vignette = 2,
        Outline = 3
    };

    enum class Render3DTone : std::int32_t
    {
        Neutral = 0,
        Aces = 1,
        Filmic = 2,
        Agx = 3,
        Linear = 4
    };

    enum class Render3DShadow : std::int32_t
    {
        Hard = 0,
        Soft = 1,
        Real = 2
    };

    enum class Render3DVertex : std::int32_t
    {
        Position = 1,
        Normal = 2,
        Color = 4,
        Texcoord = 8,
        Tangent = 16,
        Texcoord2 = 32
    };

    enum class Render3DIndex : std::int32_t
    {
        None = 0,
        U16 = 1,
        U32 = 2
    };

    enum class Render3DStat : std::int32_t
    {
        Nodes = 0,
        Drawn = 1,
        DrawCalls = 2,
        Triangles = 3,
        UpdateMs = 4,
        RenderMs = 5,
        GraphicsMs = 6,
        WaitMs = 7,
        DelayFrames = 8
    };

}


namespace gm_structs
{
    struct Render3DVector;
    struct Render3DPoint;
    struct Render3DRay;
    struct Render3DHit;
    struct Render3DBounds;
    struct Render3DModelInfo;

    struct Render3DVector
    {
        double x;
        double y;
        double z;
    };

    struct Render3DPoint
    {
        double x;
        double y;
        double depth;
        bool visible;
    };

    struct Render3DRay
    {
        double x;
        double y;
        double z;
        double dx;
        double dy;
        double dz;
    };

    struct Render3DHit
    {
        double node;
        double root;
        double distance;
        double x;
        double y;
        double z;
        double nx;
        double ny;
        double nz;
        double u;
        double v;
        std::int32_t part;
        std::int32_t triangle;
    };

    struct Render3DBounds
    {
        double x1;
        double y1;
        double z1;
        double x2;
        double y2;
        double z2;
    };

    struct Render3DModelInfo
    {
        std::int32_t nodes;
        std::int32_t meshes;
        std::int32_t materials;
        std::int32_t textures;
        std::int32_t clips;
        std::int32_t bones;
        std::int32_t morphs;
        std::int32_t lights;
        std::int32_t cameras;
        std::int32_t vertices;
        std::int32_t triangles;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::Render3DVector>(gm::byteio::IByteWriter& _buf, const gm_structs::Render3DVector& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
    }

    template<>
    inline gm_structs::Render3DVector readValue<gm_structs::Render3DVector>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::Render3DVector obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::Render3DPoint>(gm::byteio::IByteWriter& _buf, const gm_structs::Render3DPoint& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.depth);
        gm::wire::codec::writeValue(_buf, obj.visible);
    }

    template<>
    inline gm_structs::Render3DPoint readValue<gm_structs::Render3DPoint>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::Render3DPoint obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.depth = gm::wire::codec::readValue<double>(_buf);
        obj.visible = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::Render3DRay>(gm::byteio::IByteWriter& _buf, const gm_structs::Render3DRay& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.dx);
        gm::wire::codec::writeValue(_buf, obj.dy);
        gm::wire::codec::writeValue(_buf, obj.dz);
    }

    template<>
    inline gm_structs::Render3DRay readValue<gm_structs::Render3DRay>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::Render3DRay obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.dx = gm::wire::codec::readValue<double>(_buf);
        obj.dy = gm::wire::codec::readValue<double>(_buf);
        obj.dz = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::Render3DHit>(gm::byteio::IByteWriter& _buf, const gm_structs::Render3DHit& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.node);
        gm::wire::codec::writeValue(_buf, obj.root);
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.nx);
        gm::wire::codec::writeValue(_buf, obj.ny);
        gm::wire::codec::writeValue(_buf, obj.nz);
        gm::wire::codec::writeValue(_buf, obj.u);
        gm::wire::codec::writeValue(_buf, obj.v);
        gm::wire::codec::writeValue(_buf, obj.part);
        gm::wire::codec::writeValue(_buf, obj.triangle);
    }

    template<>
    inline gm_structs::Render3DHit readValue<gm_structs::Render3DHit>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::Render3DHit obj;
        obj.node = gm::wire::codec::readValue<double>(_buf);
        obj.root = gm::wire::codec::readValue<double>(_buf);
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.nx = gm::wire::codec::readValue<double>(_buf);
        obj.ny = gm::wire::codec::readValue<double>(_buf);
        obj.nz = gm::wire::codec::readValue<double>(_buf);
        obj.u = gm::wire::codec::readValue<double>(_buf);
        obj.v = gm::wire::codec::readValue<double>(_buf);
        obj.part = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.triangle = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::Render3DBounds>(gm::byteio::IByteWriter& _buf, const gm_structs::Render3DBounds& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x1);
        gm::wire::codec::writeValue(_buf, obj.y1);
        gm::wire::codec::writeValue(_buf, obj.z1);
        gm::wire::codec::writeValue(_buf, obj.x2);
        gm::wire::codec::writeValue(_buf, obj.y2);
        gm::wire::codec::writeValue(_buf, obj.z2);
    }

    template<>
    inline gm_structs::Render3DBounds readValue<gm_structs::Render3DBounds>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::Render3DBounds obj;
        obj.x1 = gm::wire::codec::readValue<double>(_buf);
        obj.y1 = gm::wire::codec::readValue<double>(_buf);
        obj.z1 = gm::wire::codec::readValue<double>(_buf);
        obj.x2 = gm::wire::codec::readValue<double>(_buf);
        obj.y2 = gm::wire::codec::readValue<double>(_buf);
        obj.z2 = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::Render3DModelInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::Render3DModelInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.nodes);
        gm::wire::codec::writeValue(_buf, obj.meshes);
        gm::wire::codec::writeValue(_buf, obj.materials);
        gm::wire::codec::writeValue(_buf, obj.textures);
        gm::wire::codec::writeValue(_buf, obj.clips);
        gm::wire::codec::writeValue(_buf, obj.bones);
        gm::wire::codec::writeValue(_buf, obj.morphs);
        gm::wire::codec::writeValue(_buf, obj.lights);
        gm::wire::codec::writeValue(_buf, obj.cameras);
        gm::wire::codec::writeValue(_buf, obj.vertices);
        gm::wire::codec::writeValue(_buf, obj.triangles);
    }

    template<>
    inline gm_structs::Render3DModelInfo readValue<gm_structs::Render3DModelInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::Render3DModelInfo obj;
        obj.nodes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.meshes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.materials = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.textures = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.clips = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bones = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.morphs = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.lights = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.cameras = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.vertices = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.triangles = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::Render3DVector>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::Render3DPoint>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::Render3DRay>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::Render3DHit>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::Render3DBounds>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::Render3DModelInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

}

std::int32_t __render3d_set_graphics(std::int64_t device, std::int64_t context);
std::int32_t __render3d_set_files(std::string_view working_folder, std::string_view save_folder);
std::int32_t __render3d_init(std::int32_t path);
bool __render3d_supports(std::int32_t path);
std::int32_t render3d_shutdown();
bool render3d_is_ready();
std::int32_t render3d_get_path();
std::string render3d_get_version();
std::string render3d_get_card();
std::string render3d_last_error();
std::int32_t render3d_last_error_code();
bool render3d_is_valid(double handle);
std::int32_t render3d_handle_kind(double handle);
std::int32_t render3d_update(double seconds);
double render3d_get_stat(std::int32_t stat);
std::int32_t render3d_prepare(const std::optional<gm::wire::GMFunction>& callback);
double render3d_scene_create();
std::int32_t render3d_scene_destroy(double scene);
std::int32_t render3d_scene_set(double scene, std::int32_t param, double value);
double render3d_scene_get(double scene, std::int32_t param);
std::int32_t render3d_scene_set_sky_colors(double scene, double top, double horizon, double ground);
std::int32_t render3d_scene_load_sky(double scene, std::string_view path);
std::int32_t render3d_scene_load_sky_buffer(double scene, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
std::optional<gm_structs::Render3DHit> render3d_scene_raycast(double scene, double x, double y, double z, double dx, double dy, double dz, double distance, double mask);
double render3d_model_load(std::string_view path);
double render3d_model_load_buffer(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
std::int32_t render3d_model_load_async(std::string_view path, const gm::wire::GMFunction& callback);
std::int32_t render3d_model_destroy(double model);
std::optional<gm_structs::Render3DModelInfo> render3d_model_get_info(double model);
std::optional<gm_structs::Render3DBounds> render3d_model_get_bounds(double model);
std::string render3d_model_get_clip_name(double model, std::int32_t clip);
double render3d_model_get_clip_seconds(double model, std::int32_t clip);
std::int32_t render3d_model_find_clip(double model, std::string_view name);
double render3d_model_get_material(double model, std::int32_t index);
double render3d_model_find_material(double model, std::string_view name);
double render3d_mesh_create_box(double size_x, double size_y, double size_z);
double render3d_mesh_create_sphere(double radius, std::int32_t segments);
double render3d_mesh_create_plane(double size_x, double size_y, double repeat_x, double repeat_y, std::int32_t parts);
double render3d_mesh_create_cylinder(double radius_bottom, double radius_top, double height, std::int32_t segments);
double render3d_mesh_create_capsule(double radius, double height, std::int32_t segments);
double render3d_mesh_create_torus(double radius, double tube, std::int32_t segments);
double render3d_mesh_create_buffer(gm::wire::GMBuffer vertices, std::int32_t offset, std::int32_t count, std::int32_t format, gm::wire::GMBuffer indices, std::int32_t index_offset, std::int32_t index_count, std::int32_t index_type);
std::int32_t render3d_mesh_update(double mesh, gm::wire::GMBuffer vertices, std::int32_t offset);
std::int32_t render3d_mesh_destroy(double mesh);
std::optional<gm_structs::Render3DBounds> render3d_mesh_get_bounds(double mesh);
double render3d_node_create(double scene, double parent);
double render3d_node_create_model(double scene, double model);
double render3d_node_create_mesh(double scene, double mesh, double material);
double render3d_node_create_light(double scene, std::int32_t kind);
std::int32_t render3d_node_create_many(double scene, double source, double material, std::int32_t count, gm::wire::GMBuffer handles, std::int32_t offset);
std::int32_t render3d_node_destroy(double node);
std::int32_t render3d_node_set_position(double node, double x, double y, double z);
std::int32_t render3d_node_set_rotation(double node, double xrotation, double yrotation, double zrotation);
std::int32_t render3d_node_set_quaternion(double node, double x, double y, double z, double w);
std::int32_t render3d_node_set_scale(double node, double x, double y, double z);
std::int32_t render3d_node_set_transform(double node, double x, double y, double z, double xrotation, double yrotation, double zrotation, double xscale, double yscale, double zscale);
std::int32_t render3d_node_look_at(double node, double x, double y, double z);
std::int32_t render3d_node_set_extra_rotation(double node, double xrotation, double yrotation, double zrotation);
std::int32_t render3d_node_set_motion(double node, double x, double y, double z, double spin_x, double spin_y, double spin_z);
std::int32_t render3d_node_set(double node, std::int32_t param, double value);
double render3d_node_get(double node, std::int32_t param);
std::optional<gm_structs::Render3DVector> render3d_node_to_world(double node, double x, double y, double z);
std::int32_t render3d_node_set_parent(double node, double parent, bool keep);
double render3d_node_get_parent(double node);
double render3d_node_get_scene(double node);
std::int32_t render3d_node_count_children(double node);
double render3d_node_get_child(double node, std::int32_t index);
double render3d_node_find(double node, std::string_view name);
std::string render3d_node_get_name(double node);
std::int32_t render3d_node_set_name(double node, std::string_view name);
std::optional<gm_structs::Render3DBounds> render3d_node_get_bounds(double node);
std::int32_t render3d_node_set_material(double node, std::int32_t part, double material);
double render3d_node_get_material(double node, std::int32_t part);
std::int32_t render3d_node_set_morph(double node, std::int32_t index, double weight);
std::int32_t render3d_node_find_morph(double node, std::string_view name);
std::int32_t render3d_nodes_set_transforms(gm::wire::GMBuffer handles, std::int32_t handles_offset, std::int32_t count, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t stride, std::int32_t layout, std::int32_t space);
std::int32_t render3d_nodes_set_motions(gm::wire::GMBuffer handles, std::int32_t handles_offset, std::int32_t count, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t render3d_nodes_write_matrices(gm::wire::GMBuffer handles, std::int32_t handles_offset, std::int32_t count, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t space);
std::int32_t render3d_anim_play(double node, std::int32_t clip, bool loop, double speed, double fade);
std::int32_t render3d_anim_stop(double node);
std::int32_t render3d_anim_set(double node, std::int32_t param, double value);
double render3d_anim_get(double node, std::int32_t param);
std::int32_t render3d_anim_on_end(double node, const std::optional<gm::wire::GMFunction>& callback);
std::int32_t render3d_light_set(double node, std::int32_t param, double value);
double render3d_light_get(double node, std::int32_t param);
std::int32_t render3d_light_set_color(double node, double color);
double render3d_material_create(std::int32_t kind);
double render3d_material_clone(double material);
std::int32_t render3d_material_destroy(double material);
std::int32_t render3d_material_set(double material, std::int32_t param, double value);
double render3d_material_get(double material, std::int32_t param);
std::int32_t render3d_material_set_color(double material, std::int32_t param, double color);
std::int32_t render3d_material_set_texture(double material, std::int32_t picture, double texture);
double render3d_texture_load(std::string_view path);
double render3d_texture_load_buffer(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
double render3d_texture_create(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t width, std::int32_t height);
std::int32_t render3d_texture_update(double texture, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t render3d_texture_destroy(double texture);
std::int32_t render3d_texture_set_sampling(double texture, bool repeats, bool smooth);
double render3d_view_create(double scene, std::int32_t width, std::int32_t height);
std::int32_t __render3d_view_destroy(double view);
std::int32_t render3d_view_set_size(double view, std::int32_t width, std::int32_t height);
std::int32_t render3d_view_get_width(double view);
std::int32_t render3d_view_get_height(double view);
double render3d_view_get_scene(double view);
std::int32_t render3d_view_set_scene(double view, double scene);
std::int32_t render3d_view_set_camera(double view, double x, double y, double z, double to_x, double to_y, double to_z);
std::int32_t render3d_view_set_up(double view, double x, double y, double z);
std::int32_t render3d_view_set_camera_node(double view, double node);
std::int32_t render3d_view_set_lens(double view, double angle, double near_distance, double far_distance);
std::int32_t render3d_view_set_ortho(double view, double height, double near_distance, double far_distance);
std::int32_t render3d_view_set(double view, std::int32_t param, double value);
double render3d_view_get(double view, std::int32_t param);
std::int32_t render3d_view_set_color(double view, std::int32_t param, double color, double alpha);
std::int32_t render3d_view_set_quality(double view, std::int32_t quality);
std::optional<gm_structs::Render3DPoint> render3d_view_to_screen(double view, double x, double y, double z);
std::optional<gm_structs::Render3DRay> render3d_view_to_ray(double view, double x, double y);
std::optional<gm_structs::Render3DHit> render3d_view_pick(double view, double x, double y, double mask);
std::int32_t render3d_view_write_matrices(double view, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t __render3d_view_render(double view);
std::int32_t __render3d_view_blit(double view);
std::int32_t __render3d_light_frame(double view, gm::wire::GMBuffer buffer);
std::int32_t __render3d_light_mesh(double part, std::int32_t copies, double node, gm::wire::GMBuffer buffer);
std::int32_t __render3d_light_material(double material, gm::wire::GMBuffer buffer);
std::int32_t __render3d_light_texture(double texture, gm::wire::GMBuffer buffer);
std::int32_t __render3d_light_sky(double scene, gm::wire::GMBuffer buffer);
