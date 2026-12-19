// GMRender3D: the functions that need GameMaker itself (surfaces, sprites, files). The others are in GMRender3D_API.
//
//   if (render3d_init(Render3DPath.Best) != Render3DError.Ok) show_debug_message(render3d_last_error());
//   scene = render3d_scene_create();
//   view = render3d_view_create(scene, 1280, 720);
//   every step:  render3d_update(delta_time / 1000000);
//   every draw:  render3d_view_draw(view, 0, 0);

/// @func render3d_init([path])
/// @desc Starts. path: a Render3DPath. Everything else is the same on both paths.
/// @returns {Real} a Render3DError: Ok is 0
function render3d_init(_path = Render3DPath.Best)
{
    if (render3d_is_ready()) return __render3d_init(_path);   // says that it is started already
    // where load functions look for files
    __render3d_set_files(working_directory, game_save_id);
    if (os_type == os_windows && !__render3d_browser())
    {
        var _info = os_get_info();
        __render3d_set_graphics(int64(_info[? "video_d3d11_device"]), int64(_info[? "video_d3d11_context"]));
        ds_map_destroy(_info);
    }
    var _r = __render3d_init(_path);
    if (_r != Render3DError.Ok) return _r;
    global.__render3d = { views: {}, light: undefined, uniforms: {}, matrices: buffer_create(128, buffer_fixed, 4), camera: -1, world: undefined, scratch: buffer_create(1024, buffer_fixed, 8) };
    if (render3d_get_path() == Render3DPath.Light) global.__render3d.light = new __Render3DLightPath();
    return Render3DError.Ok;
}

/// @func render3d_supports(path)
/// @returns {Bool} true when this platform has the path. render3d_init can still fail: an old graphics card
function render3d_supports(_path) { return __render3d_supports(_path); }

/// @func render3d_end()
/// @desc Ends everything, also GameMaker's surfaces and buffers of it. All handles become invalid.
function render3d_end()
{
    if (!render3d_is_ready()) return Render3DError.Ok;
    var _g = global.__render3d, _n = variable_struct_get_names(_g.views);
    for (var _i = 0; _i < array_length(_n); _i++) __render3d_view_forget(_g.views[$ _n[_i]]);
    if (_g.light != undefined) _g.light.free();
    buffer_delete(_g.matrices);
    buffer_delete(_g.scratch);
    if (_g.camera != -1) camera_destroy(_g.camera);
    return render3d_shutdown();
}

// --------------------------------------------------------------------------------------------------------------------
// Views
// --------------------------------------------------------------------------------------------------------------------

/// @func render3d_view_render(view)
/// @desc Draws the scene into the view's own surface (render3d_view_get_surface). Call it in a Draw event.
/// @returns {Real} a Render3DError
function render3d_view_render(_view)
{
    var _r = __render3d_view_render(_view);
    if (_r != Render3DError.Ok) return _r;
    var _g = global.__render3d, _v = __render3d_view_data(_view);
    if (_g.light != undefined) _g.light.draw(_view, _v);
    else
    {
        // Filament's picture goes straight into GameMaker's render target
        var _s = __render3d_surface(_v, "shown", _v.w, _v.h, surface_rgba8unorm, false);
        surface_set_target(_s);
        if (!_v.full) draw_clear_alpha(c_black, 0);
        _r = __render3d_view_blit(_view);
        surface_reset_target();
        if (_r == Render3DError.Ok) _v.full = true;
        else if (_r != Render3DError.NotReady) return _r;
    }
    if (render3d_view_get(_view, Render3DView.Grain) > 0 || render3d_view_get(_view, Render3DView.Blur) > 0) __render3d_post(_view, _v);
    return Render3DError.Ok;
}

/// @func render3d_view_draw(view, x, y, [width], [height], [alpha])
/// @desc render3d_view_render, and draws the picture here.
/// @returns {Real} a Render3DError
function render3d_view_draw(_view, _x, _y, _width = undefined, _height = undefined, _alpha = 1)
{
    var _r = render3d_view_render(_view);
    if (_r != Render3DError.Ok) return _r;
    return render3d_view_draw_again(_view, _x, _y, _width, _height, _alpha);
}

/// @func render3d_view_draw_again(view, x, y, [width], [height], [alpha])
/// @desc Draws the picture of the last render3d_view_render once more.
/// @returns {Real} a Render3DError
function render3d_view_draw_again(_view, _x, _y, _width = undefined, _height = undefined, _alpha = 1)
{
    var _s = render3d_view_get_surface(_view);
    if (_s == -1) return Render3DError.NotReady;
    var _k = 255 * clamp(_alpha, 0, 1);
    gpu_push_state();
    // the picture's colours are already multiplied with its alpha
    gpu_set_blendenable(true);
    gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
    gpu_set_tex_filter(true);
    draw_surface_stretched_ext(_s, _x, _y, _width ?? render3d_view_get_width(_view), _height ?? render3d_view_get_height(_view), make_colour_rgb(_k, _k, _k), _alpha);
    gpu_pop_state();
    return Render3DError.Ok;
}

/// @func render3d_view_get_surface(view)
/// @desc The surface with the last picture, or -1. Its colours are multiplied with its alpha: draw it with
///       gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha) when the background is see-through. Don't free it.
/// @returns {Id.Surface|Real}
function render3d_view_get_surface(_view)
{
    if (!render3d_is_ready()) return -1;
    var _v = global.__render3d.views[$ string(_view)];
    if (_v == undefined) return -1;
    var _s = _v.surfaces[$ _v.last] ?? -1;
    return surface_exists(_s) ? _s : -1;
}

/// @func render3d_view_destroy(view)
/// @returns {Real} a Render3DError
function render3d_view_destroy(_view)
{
    if (render3d_is_ready())
    {
        var _all = global.__render3d.views, _v = _all[$ string(_view)];
        if (_v != undefined) { __render3d_view_forget(_v); variable_struct_remove(_all, string(_view)); }
    }
    return __render3d_view_destroy(_view);
}

/// @func render3d_view_begin(view)
/// @desc Draw your own 3D things over the picture: until render3d_view_end, vertex_submit and so on use the view's camera,
///       in the scene's coordinates. They go over the whole picture: the scene can't hide them.
///       Call it after surface_set_target(render3d_view_get_surface(view)).
/// @returns {Real} a Render3DError
function render3d_view_begin(_view)
{
    var _r = render3d_is_ready() ? render3d_view_write_matrices(_view, global.__render3d.matrices, 0) : Render3DError.NotReady;
    if (_r != Render3DError.Ok) return _r;
    var _g = global.__render3d, _a = array_create(16), _b = array_create(16);
    for (var _i = 0; _i < 16; _i++) { _a[_i] = buffer_peek(_g.matrices, _i * 4, buffer_f32); _b[_i] = buffer_peek(_g.matrices, 64 + _i * 4, buffer_f32); }
    if (_g.camera == -1) _g.camera = camera_create();
    _g.world = [matrix_get(matrix_view), matrix_get(matrix_projection)];
    // a camera, not matrix_set: GameMaker then turns the picture the right way round on every platform
    camera_set_view_mat(_g.camera, _a);
    camera_set_proj_mat(_g.camera, _b);
    camera_apply(_g.camera);
    return Render3DError.Ok;
}

/// @func render3d_view_end()
function render3d_view_end()
{
    var _g = global.__render3d;
    if (_g.world == undefined) return;
    matrix_set(matrix_view, _g.world[0]);
    matrix_set(matrix_projection, _g.world[1]);
    _g.world = undefined;
}

// --------------------------------------------------------------------------------------------------------------------
// Pictures
// --------------------------------------------------------------------------------------------------------------------

/// @func render3d_texture_create_from_surface(surface)
/// @returns {Real} a texture, or 0
function render3d_texture_create_from_surface(_surface)
{
    if (!surface_exists(_surface)) return 0;
    var _w = surface_get_width(_surface), _h = surface_get_height(_surface), _b = buffer_create(_w * _h * 4, buffer_fixed, 1);
    buffer_get_surface(_b, _surface, 0);
    var _t = render3d_texture_create(_b, 0, _w, _h);
    buffer_delete(_b);
    return _t;
}

/// @func render3d_texture_update_from_surface(texture, surface)
/// @desc New pixels for it: the surface has the size the texture was made with. A screen in the scene, a paint brush...
///       The pixels go through the processor: for small pictures, or now and then.
/// @returns {Real} a Render3DError
function render3d_texture_update_from_surface(_texture, _surface)
{
    if (!surface_exists(_surface)) return Render3DError.InvalidArgument;
    var _b = buffer_create(surface_get_width(_surface) * surface_get_height(_surface) * 4, buffer_fixed, 1);
    buffer_get_surface(_b, _surface, 0);
    var _r = render3d_texture_update(_texture, _b, 0);
    buffer_delete(_b);
    return _r;
}

/// @func render3d_texture_create_from_sprite(sprite, [subimage])
/// @returns {Real} a texture, or 0
function render3d_texture_create_from_sprite(_sprite, _subimage = 0)
{
    if (!sprite_exists(_sprite)) return 0;
    var _s = surface_create(sprite_get_width(_sprite), sprite_get_height(_sprite));
    surface_set_target(_s);
    draw_clear_alpha(c_black, 0);
    gpu_push_state();
    gpu_set_blendmode_ext(bm_one, bm_zero);
    draw_sprite(_sprite, _subimage, sprite_get_xoffset(_sprite), sprite_get_yoffset(_sprite));
    gpu_pop_state();
    surface_reset_target();
    var _t = render3d_texture_create_from_surface(_s);
    surface_free(_s);
    return _t;
}

// --------------------------------------------------------------------------------------------------------------------
// Transforms as arrays
// --------------------------------------------------------------------------------------------------------------------

/// @func render3d_node_set_matrix(node, matrix, [space])
/// @desc matrix: 16 numbers, as matrix_build and matrix_multiply give them. space: a Render3DSpace
/// @returns {Real} a Render3DError
function render3d_node_set_matrix(_node, _matrix, _space = Render3DSpace.Parent)
{
    if (!render3d_is_ready()) return Render3DError.NotReady;
    var _b = global.__render3d.scratch;
    buffer_poke(_b, 0, buffer_f64, _node);
    for (var _i = 0; _i < 16; _i++) buffer_poke(_b, 8 + _i * 4, buffer_f32, _matrix[_i]);
    var _r = render3d_nodes_set_transforms(_b, 0, 1, _b, 8, 0, Render3DLayout.Matrix, _space);
    return _r < 0 ? _r : (_r == 1 ? Render3DError.Ok : Render3DError.InvalidHandle);
}

/// @func render3d_node_get_matrix(node, [space])
/// @returns {Array<Real>} 16 numbers for matrix_set(matrix_world, ...), or undefined
function render3d_node_get_matrix(_node, _space = Render3DSpace.World)
{
    if (!render3d_is_ready()) return undefined;
    var _b = global.__render3d.scratch, _m = array_create(16);
    buffer_poke(_b, 0, buffer_f64, _node);
    if (render3d_nodes_write_matrices(_b, 0, 1, _b, 8, _space) < 1) return undefined;
    for (var _i = 0; _i < 16; _i++) _m[_i] = buffer_peek(_b, 8 + _i * 4, buffer_f32);
    return _m;
}

/// @func render3d_handles_buffer(handles)
/// @desc The handles of an array as f64 in a new buffer, for the render3d_nodes_... functions. Delete it yourself.
/// @returns {Id.Buffer}
function render3d_handles_buffer(_handles)
{
    var _n = array_length(_handles), _b = buffer_create(max(_n, 1) * 8, buffer_fixed, 8);
    for (var _i = 0; _i < _n; _i++) buffer_poke(_b, _i * 8, buffer_f64, _handles[_i]);
    return _b;
}

// --------------------------------------------------------------------------------------------------------------------
// Scenes that GMBlender saved (<name>.glb and <name>.json). GMBlender itself is not needed
// --------------------------------------------------------------------------------------------------------------------

/// @func render3d_scene_add_blender(scene, path)
/// @desc path: the .glb; its .json is beside it. Puts the model in the scene, with Blender's own light strengths, its sky,
///       what is hidden, the values of its materials, and its custom properties.
/// @returns {Struct} { root, model, nodes: {name: node}, props: {name: {property: value}}, cameras: {name: {node, ortho,
///          angle, near_distance, far_distance}}, camera: the active one's name, data: the whole .json }, or undefined
function render3d_scene_add_blender(_scene, _path)
{
    var _model = render3d_model_load_file(_path);
    if (_model == 0) return undefined;
    var _root = render3d_node_create_model(_scene, _model);
    if (_root == 0) return undefined;
    var _o = { root: _root, model: _model, nodes: {}, props: {}, cameras: {}, camera: "", data: undefined };
    var _file = string_copy(_path, 1, string_length(_path) - string_length(filename_ext(_path))) + ".json";
    if (!file_exists(_file)) return _o;
    var _b = buffer_load(_file), _d = undefined;
    try { _d = json_parse(buffer_read(_b, buffer_text)); } catch (_e) { _d = undefined; }
    buffer_delete(_b);
    if (!is_struct(_d) || _d[$ "gmblender"] != 1) return _o;
    _o.data = _d;
    _o.camera = _d.scene[$ "camera"] ?? "";
    var _sky = _d.scene[$ "sky"];
    if (is_array(_sky))
    {
        var _c = __render3d_colour(_sky);
        render3d_scene_set_sky_colors(_scene, _c.colour, _c.colour, _c.colour);
        render3d_scene_set(_scene, Render3DSky.Strength, _c.strength);
    }
    for (var _i = 0; _i < array_length(_d.objects); _i++)
    {
        var _j = _d.objects[_i], _n = render3d_node_find(_root, _j.name);
        if (_n == 0) continue;
        _o.nodes[$ _j.name] = _n;
        if (!(_j[$ "shown"] ?? true)) render3d_node_set(_n, Render3DNode.Visible, false);
        var _p = _j[$ "props"];
        if (is_array(_p) && array_length(_p) > 0)
        {
            var _s = {};
            for (var _k = 0; _k < array_length(_p); _k++) _s[$ _p[_k][0]] = _p[_k][1];
            _o.props[$ _j.name] = _s;
        }
        var _w = _j[$ "weights"];
        if (is_array(_w)) for (var _k = 0; _k < array_length(_w); _k++) render3d_node_set_morph(_n, _k, _w[_k]);
        if (_j.kind == "light") __render3d_blender_light(_n, _d.lights[$ string(_j.data)]);
        if (_j.kind == "camera")
        {
            var _cam = _d.cameras[$ string(_j.data)];
            _o.cameras[$ _j.name] = { node: __render3d_inner_node(_n), ortho: _cam.ortho, angle: _cam.ortho ? _cam.tall : 2 * darctan(_cam.tall / 2), near_distance: _cam[$ "near"], far_distance: _cam[$ "far"] };
        }
    }
    var _mats = _d[$ "materials"] ?? {}, _names = variable_struct_get_names(_mats);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _m = render3d_model_find_material(_model, _names[_i]), _q = _mats[$ _names[_i]];
        if (_m == 0) continue;
        render3d_material_set(_m, Render3DMaterialParam.Specular, _q[$ "spec"] ?? 0.5);
        render3d_material_set(_m, Render3DMaterialParam.NormalStrength, _q[$ "bump"] ?? 1);
        render3d_material_set(_m, Render3DMaterialParam.VertexColor, _q[$ "vcol"] ?? false);
    }
    return _o;
}

/// @func render3d_view_set_blender_camera(view, blender, [name])
/// @desc blender: what render3d_scene_add_blender gave. name: one of its cameras; the active one when left out.
/// @returns {Real} a Render3DError
function render3d_view_set_blender_camera(_view, _blender, _name = undefined)
{
    var _c = _blender.cameras[$ _name ?? _blender.camera];
    if (_c == undefined) return Render3DError.NotFound;
    if (_c.ortho) render3d_view_set_ortho(_view, _c.angle, _c.near_distance, _c.far_distance);
    else render3d_view_set_lens(_view, _c.angle, _c.near_distance, _c.far_distance);
    return render3d_view_set_camera_node(_view, _c.node);
}

/// @func render3d_model_load_file(path)
/// @desc render3d_model_load that also works in a browser, where GameMaker reads the file (a .glb with its pictures inside).
/// @returns {Real} a model, or 0
function render3d_model_load_file(_path)
{
    if (!__render3d_browser()) return render3d_model_load(_path);
    var _b = buffer_load(_path);
    if (_b < 0) return render3d_model_load(_path);   // says what is wrong
    var _m = render3d_model_load_buffer(_b, 0, buffer_get_size(_b));
    buffer_delete(_b);
    return _m;
}

/// @func render3d_scene_load_sky_file(scene, path)
/// @desc render3d_scene_load_sky that also works in a browser.
/// @returns {Real} a Render3DError
function render3d_scene_load_sky_file(_scene, _path)
{
    if (!__render3d_browser()) return render3d_scene_load_sky(_scene, _path);
    var _b = buffer_load(_path);
    if (_b < 0) return render3d_scene_load_sky(_scene, _path);
    var _r = render3d_scene_load_sky_buffer(_scene, _b, 0, buffer_get_size(_b));
    buffer_delete(_b);
    return _r;
}

// --------------------------------------------------------------------------------------------------------------------
// Internal
// --------------------------------------------------------------------------------------------------------------------

/// @ignore
function __render3d_browser() { return os_browser != browser_not_a_browser; }

/// @ignore A linear [r, g, b], also above 1 -> a colour and a strength
function __render3d_colour(_rgb)
{
    var _k = max(_rgb[0], _rgb[1], _rgb[2], 0.0001), _c = [0, 0, 0];
    for (var _i = 0; _i < 3; _i++) { var _x = max(_rgb[_i], 0) / _k; _c[_i] = round(255 * (_x <= 0.0031308 ? _x * 12.92 : 1.055 * power(_x, 1 / 2.4) - 0.055)); }
    return { colour: make_colour_rgb(_c[0], _c[1], _c[2]), strength: _k };
}

/// @ignore Some exporters put a light or a camera into a child that has its direction
function __render3d_inner_node(_node)
{
    var _n = render3d_node_count_children(_node);
    for (var _i = 0; _i < _n; _i++)
    {
        var _c = render3d_node_get_child(_node, _i);
        if (string_pos("_Orientation", render3d_node_get_name(_c)) > 0) return _c;
    }
    return _node;
}

/// @ignore
function __render3d_blender_light(_node, _l)
{
    if (_l == undefined) return;
    var _n = __render3d_inner_node(_node), _c = __render3d_colour(_l.colour), _area = _l.type == "area", _watts = _l.energy * _c.strength;
    if (_area)
    {
        // neither glTF nor the paths have area lights: a wide spot from the same place, as bright as Blender's straight in front
        _n = render3d_node_create_light(render3d_node_get_scene(_node), Render3DLight.Spot);
        render3d_node_set_parent(_n, _node, false);
        _watts *= 4;
        render3d_light_set(_n, Render3DLightParam.Angle, 160);
        render3d_light_set(_n, Render3DLightParam.Blend, 1);
        render3d_light_set(_n, Render3DLightParam.Radius, max(_l.size[0], _l.size[1]) / 2);
    }
    else if (_l.type != "sun") render3d_light_set(_n, Render3DLightParam.Radius, _l[$ "radius"] ?? 0.05);
    if (render3d_light_set(_n, Render3DLightParam.Strength, _watts) != Render3DError.Ok) return;
    render3d_light_set_color(_n, _c.colour);
    if (_l.type == "spot") { render3d_light_set(_n, Render3DLightParam.Angle, _l[$ "angle"]); render3d_light_set(_n, Render3DLightParam.Blend, _l.blend); }
}

/// @ignore GameMaker's side of a view: its surfaces
function __render3d_view_data(_view)
{
    var _all = global.__render3d.views, _k = string(_view), _v = _all[$ _k];
    if (_v == undefined) { _v = { w: 0, h: 0, surfaces: {}, last: "shown", full: false }; _all[$ _k] = _v; }
    _v.w = render3d_view_get_width(_view);
    _v.h = render3d_view_get_height(_view);
    _v.last = "shown";
    return _v;
}

/// @ignore
function __render3d_view_forget(_v)
{
    var _n = variable_struct_get_names(_v.surfaces);
    for (var _i = 0; _i < array_length(_n); _i++) if (surface_exists(_v.surfaces[$ _n[_i]])) surface_free(_v.surfaces[$ _n[_i]]);
    _v.surfaces = {};
}

/// @ignore A surface of a view, kept between frames, made again when its size or kind changed
function __render3d_surface(_v, _name, _w, _h, _format, _depth)
{
    var _s = _v.surfaces[$ _name] ?? -1;
    if (surface_exists(_s))
    {
        if (surface_get_width(_s) == _w && surface_get_height(_s) == _h) return _s;
        surface_free(_s);
    }
    var _was = surface_get_depth_disable();
    surface_depth_disable(!_depth);
    _s = surface_create(_w, _h, _format);
    surface_depth_disable(_was);
    _v.surfaces[$ _name] = _s;
    if (_name == "shown") _v.full = false;
    return _s;
}

/// @ignore
function __render3d_uniform(_shader, _name)
{
    var _u = global.__render3d.uniforms, _k = string(real(_shader)) + "." + _name, _v = _u[$ _k];
    if (_v == undefined) { _v = shader_get_uniform(_shader, _name); _u[$ _k] = _v; }
    return _v;
}

/// @ignore
function __render3d_sampler(_shader, _name)
{
    var _u = global.__render3d.uniforms, _k = string(real(_shader)) + "#" + _name, _v = _u[$ _k];
    if (_v == undefined) { _v = shader_get_sampler_index(_shader, _name); _u[$ _k] = _v; }
    return _v;
}

/// @ignore Render3DView.Blur and .Grain, on both paths
function __render3d_post(_view, _v)
{
    var _blur = clamp(render3d_view_get(_view, Render3DView.Blur), 0, 1), _grain = clamp(render3d_view_get(_view, Render3DView.Grain), 0, 1);
    var _src = _v.surfaces[$ "shown"], _x = 0, _y = 0, _time = (current_time div 41) % 1000;
    var _out = __render3d_surface(_v, "post", _v.w, _v.h, surface_rgba8unorm, false);
    gpu_push_state();
    gpu_set_blendenable(false);
    gpu_set_ztestenable(false);
    gpu_set_zwriteenable(false);
    gpu_set_cullmode(cull_noculling);
    gpu_set_tex_filter(true);
    gpu_set_tex_repeat(false);
    if (_blur > 0)
    {
        // half the size again and again, then back: as wide as it has to be, and cheap
        var _n = ceil(_blur * 6), _k = _blur * 6 / _n, _w = _v.w, _h = _v.h, _steps = [];
        for (var _i = 0; _i < _n; _i++)
        {
            _w = max(1, _w div 2); _h = max(1, _h div 2);
            _steps[_i] = __render3d_surface(_v, "blur" + string(_i), _w, _h, surface_rgba8unorm, false);
            __render3d_quad(shd_render3d_blur, _src, _steps[_i], 0.5 * _k / _w, 0.5 * _k / _h, 0, 0);
            _src = _steps[_i];
        }
        for (var _i = _n - 2; _i >= 0; _i--)
        {
            __render3d_quad(shd_render3d_blur, _src, _steps[_i], _k / surface_get_width(_src), _k / surface_get_height(_src), 0, 0);
            _src = _steps[_i];
        }
        _x = _k / surface_get_width(_src);
        _y = _k / surface_get_height(_src);
    }
    __render3d_quad(shd_render3d_blur, _src, _out, _x, _y, _grain, _time);
    gpu_pop_state();
    _v.last = "post";
}

/// @ignore One surface through a shader into another
function __render3d_quad(_shader, _from, _to, _a, _b, _c, _d)
{
    surface_set_target(_to);
    shader_set(_shader);
    shader_set_uniform_f(__render3d_uniform(_shader, "u_p"), _a, _b, _c, _d);
    draw_surface_stretched(_from, 0, 0, surface_get_width(_to), surface_get_height(_to));
    shader_reset();
    surface_reset_target();
}
