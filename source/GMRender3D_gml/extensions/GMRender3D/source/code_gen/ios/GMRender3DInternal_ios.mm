// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMRender3DInternal_ios.h"
#import "native/GMRender3DInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMRender3DInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMRender3DInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (double)__EXT_NATIVE____render3d_set_graphics:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____render3d_set_graphics(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____render3d_set_files:(char*)working_folder arg1:(char*)save_folder
{
    return __EXT_NATIVE____render3d_set_files(working_folder, save_folder);
}
- (double)__EXT_NATIVE____render3d_init:(double)path
{
    return __EXT_NATIVE____render3d_init(path);
}
- (double)__EXT_NATIVE____render3d_supports:(double)path
{
    return __EXT_NATIVE____render3d_supports(path);
}
- (double)__EXT_NATIVE__render3d_shutdown
{
    return __EXT_NATIVE__render3d_shutdown();
}
- (double)__EXT_NATIVE__render3d_is_ready
{
    return __EXT_NATIVE__render3d_is_ready();
}
- (double)__EXT_NATIVE__render3d_get_path
{
    return __EXT_NATIVE__render3d_get_path();
}
- (char*)__EXT_NATIVE__render3d_get_version
{
    return __EXT_NATIVE__render3d_get_version();
}
- (char*)__EXT_NATIVE__render3d_get_card
{
    return __EXT_NATIVE__render3d_get_card();
}
- (char*)__EXT_NATIVE__render3d_last_error
{
    return __EXT_NATIVE__render3d_last_error();
}
- (double)__EXT_NATIVE__render3d_last_error_code
{
    return __EXT_NATIVE__render3d_last_error_code();
}
- (double)__EXT_NATIVE__render3d_is_valid:(double)handle
{
    return __EXT_NATIVE__render3d_is_valid(handle);
}
- (double)__EXT_NATIVE__render3d_handle_kind:(double)handle
{
    return __EXT_NATIVE__render3d_handle_kind(handle);
}
- (double)__EXT_NATIVE__render3d_update:(double)seconds
{
    return __EXT_NATIVE__render3d_update(seconds);
}
- (double)__EXT_NATIVE__render3d_get_stat:(double)stat
{
    return __EXT_NATIVE__render3d_get_stat(stat);
}
- (double)__EXT_NATIVE__render3d_prepare:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_prepare(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_scene_create
{
    return __EXT_NATIVE__render3d_scene_create();
}
- (double)__EXT_NATIVE__render3d_scene_destroy:(double)scene
{
    return __EXT_NATIVE__render3d_scene_destroy(scene);
}
- (double)__EXT_NATIVE__render3d_scene_set:(double)scene arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__render3d_scene_set(scene, param, value);
}
- (double)__EXT_NATIVE__render3d_scene_get:(double)scene arg1:(double)param
{
    return __EXT_NATIVE__render3d_scene_get(scene, param);
}
- (double)__EXT_NATIVE__render3d_scene_set_sky_colors:(double)scene arg1:(double)top arg2:(double)horizon arg3:(double)ground
{
    return __EXT_NATIVE__render3d_scene_set_sky_colors(scene, top, horizon, ground);
}
- (double)__EXT_NATIVE__render3d_scene_load_sky:(double)scene arg1:(char*)path
{
    return __EXT_NATIVE__render3d_scene_load_sky(scene, path);
}
- (double)__EXT_NATIVE__render3d_scene_load_sky_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_scene_load_sky_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_scene_raycast:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_scene_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__render3d_model_load:(char*)path
{
    return __EXT_NATIVE__render3d_model_load(path);
}
- (double)__EXT_NATIVE__render3d_model_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_model_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_model_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_model_load_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_model_destroy:(double)model
{
    return __EXT_NATIVE__render3d_model_destroy(model);
}
- (double)__EXT_NATIVE__render3d_model_get_info:(double)model arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_model_get_info(model, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__render3d_model_get_bounds:(double)model arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_model_get_bounds(model, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__render3d_model_get_clip_name:(double)model arg1:(double)clip
{
    return __EXT_NATIVE__render3d_model_get_clip_name(model, clip);
}
- (double)__EXT_NATIVE__render3d_model_get_clip_seconds:(double)model arg1:(double)clip
{
    return __EXT_NATIVE__render3d_model_get_clip_seconds(model, clip);
}
- (double)__EXT_NATIVE__render3d_model_find_clip:(double)model arg1:(char*)name
{
    return __EXT_NATIVE__render3d_model_find_clip(model, name);
}
- (double)__EXT_NATIVE__render3d_model_get_material:(double)model arg1:(double)index
{
    return __EXT_NATIVE__render3d_model_get_material(model, index);
}
- (double)__EXT_NATIVE__render3d_model_find_material:(double)model arg1:(char*)name
{
    return __EXT_NATIVE__render3d_model_find_material(model, name);
}
- (double)__EXT_NATIVE__render3d_mesh_create_box:(double)size_x arg1:(double)size_y arg2:(double)size_z
{
    return __EXT_NATIVE__render3d_mesh_create_box(size_x, size_y, size_z);
}
- (double)__EXT_NATIVE__render3d_mesh_create_sphere:(double)radius arg1:(double)segments
{
    return __EXT_NATIVE__render3d_mesh_create_sphere(radius, segments);
}
- (double)__EXT_NATIVE__render3d_mesh_create_plane:(double)size_x arg1:(double)size_y arg2:(double)repeat_x arg3:(double)repeat_y arg4:(double)parts
{
    return __EXT_NATIVE__render3d_mesh_create_plane(size_x, size_y, repeat_x, repeat_y, parts);
}
- (double)__EXT_NATIVE__render3d_mesh_create_cylinder:(double)radius_bottom arg1:(double)radius_top arg2:(double)height arg3:(double)segments
{
    return __EXT_NATIVE__render3d_mesh_create_cylinder(radius_bottom, radius_top, height, segments);
}
- (double)__EXT_NATIVE__render3d_mesh_create_capsule:(double)radius arg1:(double)height arg2:(double)segments
{
    return __EXT_NATIVE__render3d_mesh_create_capsule(radius, height, segments);
}
- (double)__EXT_NATIVE__render3d_mesh_create_torus:(double)radius arg1:(double)tube arg2:(double)segments
{
    return __EXT_NATIVE__render3d_mesh_create_torus(radius, tube, segments);
}
- (double)__EXT_NATIVE__render3d_mesh_create_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_mesh_create_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_mesh_update:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_mesh_update(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_mesh_destroy:(double)mesh
{
    return __EXT_NATIVE__render3d_mesh_destroy(mesh);
}
- (double)__EXT_NATIVE__render3d_mesh_get_bounds:(double)mesh arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_mesh_get_bounds(mesh, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__render3d_node_create:(double)scene arg1:(double)parent
{
    return __EXT_NATIVE__render3d_node_create(scene, parent);
}
- (double)__EXT_NATIVE__render3d_node_create_model:(double)scene arg1:(double)model
{
    return __EXT_NATIVE__render3d_node_create_model(scene, model);
}
- (double)__EXT_NATIVE__render3d_node_create_mesh:(double)scene arg1:(double)mesh arg2:(double)material
{
    return __EXT_NATIVE__render3d_node_create_mesh(scene, mesh, material);
}
- (double)__EXT_NATIVE__render3d_node_create_light:(double)scene arg1:(double)kind
{
    return __EXT_NATIVE__render3d_node_create_light(scene, kind);
}
- (double)__EXT_NATIVE__render3d_node_create_many:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_node_create_many(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_node_destroy:(double)node
{
    return __EXT_NATIVE__render3d_node_destroy(node);
}
- (double)__EXT_NATIVE__render3d_node_set_position:(double)node arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__render3d_node_set_position(node, x, y, z);
}
- (double)__EXT_NATIVE__render3d_node_set_rotation:(double)node arg1:(double)xrotation arg2:(double)yrotation arg3:(double)zrotation
{
    return __EXT_NATIVE__render3d_node_set_rotation(node, xrotation, yrotation, zrotation);
}
- (double)__EXT_NATIVE__render3d_node_set_quaternion:(double)node arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)w
{
    return __EXT_NATIVE__render3d_node_set_quaternion(node, x, y, z, w);
}
- (double)__EXT_NATIVE__render3d_node_set_scale:(double)node arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__render3d_node_set_scale(node, x, y, z);
}
- (double)__EXT_NATIVE__render3d_node_set_transform:(double)node arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)xrotation arg5:(double)yrotation arg6:(double)zrotation arg7:(double)xscale arg8:(double)yscale arg9:(double)zscale
{
    return __EXT_NATIVE__render3d_node_set_transform(node, x, y, z, xrotation, yrotation, zrotation, xscale, yscale, zscale);
}
- (double)__EXT_NATIVE__render3d_node_look_at:(double)node arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__render3d_node_look_at(node, x, y, z);
}
- (double)__EXT_NATIVE__render3d_node_set_extra_rotation:(double)node arg1:(double)xrotation arg2:(double)yrotation arg3:(double)zrotation
{
    return __EXT_NATIVE__render3d_node_set_extra_rotation(node, xrotation, yrotation, zrotation);
}
- (double)__EXT_NATIVE__render3d_node_set_motion:(double)node arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)spin_x arg5:(double)spin_y arg6:(double)spin_z
{
    return __EXT_NATIVE__render3d_node_set_motion(node, x, y, z, spin_x, spin_y, spin_z);
}
- (double)__EXT_NATIVE__render3d_node_set:(double)node arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__render3d_node_set(node, param, value);
}
- (double)__EXT_NATIVE__render3d_node_get:(double)node arg1:(double)param
{
    return __EXT_NATIVE__render3d_node_get(node, param);
}
- (double)__EXT_NATIVE__render3d_node_to_world:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_node_to_world(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__render3d_node_set_parent:(double)node arg1:(double)parent arg2:(double)keep
{
    return __EXT_NATIVE__render3d_node_set_parent(node, parent, keep);
}
- (double)__EXT_NATIVE__render3d_node_get_parent:(double)node
{
    return __EXT_NATIVE__render3d_node_get_parent(node);
}
- (double)__EXT_NATIVE__render3d_node_get_scene:(double)node
{
    return __EXT_NATIVE__render3d_node_get_scene(node);
}
- (double)__EXT_NATIVE__render3d_node_count_children:(double)node
{
    return __EXT_NATIVE__render3d_node_count_children(node);
}
- (double)__EXT_NATIVE__render3d_node_get_child:(double)node arg1:(double)index
{
    return __EXT_NATIVE__render3d_node_get_child(node, index);
}
- (double)__EXT_NATIVE__render3d_node_find:(double)node arg1:(char*)name
{
    return __EXT_NATIVE__render3d_node_find(node, name);
}
- (char*)__EXT_NATIVE__render3d_node_get_name:(double)node
{
    return __EXT_NATIVE__render3d_node_get_name(node);
}
- (double)__EXT_NATIVE__render3d_node_set_name:(double)node arg1:(char*)name
{
    return __EXT_NATIVE__render3d_node_set_name(node, name);
}
- (double)__EXT_NATIVE__render3d_node_get_bounds:(double)node arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_node_get_bounds(node, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__render3d_node_set_material:(double)node arg1:(double)part arg2:(double)material
{
    return __EXT_NATIVE__render3d_node_set_material(node, part, material);
}
- (double)__EXT_NATIVE__render3d_node_get_material:(double)node arg1:(double)part
{
    return __EXT_NATIVE__render3d_node_get_material(node, part);
}
- (double)__EXT_NATIVE__render3d_node_set_morph:(double)node arg1:(double)index arg2:(double)weight
{
    return __EXT_NATIVE__render3d_node_set_morph(node, index, weight);
}
- (double)__EXT_NATIVE__render3d_node_find_morph:(double)node arg1:(char*)name
{
    return __EXT_NATIVE__render3d_node_find_morph(node, name);
}
- (double)__EXT_NATIVE__render3d_nodes_set_transforms:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_nodes_set_transforms(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_nodes_set_motions:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_nodes_set_motions(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_nodes_write_matrices:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_nodes_write_matrices(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_anim_play:(double)node arg1:(double)clip arg2:(double)loop arg3:(double)speed arg4:(double)fade
{
    return __EXT_NATIVE__render3d_anim_play(node, clip, loop, speed, fade);
}
- (double)__EXT_NATIVE__render3d_anim_stop:(double)node
{
    return __EXT_NATIVE__render3d_anim_stop(node);
}
- (double)__EXT_NATIVE__render3d_anim_set:(double)node arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__render3d_anim_set(node, param, value);
}
- (double)__EXT_NATIVE__render3d_anim_get:(double)node arg1:(double)param
{
    return __EXT_NATIVE__render3d_anim_get(node, param);
}
- (double)__EXT_NATIVE__render3d_anim_on_end:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_anim_on_end(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_light_set:(double)node arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__render3d_light_set(node, param, value);
}
- (double)__EXT_NATIVE__render3d_light_get:(double)node arg1:(double)param
{
    return __EXT_NATIVE__render3d_light_get(node, param);
}
- (double)__EXT_NATIVE__render3d_light_set_color:(double)node arg1:(double)color
{
    return __EXT_NATIVE__render3d_light_set_color(node, color);
}
- (double)__EXT_NATIVE__render3d_material_create:(double)kind
{
    return __EXT_NATIVE__render3d_material_create(kind);
}
- (double)__EXT_NATIVE__render3d_material_clone:(double)material
{
    return __EXT_NATIVE__render3d_material_clone(material);
}
- (double)__EXT_NATIVE__render3d_material_destroy:(double)material
{
    return __EXT_NATIVE__render3d_material_destroy(material);
}
- (double)__EXT_NATIVE__render3d_material_set:(double)material arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__render3d_material_set(material, param, value);
}
- (double)__EXT_NATIVE__render3d_material_get:(double)material arg1:(double)param
{
    return __EXT_NATIVE__render3d_material_get(material, param);
}
- (double)__EXT_NATIVE__render3d_material_set_color:(double)material arg1:(double)param arg2:(double)color
{
    return __EXT_NATIVE__render3d_material_set_color(material, param, color);
}
- (double)__EXT_NATIVE__render3d_material_set_texture:(double)material arg1:(double)picture arg2:(double)texture
{
    return __EXT_NATIVE__render3d_material_set_texture(material, picture, texture);
}
- (double)__EXT_NATIVE__render3d_texture_load:(char*)path
{
    return __EXT_NATIVE__render3d_texture_load(path);
}
- (double)__EXT_NATIVE__render3d_texture_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_texture_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_texture_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_texture_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_texture_update:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_texture_update(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__render3d_texture_destroy:(double)texture
{
    return __EXT_NATIVE__render3d_texture_destroy(texture);
}
- (double)__EXT_NATIVE__render3d_texture_set_sampling:(double)texture arg1:(double)repeats arg2:(double)smooth
{
    return __EXT_NATIVE__render3d_texture_set_sampling(texture, repeats, smooth);
}
- (double)__EXT_NATIVE__render3d_view_create:(double)scene arg1:(double)width arg2:(double)height
{
    return __EXT_NATIVE__render3d_view_create(scene, width, height);
}
- (double)__EXT_NATIVE____render3d_view_destroy:(double)view
{
    return __EXT_NATIVE____render3d_view_destroy(view);
}
- (double)__EXT_NATIVE__render3d_view_set_size:(double)view arg1:(double)width arg2:(double)height
{
    return __EXT_NATIVE__render3d_view_set_size(view, width, height);
}
- (double)__EXT_NATIVE__render3d_view_get_width:(double)view
{
    return __EXT_NATIVE__render3d_view_get_width(view);
}
- (double)__EXT_NATIVE__render3d_view_get_height:(double)view
{
    return __EXT_NATIVE__render3d_view_get_height(view);
}
- (double)__EXT_NATIVE__render3d_view_get_scene:(double)view
{
    return __EXT_NATIVE__render3d_view_get_scene(view);
}
- (double)__EXT_NATIVE__render3d_view_set_scene:(double)view arg1:(double)scene
{
    return __EXT_NATIVE__render3d_view_set_scene(view, scene);
}
- (double)__EXT_NATIVE__render3d_view_set_camera:(double)view arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)to_x arg5:(double)to_y arg6:(double)to_z
{
    return __EXT_NATIVE__render3d_view_set_camera(view, x, y, z, to_x, to_y, to_z);
}
- (double)__EXT_NATIVE__render3d_view_set_up:(double)view arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__render3d_view_set_up(view, x, y, z);
}
- (double)__EXT_NATIVE__render3d_view_set_camera_node:(double)view arg1:(double)node
{
    return __EXT_NATIVE__render3d_view_set_camera_node(view, node);
}
- (double)__EXT_NATIVE__render3d_view_set_lens:(double)view arg1:(double)angle arg2:(double)near_distance arg3:(double)far_distance
{
    return __EXT_NATIVE__render3d_view_set_lens(view, angle, near_distance, far_distance);
}
- (double)__EXT_NATIVE__render3d_view_set_ortho:(double)view arg1:(double)height arg2:(double)near_distance arg3:(double)far_distance
{
    return __EXT_NATIVE__render3d_view_set_ortho(view, height, near_distance, far_distance);
}
- (double)__EXT_NATIVE__render3d_view_set:(double)view arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__render3d_view_set(view, param, value);
}
- (double)__EXT_NATIVE__render3d_view_get:(double)view arg1:(double)param
{
    return __EXT_NATIVE__render3d_view_get(view, param);
}
- (double)__EXT_NATIVE__render3d_view_set_color:(double)view arg1:(double)param arg2:(double)color arg3:(double)alpha
{
    return __EXT_NATIVE__render3d_view_set_color(view, param, color, alpha);
}
- (double)__EXT_NATIVE__render3d_view_set_quality:(double)view arg1:(double)quality
{
    return __EXT_NATIVE__render3d_view_set_quality(view, quality);
}
- (double)__EXT_NATIVE__render3d_view_to_screen:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_view_to_screen(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__render3d_view_to_ray:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_view_to_ray(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__render3d_view_pick:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__render3d_view_pick(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__render3d_view_write_matrices:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__render3d_view_write_matrices(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____render3d_view_render:(double)view
{
    return __EXT_NATIVE____render3d_view_render(view);
}
- (double)__EXT_NATIVE____render3d_view_blit:(double)view
{
    return __EXT_NATIVE____render3d_view_blit(view);
}
- (double)__EXT_NATIVE____render3d_light_frame:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____render3d_light_frame(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____render3d_light_mesh:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____render3d_light_mesh(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____render3d_light_material:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____render3d_light_material(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____render3d_light_texture:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____render3d_light_texture(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____render3d_light_sky:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____render3d_light_sky(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMRender3D_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRender3D_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMRender3D_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRender3D_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

