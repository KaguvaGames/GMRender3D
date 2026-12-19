package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMRender3DBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMRender3DInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMRender3D_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMRender3D_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMRender3D_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMRender3D_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____render3d_set_graphics(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____render3d_set_graphics(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____render3d_set_files(String working_folder, String save_folder)
    {
        return __EXT_JNI____render3d_set_files(working_folder, save_folder);
    }
    public double __EXT_NATIVE____render3d_init(double path)
    {
        return __EXT_JNI____render3d_init(path);
    }
    public double __EXT_NATIVE____render3d_supports(double path)
    {
        return __EXT_JNI____render3d_supports(path);
    }
    public double __EXT_NATIVE__render3d_shutdown()
    {
        return __EXT_JNI__render3d_shutdown();
    }
    public double __EXT_NATIVE__render3d_is_ready()
    {
        return __EXT_JNI__render3d_is_ready();
    }
    public double __EXT_NATIVE__render3d_get_path()
    {
        return __EXT_JNI__render3d_get_path();
    }
    public String __EXT_NATIVE__render3d_get_version()
    {
        return __EXT_JNI__render3d_get_version();
    }
    public String __EXT_NATIVE__render3d_get_card()
    {
        return __EXT_JNI__render3d_get_card();
    }
    public String __EXT_NATIVE__render3d_last_error()
    {
        return __EXT_JNI__render3d_last_error();
    }
    public double __EXT_NATIVE__render3d_last_error_code()
    {
        return __EXT_JNI__render3d_last_error_code();
    }
    public double __EXT_NATIVE__render3d_is_valid(double handle)
    {
        return __EXT_JNI__render3d_is_valid(handle);
    }
    public double __EXT_NATIVE__render3d_handle_kind(double handle)
    {
        return __EXT_JNI__render3d_handle_kind(handle);
    }
    public double __EXT_NATIVE__render3d_update(double seconds)
    {
        return __EXT_JNI__render3d_update(seconds);
    }
    public double __EXT_NATIVE__render3d_get_stat(double stat)
    {
        return __EXT_JNI__render3d_get_stat(stat);
    }
    public double __EXT_NATIVE__render3d_prepare(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_prepare(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_scene_create()
    {
        return __EXT_JNI__render3d_scene_create();
    }
    public double __EXT_NATIVE__render3d_scene_destroy(double scene)
    {
        return __EXT_JNI__render3d_scene_destroy(scene);
    }
    public double __EXT_NATIVE__render3d_scene_set(double scene, double param, double value)
    {
        return __EXT_JNI__render3d_scene_set(scene, param, value);
    }
    public double __EXT_NATIVE__render3d_scene_get(double scene, double param)
    {
        return __EXT_JNI__render3d_scene_get(scene, param);
    }
    public double __EXT_NATIVE__render3d_scene_set_sky_colors(double scene, double top, double horizon, double ground)
    {
        return __EXT_JNI__render3d_scene_set_sky_colors(scene, top, horizon, ground);
    }
    public double __EXT_NATIVE__render3d_scene_load_sky(double scene, String path)
    {
        return __EXT_JNI__render3d_scene_load_sky(scene, path);
    }
    public double __EXT_NATIVE__render3d_scene_load_sky_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_scene_load_sky_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_scene_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_scene_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__render3d_model_load(String path)
    {
        return __EXT_JNI__render3d_model_load(path);
    }
    public double __EXT_NATIVE__render3d_model_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_model_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_model_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_model_load_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_model_destroy(double model)
    {
        return __EXT_JNI__render3d_model_destroy(model);
    }
    public double __EXT_NATIVE__render3d_model_get_info(double model, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_model_get_info(model, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__render3d_model_get_bounds(double model, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_model_get_bounds(model, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__render3d_model_get_clip_name(double model, double clip)
    {
        return __EXT_JNI__render3d_model_get_clip_name(model, clip);
    }
    public double __EXT_NATIVE__render3d_model_get_clip_seconds(double model, double clip)
    {
        return __EXT_JNI__render3d_model_get_clip_seconds(model, clip);
    }
    public double __EXT_NATIVE__render3d_model_find_clip(double model, String name)
    {
        return __EXT_JNI__render3d_model_find_clip(model, name);
    }
    public double __EXT_NATIVE__render3d_model_get_material(double model, double index)
    {
        return __EXT_JNI__render3d_model_get_material(model, index);
    }
    public double __EXT_NATIVE__render3d_model_find_material(double model, String name)
    {
        return __EXT_JNI__render3d_model_find_material(model, name);
    }
    public double __EXT_NATIVE__render3d_mesh_create_box(double size_x, double size_y, double size_z)
    {
        return __EXT_JNI__render3d_mesh_create_box(size_x, size_y, size_z);
    }
    public double __EXT_NATIVE__render3d_mesh_create_sphere(double radius, double segments)
    {
        return __EXT_JNI__render3d_mesh_create_sphere(radius, segments);
    }
    public double __EXT_NATIVE__render3d_mesh_create_plane(double size_x, double size_y, double repeat_x, double repeat_y, double parts)
    {
        return __EXT_JNI__render3d_mesh_create_plane(size_x, size_y, repeat_x, repeat_y, parts);
    }
    public double __EXT_NATIVE__render3d_mesh_create_cylinder(double radius_bottom, double radius_top, double height, double segments)
    {
        return __EXT_JNI__render3d_mesh_create_cylinder(radius_bottom, radius_top, height, segments);
    }
    public double __EXT_NATIVE__render3d_mesh_create_capsule(double radius, double height, double segments)
    {
        return __EXT_JNI__render3d_mesh_create_capsule(radius, height, segments);
    }
    public double __EXT_NATIVE__render3d_mesh_create_torus(double radius, double tube, double segments)
    {
        return __EXT_JNI__render3d_mesh_create_torus(radius, tube, segments);
    }
    public double __EXT_NATIVE__render3d_mesh_create_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_mesh_create_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_mesh_update(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_mesh_update(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_mesh_destroy(double mesh)
    {
        return __EXT_JNI__render3d_mesh_destroy(mesh);
    }
    public double __EXT_NATIVE__render3d_mesh_get_bounds(double mesh, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_mesh_get_bounds(mesh, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__render3d_node_create(double scene, double parent)
    {
        return __EXT_JNI__render3d_node_create(scene, parent);
    }
    public double __EXT_NATIVE__render3d_node_create_model(double scene, double model)
    {
        return __EXT_JNI__render3d_node_create_model(scene, model);
    }
    public double __EXT_NATIVE__render3d_node_create_mesh(double scene, double mesh, double material)
    {
        return __EXT_JNI__render3d_node_create_mesh(scene, mesh, material);
    }
    public double __EXT_NATIVE__render3d_node_create_light(double scene, double kind)
    {
        return __EXT_JNI__render3d_node_create_light(scene, kind);
    }
    public double __EXT_NATIVE__render3d_node_create_many(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_node_create_many(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_node_destroy(double node)
    {
        return __EXT_JNI__render3d_node_destroy(node);
    }
    public double __EXT_NATIVE__render3d_node_set_position(double node, double x, double y, double z)
    {
        return __EXT_JNI__render3d_node_set_position(node, x, y, z);
    }
    public double __EXT_NATIVE__render3d_node_set_rotation(double node, double xrotation, double yrotation, double zrotation)
    {
        return __EXT_JNI__render3d_node_set_rotation(node, xrotation, yrotation, zrotation);
    }
    public double __EXT_NATIVE__render3d_node_set_quaternion(double node, double x, double y, double z, double w)
    {
        return __EXT_JNI__render3d_node_set_quaternion(node, x, y, z, w);
    }
    public double __EXT_NATIVE__render3d_node_set_scale(double node, double x, double y, double z)
    {
        return __EXT_JNI__render3d_node_set_scale(node, x, y, z);
    }
    public double __EXT_NATIVE__render3d_node_set_transform(double node, double x, double y, double z, double xrotation, double yrotation, double zrotation, double xscale, double yscale, double zscale)
    {
        return __EXT_JNI__render3d_node_set_transform(node, x, y, z, xrotation, yrotation, zrotation, xscale, yscale, zscale);
    }
    public double __EXT_NATIVE__render3d_node_look_at(double node, double x, double y, double z)
    {
        return __EXT_JNI__render3d_node_look_at(node, x, y, z);
    }
    public double __EXT_NATIVE__render3d_node_set_extra_rotation(double node, double xrotation, double yrotation, double zrotation)
    {
        return __EXT_JNI__render3d_node_set_extra_rotation(node, xrotation, yrotation, zrotation);
    }
    public double __EXT_NATIVE__render3d_node_set_motion(double node, double x, double y, double z, double spin_x, double spin_y, double spin_z)
    {
        return __EXT_JNI__render3d_node_set_motion(node, x, y, z, spin_x, spin_y, spin_z);
    }
    public double __EXT_NATIVE__render3d_node_set(double node, double param, double value)
    {
        return __EXT_JNI__render3d_node_set(node, param, value);
    }
    public double __EXT_NATIVE__render3d_node_get(double node, double param)
    {
        return __EXT_JNI__render3d_node_get(node, param);
    }
    public double __EXT_NATIVE__render3d_node_to_world(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_node_to_world(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__render3d_node_set_parent(double node, double parent, double keep)
    {
        return __EXT_JNI__render3d_node_set_parent(node, parent, keep);
    }
    public double __EXT_NATIVE__render3d_node_get_parent(double node)
    {
        return __EXT_JNI__render3d_node_get_parent(node);
    }
    public double __EXT_NATIVE__render3d_node_get_scene(double node)
    {
        return __EXT_JNI__render3d_node_get_scene(node);
    }
    public double __EXT_NATIVE__render3d_node_count_children(double node)
    {
        return __EXT_JNI__render3d_node_count_children(node);
    }
    public double __EXT_NATIVE__render3d_node_get_child(double node, double index)
    {
        return __EXT_JNI__render3d_node_get_child(node, index);
    }
    public double __EXT_NATIVE__render3d_node_find(double node, String name)
    {
        return __EXT_JNI__render3d_node_find(node, name);
    }
    public String __EXT_NATIVE__render3d_node_get_name(double node)
    {
        return __EXT_JNI__render3d_node_get_name(node);
    }
    public double __EXT_NATIVE__render3d_node_set_name(double node, String name)
    {
        return __EXT_JNI__render3d_node_set_name(node, name);
    }
    public double __EXT_NATIVE__render3d_node_get_bounds(double node, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_node_get_bounds(node, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__render3d_node_set_material(double node, double part, double material)
    {
        return __EXT_JNI__render3d_node_set_material(node, part, material);
    }
    public double __EXT_NATIVE__render3d_node_get_material(double node, double part)
    {
        return __EXT_JNI__render3d_node_get_material(node, part);
    }
    public double __EXT_NATIVE__render3d_node_set_morph(double node, double index, double weight)
    {
        return __EXT_JNI__render3d_node_set_morph(node, index, weight);
    }
    public double __EXT_NATIVE__render3d_node_find_morph(double node, String name)
    {
        return __EXT_JNI__render3d_node_find_morph(node, name);
    }
    public double __EXT_NATIVE__render3d_nodes_set_transforms(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_nodes_set_transforms(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_nodes_set_motions(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_nodes_set_motions(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_nodes_write_matrices(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_nodes_write_matrices(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_anim_play(double node, double clip, double loop, double speed, double fade)
    {
        return __EXT_JNI__render3d_anim_play(node, clip, loop, speed, fade);
    }
    public double __EXT_NATIVE__render3d_anim_stop(double node)
    {
        return __EXT_JNI__render3d_anim_stop(node);
    }
    public double __EXT_NATIVE__render3d_anim_set(double node, double param, double value)
    {
        return __EXT_JNI__render3d_anim_set(node, param, value);
    }
    public double __EXT_NATIVE__render3d_anim_get(double node, double param)
    {
        return __EXT_JNI__render3d_anim_get(node, param);
    }
    public double __EXT_NATIVE__render3d_anim_on_end(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_anim_on_end(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_light_set(double node, double param, double value)
    {
        return __EXT_JNI__render3d_light_set(node, param, value);
    }
    public double __EXT_NATIVE__render3d_light_get(double node, double param)
    {
        return __EXT_JNI__render3d_light_get(node, param);
    }
    public double __EXT_NATIVE__render3d_light_set_color(double node, double color)
    {
        return __EXT_JNI__render3d_light_set_color(node, color);
    }
    public double __EXT_NATIVE__render3d_material_create(double kind)
    {
        return __EXT_JNI__render3d_material_create(kind);
    }
    public double __EXT_NATIVE__render3d_material_clone(double material)
    {
        return __EXT_JNI__render3d_material_clone(material);
    }
    public double __EXT_NATIVE__render3d_material_destroy(double material)
    {
        return __EXT_JNI__render3d_material_destroy(material);
    }
    public double __EXT_NATIVE__render3d_material_set(double material, double param, double value)
    {
        return __EXT_JNI__render3d_material_set(material, param, value);
    }
    public double __EXT_NATIVE__render3d_material_get(double material, double param)
    {
        return __EXT_JNI__render3d_material_get(material, param);
    }
    public double __EXT_NATIVE__render3d_material_set_color(double material, double param, double color)
    {
        return __EXT_JNI__render3d_material_set_color(material, param, color);
    }
    public double __EXT_NATIVE__render3d_material_set_texture(double material, double picture, double texture)
    {
        return __EXT_JNI__render3d_material_set_texture(material, picture, texture);
    }
    public double __EXT_NATIVE__render3d_texture_load(String path)
    {
        return __EXT_JNI__render3d_texture_load(path);
    }
    public double __EXT_NATIVE__render3d_texture_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_texture_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_texture_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_texture_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_texture_update(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_texture_update(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__render3d_texture_destroy(double texture)
    {
        return __EXT_JNI__render3d_texture_destroy(texture);
    }
    public double __EXT_NATIVE__render3d_texture_set_sampling(double texture, double repeats, double smooth)
    {
        return __EXT_JNI__render3d_texture_set_sampling(texture, repeats, smooth);
    }
    public double __EXT_NATIVE__render3d_view_create(double scene, double width, double height)
    {
        return __EXT_JNI__render3d_view_create(scene, width, height);
    }
    public double __EXT_NATIVE____render3d_view_destroy(double view)
    {
        return __EXT_JNI____render3d_view_destroy(view);
    }
    public double __EXT_NATIVE__render3d_view_set_size(double view, double width, double height)
    {
        return __EXT_JNI__render3d_view_set_size(view, width, height);
    }
    public double __EXT_NATIVE__render3d_view_get_width(double view)
    {
        return __EXT_JNI__render3d_view_get_width(view);
    }
    public double __EXT_NATIVE__render3d_view_get_height(double view)
    {
        return __EXT_JNI__render3d_view_get_height(view);
    }
    public double __EXT_NATIVE__render3d_view_get_scene(double view)
    {
        return __EXT_JNI__render3d_view_get_scene(view);
    }
    public double __EXT_NATIVE__render3d_view_set_scene(double view, double scene)
    {
        return __EXT_JNI__render3d_view_set_scene(view, scene);
    }
    public double __EXT_NATIVE__render3d_view_set_camera(double view, double x, double y, double z, double to_x, double to_y, double to_z)
    {
        return __EXT_JNI__render3d_view_set_camera(view, x, y, z, to_x, to_y, to_z);
    }
    public double __EXT_NATIVE__render3d_view_set_up(double view, double x, double y, double z)
    {
        return __EXT_JNI__render3d_view_set_up(view, x, y, z);
    }
    public double __EXT_NATIVE__render3d_view_set_camera_node(double view, double node)
    {
        return __EXT_JNI__render3d_view_set_camera_node(view, node);
    }
    public double __EXT_NATIVE__render3d_view_set_lens(double view, double angle, double near_distance, double far_distance)
    {
        return __EXT_JNI__render3d_view_set_lens(view, angle, near_distance, far_distance);
    }
    public double __EXT_NATIVE__render3d_view_set_ortho(double view, double height, double near_distance, double far_distance)
    {
        return __EXT_JNI__render3d_view_set_ortho(view, height, near_distance, far_distance);
    }
    public double __EXT_NATIVE__render3d_view_set(double view, double param, double value)
    {
        return __EXT_JNI__render3d_view_set(view, param, value);
    }
    public double __EXT_NATIVE__render3d_view_get(double view, double param)
    {
        return __EXT_JNI__render3d_view_get(view, param);
    }
    public double __EXT_NATIVE__render3d_view_set_color(double view, double param, double color, double alpha)
    {
        return __EXT_JNI__render3d_view_set_color(view, param, color, alpha);
    }
    public double __EXT_NATIVE__render3d_view_set_quality(double view, double quality)
    {
        return __EXT_JNI__render3d_view_set_quality(view, quality);
    }
    public double __EXT_NATIVE__render3d_view_to_screen(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_view_to_screen(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__render3d_view_to_ray(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_view_to_ray(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__render3d_view_pick(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__render3d_view_pick(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__render3d_view_write_matrices(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__render3d_view_write_matrices(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____render3d_view_render(double view)
    {
        return __EXT_JNI____render3d_view_render(view);
    }
    public double __EXT_NATIVE____render3d_view_blit(double view)
    {
        return __EXT_JNI____render3d_view_blit(view);
    }
    public double __EXT_NATIVE____render3d_light_frame(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____render3d_light_frame(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____render3d_light_mesh(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____render3d_light_mesh(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____render3d_light_material(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____render3d_light_material(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____render3d_light_texture(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____render3d_light_texture(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____render3d_light_sky(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____render3d_light_sky(__arg_buffer, __arg_buffer_length);
    }
}