// The autotest, on both paths: every function, pictures that are checked by their pixels, and pictures to look at.

function R3Autotest(_demo) constructor
{
    global.r3_run = self;
    demo = _demo;
    only = "";
    for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("-only=", parameter_string(_i)) == 1) only = string_replace_all(string_delete(parameter_string(_i), 1, 6), "_", " ");
    passed = 0; failed = 0; starts = 0; lines = []; part = "start"; bad_here = 0;
    buttons = false;
    screen = undefined;   // a test's own drawing over the whole window
    plan = []; at = 0; frames = 0; ended = false; before = 0;
    static log = function(_line)
    {
        array_push(lines, _line);
        show_debug_message("R3: " + _line);
        // at once into a file as well: after a crash it says how far it came
        if (os_browser != browser_not_a_browser) return;
        var _f = array_length(lines) == 1 ? file_text_open_write("gmrender3d_autotest_trace.txt") : file_text_open_append("gmrender3d_autotest_trace.txt");
        file_text_write_string(_f, _line + "\n");
        file_text_close(_f);
    };
    static ok = function(_good, _what)
    {
        if (_good) { passed++; return true; }
        failed++; bad_here++;
        if (bad_here <= 15) log($"  FAILED {part}: {_what}   [{render3d_last_error()}]");
        return false;
    };
    static write = function(_end)
    {
        if (os_browser != browser_not_a_browser) return;
        var _f = file_text_open_write("gmrender3d_autotest_log.txt");
        for (var _i = 0; _i < array_length(lines); _i++) file_text_write_string(_f, lines[_i] + "\n");
        file_text_write_string(_f, _end);
        file_text_close(_f);
    };
    // each step of the plan is [name, function(frame)]: called every frame until it returns true
    // (the argument -only=<part of a name> runs just those: "-only=filament: light")
    static add = function(_name, _f) { if (only == "" || string_pos(only, _name) > 0 || string_pos("start ", _name) == 1) array_push(plan, [_name, _f]); };
    static page = function(_path, _name, _make, _frames, _set)
    {
        var _s = { path: _path, name: _name, make: _make, frames: _frames, set: _set, since: 0, last: 0 };
        add($"picture {_name}", method(_s, function(_n)
        {
            var _r = global.r3_run;
            if (_n == 1) { since = get_timer(); global.r3_page = make; _r.demo.open(function() { return new global.r3_page(); }); if (set != undefined) set(_r.demo.page); }
            if (os_browser != browser_not_a_browser) surface_getpixel(application_surface, 0, 0);   // waits for the graphics, which run behind the script
            // a computer that draws in software gets fewer frames
            if (_n < frames && (_n < 4 || get_timer() - since < 20000000)) return false;
            if (frames > 0) { _r.demo.shot = $"{path}_{name}"; frames = 0; last = _n; since = get_timer(); }
            // browsers and phones: somebody outside takes the picture when the line "shot" comes
            if (_n < last + (os_browser == browser_not_a_browser ? 2 : 6) || ((os_browser != browser_not_a_browser || os_type == os_android) && get_timer() - since < 3000000)) return false;
            _r.demo.open(undefined);
            _r.buttons = false;
            return true;
        }));
    };
    static step = function()
    {
        if (ended) return;
        if (at >= array_length(plan))
        {
            ended = true;
            var _result = failed == 0 && (passed > 280 * starts || only != "") ? "PASS" : "FAIL";
            log($"{passed} passed, {failed} failed");
            write($"RESULT={_result}\n");
            show_debug_message($"R3: RESULT={_result}");
            if (os_browser == browser_not_a_browser) game_end();
            return;
        }
        var _p = plan[at];
        if (frames == 0) { part = _p[0]; log(part + "..."); before = passed + failed; bad_here = 0; time = get_timer(); }
        frames++;
        var _f = _p[1];
        if (!_f(frames))
        {
            if (frames < 1800) return;
            ok(false, "this never ended");
        }
        log($"{part}: {passed + failed - before} checks, {bad_here} failed, {(get_timer() - time) div 1000} ms");
        at++; frames = 0;
    };
    static draw = function()
    {
        if (screen != undefined) { screen(); return; }
        if (demo.page != undefined) return;
        for (var _i = max(0, array_length(lines) - 28), _y = 16; _i < array_length(lines); _i++) { r3_text(16, _y, lines[_i], #c9d6e2); _y += 24; }
    };

    log($"os {os_type}, browser {os_browser}");
    var _paths = [["filament", Render3DPath.Filament], ["light", Render3DPath.Light]];
    for (var _i = 0; _i < 2; _i++)
    {
        var _name = _paths[_i][0], _path = _paths[_i][1];
        if (!render3d_supports(_path)) { log($"{_name}: not on this platform"); continue; }
        starts++;
        add($"start {_name}", method({ path: _path }, function(_n)
        {
            if (_n < 10) return false;
            var _r = global.r3_run, _t = get_timer();
            _r.ok(_r.demo.start(path), "render3d_init");
            _r.log($"{render3d_get_version()}, {render3d_get_card()}, start {(get_timer() - _t) div 1000} ms");
            return true;
        }));
        var _tests = [["errors and handles", r3_t_errors], ["nodes", r3_t_nodes], ["transforms in buffers", r3_t_buffers], ["meshes and rays", r3_t_meshes], ["models", r3_t_models],
            ["animations", r3_t_anims], ["materials and textures", r3_t_materials], ["lights and skies", r3_t_lights], ["cameras", r3_t_cameras], ["GMBlender's files", r3_t_blender],
            ["the right way round", r3_t_flag], ["a picture pixel by pixel", r3_t_texels], ["frames stay the same", r3_t_same], ["light and shadow", r3_t_shadow], ["a blurred highlight", r3_t_highlight], ["every setting", r3_t_settings], ["see-through background", r3_t_clear], ["a view changes size", r3_t_resize], ["full screen and back", r3_t_full], ["own drawing over it", r3_t_own], ["many", r3_t_many]];
        for (var _k = 0; _k < array_length(_tests); _k++) add($"{_name}: {_tests[_k][0]}", _tests[_k][1]);
        page(_name, "room", R3Room, 40, function(_p) { global.r3_run.buttons = true; });
        page(_name, "night", R3Room, 40, function(_p) { _p.set_night(true); _p.cam.distance = 4.6; _p.cam.angle = -20; });
        page(_name, "low", R3Room, 30, function(_p) { render3d_view_set_quality(_p.view, Render3DQuality.Low); });
        page(_name, "effects", R3Room, 40, function(_p) { for (var _k = 4; _k < 8; _k++) render3d_view_set(_p.view, _p.options[_k][1], _p.options[_k][2]); _p.cam.distance = 4; });
        page(_name, "materials", R3Materials, 40, undefined);
        page(_name, "many", R3Many, 40, undefined);
        if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios)      // 37 MB, and slow on a small graphics card
        {
            page(_name, "villa", R3Villa, 12, undefined);
            page(_name, "villa_night", R3Villa, 12, function(_p) { _p.start(1); _p.time = 9; });
            page(_name, "villa_statues", R3Villa, 12, function(_p) { _p.start(2); _p.time = 3; });
            page(_name, "villa_lamps", R3Villa, 12, function(_p) { _p.start(3); _p.time = 5; });
            page(_name, "villa_crowd", R3Villa, 12, function(_p) { _p.start(6); _p.time = 6; });
            page(_name, "villa_lanterns", R3Villa, 12, function(_p) { _p.start(7); _p.time = 9; });
        }
    }
}

// ---------------------------------------------------------------------------------------------------------------------
function r3_ok(_good, _what) { return global.r3_run.ok(_good, _what); }
function r3_near(_v, _e, _error, _what) { return r3_ok(is_numeric(_v) && abs(_v - _e) <= _error, $"{_what}: {_v}, expected {_e}"); }
function r3_good(_code, _what) { return r3_ok(_code == Render3DError.Ok, $"{_what}: {_code}"); }
function r3_code(_code, _expected, _what) { return r3_ok(_code == _expected && render3d_last_error_code() == _expected && render3d_last_error() != "", $"{_what}: {_code}, expected {_expected}"); }
function r3_none(_value, _expected, _what) { return r3_ok(_value == 0 && render3d_last_error_code() == _expected && render3d_last_error() != "", $"{_what}: {_value}, {render3d_last_error_code()}, expected {_expected}"); }
function r3_at(_v, _x, _y, _z, _error, _what) { return r3_ok(is_struct(_v) && abs(_v.x - _x) <= _error && abs(_v.y - _y) <= _error && abs(_v.z - _z) <= _error, $"{_what}: {_v}, expected {_x}, {_y}, {_z}"); }
function r3_world_at(_n, _x, _y, _z, _error, _what)
{
    var _a = render3d_node_get(_n, Render3DNode.WorldX), _b = render3d_node_get(_n, Render3DNode.WorldY), _c = render3d_node_get(_n, Render3DNode.WorldZ);
    return r3_ok(abs(_a - _x) <= _error && abs(_b - _y) <= _error && abs(_c - _z) <= _error, $"{_what}: {_a}, {_b}, {_c}, expected {_x}, {_y}, {_z}");
}

function r3_t_errors(_n)
{
    r3_ok(render3d_is_ready(), "ready");
    r3_ok(string_length(render3d_get_version()) > 4, "version");
    r3_ok(render3d_supports(Render3DPath.Light) && !render3d_supports(77), "supports");
    r3_ok(render3d_init(Render3DPath.Best) != Render3DError.Ok, "a second start");
    r3_code(render3d_node_set_position(12345, 0, 0, 0), Render3DError.InvalidHandle, "no such node");
    r3_code(render3d_scene_destroy(-1), Render3DError.InvalidHandle, "below 0");
    r3_code(render3d_scene_destroy(NaN), Render3DError.InvalidHandle, "not a number");
    var _s = render3d_scene_create(), _m = render3d_mesh_create_box(1, 1, 1), _o = render3d_node_create_mesh(_s, _m, 0);
    r3_ok(_s > 0 && _m > 0 && _o > 0, "made");
    r3_ok(render3d_handle_kind(_s) == Render3DKind.Scene && render3d_handle_kind(_m) == Render3DKind.Mesh && render3d_handle_kind(_o) == Render3DKind.Node && render3d_handle_kind(3.5) == Render3DKind.None, "kinds");
    r3_code(render3d_node_set_position(_s, 0, 0, 0), Render3DError.WrongKind, "a scene is no node");
    r3_none(render3d_node_create_mesh(_s, _o, 0), Render3DError.WrongKind, "a node is no mesh");
    r3_code(render3d_node_set_position(_o, NaN, 0, 0), Render3DError.InvalidArgument, "NaN");
    r3_code(render3d_node_set_position(_o, infinity, 0, 0), Render3DError.InvalidArgument, "infinity");
    r3_code(render3d_node_set(_o, 99, 0), Render3DError.InvalidArgument, "a parameter that isn't there");
    r3_none(render3d_mesh_create_box(0, 1, 1), Render3DError.InvalidArgument, "a flat box");
    r3_none(render3d_mesh_create_sphere(-1, 8), Render3DError.InvalidArgument, "a sphere below 0");
    r3_none(render3d_view_create(_s, 0, 10), Render3DError.InvalidArgument, "an empty view");
    r3_none(render3d_view_create(_s, 100000, 10), Render3DError.InvalidArgument, "a big view");
    r3_none(render3d_model_load("no_such_file.glb"), Render3DError.NotFound, "no such model");
    r3_none(render3d_texture_load("no_such_file.png"), Render3DError.NotFound, "no such picture");
    r3_code(render3d_scene_load_sky(_s, "no_such_file.hdr"), Render3DError.NotFound, "no such sky");
    // rubbish instead of files
    var _b = buffer_create(4096, buffer_fixed, 1);
    random_set_seed(5);
    for (var _i = 0; _i < 4096; _i++) buffer_poke(_b, _i, buffer_u8, irandom(255));
    r3_none(render3d_model_load_buffer(_b, 0, 4096), Render3DError.InvalidData, "rubbish model");
    r3_none(render3d_texture_load_buffer(_b, 0, 4096), Render3DError.InvalidData, "rubbish picture");
    r3_code(render3d_scene_load_sky_buffer(_s, _b, 0, 4096), Render3DError.InvalidData, "rubbish sky");
    r3_none(render3d_model_load_buffer(_b, 4000, 4096), Render3DError.BufferTooSmall, "beyond the buffer");
    r3_none(render3d_model_load_buffer(_b, -4, 10), Render3DError.InvalidArgument, "before the buffer");
    r3_none(render3d_texture_create(_b, 0, 64, 64), Render3DError.BufferTooSmall, "too few pixels");
    r3_code(render3d_nodes_set_transforms(_b, 4090, 10, _b, 0, 0, Render3DLayout.Matrix, Render3DSpace.Parent), Render3DError.BufferTooSmall, "too few handles");
    buffer_delete(_b);
    // a damaged real file: every cut and some wrong bytes
    _b = buffer_load("models/avocado.glb");
    if (r3_ok(_b >= 0, "avocado.glb"))
    {
        var _size = buffer_get_size(_b), _bad = 0;
        for (var _i = 1; _i < 20; _i++) { var _x = render3d_model_load_buffer(_b, 0, (_size * _i) div 20); if (_x != 0) { _bad++; render3d_model_destroy(_x); } }
        r3_ok(_bad == 0, $"cut files: {_bad} were taken");
        for (var _i = 0; _i < 60; _i++)
        {
            var _p = 12 + irandom(1800), _was = buffer_peek(_b, _p, buffer_u8);
            buffer_poke(_b, _p, buffer_u8, irandom(255));
            var _x = render3d_model_load_buffer(_b, 0, _size);
            if (_x != 0) { var _k = render3d_node_create_model(_s, _x); render3d_update(0.1); if (_k != 0) render3d_node_destroy(_k); render3d_model_destroy(_x); }
            buffer_poke(_b, _p, buffer_u8, _was);
        }
        r3_ok(true, "damaged files didn't end the game");
        buffer_delete(_b);
    }
    // what uses a thing keeps it
    r3_good(render3d_mesh_destroy(_m), "mesh destroyed");
    r3_ok(!render3d_is_valid(_m) && render3d_is_valid(_o), "the node stays");
    r3_good(render3d_scene_destroy(_s), "scene destroyed");
    r3_ok(!render3d_is_valid(_o) && !render3d_is_valid(_s), "its nodes went too");
    r3_code(render3d_update(-1), Render3DError.InvalidArgument, "time backwards");
    return true;
}

/// Scale along its own axes, then rotation, then position. (matrix_build scales after the rotation: it shears)
function r3_matrix(_x, _y, _z, _rx, _ry, _rz, _sx, _sy, _sz) { return matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, _sx, _sy, _sz), matrix_build(_x, _y, _z, _rx, _ry, _rz, 1, 1, 1)); }

function r3_t_nodes(_n)
{
    var _s = render3d_scene_create(), _a = render3d_node_create(_s, 0), _b = render3d_node_create(_s, _a);
    r3_good(render3d_node_set_position(_a, 1, 2, 3), "position");
    r3_near(render3d_node_get(_a, Render3DNode.Y), 2, 0, "y");
    render3d_node_set_position(_b, 1, 0, 0);
    r3_world_at(_b, 2, 2, 3, 0.0001, "child");
    render3d_node_set_rotation(_a, 0, 0, 90);
    var _v = matrix_transform_vertex(matrix_build(1, 2, 3, 0, 0, 90, 1, 1, 1), 1, 0, 0);
    r3_world_at(_b, _v[0], _v[1], _v[2], 0.0001, "turned as matrix_build does");
    // three angles and three scales at once, against GameMaker's own matrix
    render3d_node_set_transform(_a, 1, -2, 0.5, 20, -35, 70, 2, 0.5, 3);
    _v = matrix_transform_vertex(r3_matrix(1, -2, 0.5, 20, -35, 70, 2, 0.5, 3), 0.3, -0.4, 0.8);
    r3_at(render3d_node_to_world(_a, 0.3, -0.4, 0.8), _v[0], _v[1], _v[2], 0.0005, "node_to_world against matrix_build");
    var _m = render3d_node_get_matrix(_a), _g = r3_matrix(1, -2, 0.5, 20, -35, 70, 2, 0.5, 3), _e = 0;
    for (var _i = 0; _i < 16; _i++) _e = max(_e, abs(_m[_i] - _g[_i]));
    r3_near(_e, 0, 0.0005, "node_get_matrix");
    r3_near(render3d_node_get(_a, Render3DNode.RotationX), 20, 0.01, "its angle x"); r3_near(render3d_node_get(_a, Render3DNode.RotationY), -35, 0.01, "its angle y"); r3_near(render3d_node_get(_a, Render3DNode.RotationZ), 70, 0.01, "its angle z");
    render3d_node_set_transform(_b, 0, 0, 0, 0, 0, 0, 1, 1, 1);
    r3_good(render3d_node_set_matrix(_b, _g, Render3DSpace.World), "set_matrix");
    r3_world_at(_b, 1, -2, 0.5, 0.001, "set_matrix in the scene");
    // parents
    render3d_node_set_transform(_a, 5, 0, 0, 0, 0, 90, 1, 1, 1);
    var _c = render3d_node_create(_s, 0);
    render3d_node_set_position(_c, 1, 1, 1);
    r3_good(render3d_node_set_parent(_c, _a, true), "parent, stays");
    r3_world_at(_c, 1, 1, 1, 0.0001, "it stayed");
    render3d_node_set_parent(_c, 0, false);
    r3_ok(render3d_node_get_parent(_c) == 0 && render3d_node_get_scene(_c) == _s, "no parent");
    r3_code(render3d_node_set_parent(_a, _b, false), Render3DError.InvalidArgument, "its own child as a parent");
    r3_ok(render3d_node_count_children(_a) == 1 && render3d_node_get_child(_a, 0) == _b && render3d_node_get_child(_a, 5) == 0, "children");
    r3_good(render3d_node_set_name(_b, "hand ñ"), "name");
    r3_ok(render3d_node_find(_a, "hand ñ") == _b && render3d_node_get_name(_b) == "hand ñ" && render3d_node_find(_a, "foot") == 0, "find");
    // fronts
    render3d_node_set_transform(_c, 1, 1, 1, 0, 0, 0, 1, 1, 1);
    r3_good(render3d_node_look_at(_c, 4, 5, 1), "look_at");
    r3_at(render3d_node_to_world(_c, 0, 5, 0), 4, 5, 1, 0.001, "its front is +y");
    var _l = render3d_node_create_light(_s, Render3DLight.Spot);
    render3d_node_set_position(_l, 0, 0, 5);
    render3d_node_look_at(_l, 0, 5, 0);
    var _d = sqrt(50);
    r3_at(render3d_node_to_world(_l, 0, -_d, 0), 0, 5, 0, 0.001, "a light's front is -y");
    // quaternion: 90 degrees round z, as matrix_build's
    render3d_node_set_transform(_c, 0, 0, 0, 0, 0, 90, 1, 1, 1);
    var _p = render3d_node_to_world(_c, 1, 0, 0);
    render3d_node_set_rotation(_c, 0, 0, 0);
    r3_good(render3d_node_set_quaternion(_c, 0, 0, dsin(45), dcos(45)), "quaternion");
    var _q = render3d_node_to_world(_c, 1, 0, 0);
    r3_ok(abs(abs(_q.y) - 1) < 0.001, $"a quaternion turns 90 degrees: {_q}");
    r3_ok(abs(abs(_p.y) - 1) < 0.001, $"an angle turns 90 degrees: {_p}");
    render3d_node_set_rotation(_c, 0, 0, 0);
    r3_good(render3d_node_set_extra_rotation(_c, 0, 0, 90), "extra_rotation");
    _q = render3d_node_to_world(_c, 1, 0, 0);
    r3_at(_q, _p.x, _p.y, _p.z, 0.001, "extra_rotation turns the same way");
    render3d_node_set_extra_rotation(_c, 0, 0, 0);
    r3_good(render3d_node_set_motion(_c, 2, 0, 0, 0, 0, 90), "motion");
    render3d_update(0.5);
    r3_near(render3d_node_get(_c, Render3DNode.X), 1, 0.0001, "it moved");
    r3_near(render3d_node_get(_c, Render3DNode.RotationZ), 45, 0.01, "it turned");
    r3_good(render3d_node_set(_c, Render3DNode.User, 42.5), "user"); r3_near(render3d_node_get(_c, Render3DNode.User), 42.5, 0, "user");
    r3_good(render3d_node_set(_a, Render3DNode.Visible, false), "visible"); r3_near(render3d_node_get(_a, Render3DNode.Visible), 0, 0, "visible");
    r3_good(render3d_node_destroy(_a), "destroy"); r3_ok(!render3d_is_valid(_b), "its children went too");
    render3d_scene_destroy(_s);
    return true;
}

function r3_t_buffers(_n)
{
    var _s = render3d_scene_create(), _m = render3d_mesh_create_box(1, 1, 1), _h = buffer_create(800, buffer_fixed, 8), _b = buffer_create(100 * 64, buffer_fixed, 4);
    r3_ok(render3d_node_create_many(_s, _m, 0, 100, _h, 0) == 100, "create_many");
    for (var _i = 0; _i < 100; _i++) { buffer_poke(_b, _i * 12, buffer_f32, _i); buffer_poke(_b, _i * 12 + 4, buffer_f32, -_i); buffer_poke(_b, _i * 12 + 8, buffer_f32, 2); }
    r3_ok(render3d_nodes_set_transforms(_h, 0, 100, _b, 0, 0, Render3DLayout.Position, Render3DSpace.World) == 100, "positions");
    r3_world_at(buffer_peek(_h, 50 * 8, buffer_f64), 50, -50, 2, 0.0001, "position 50");
    for (var _i = 0; _i < 100; _i++) { var _o = _i * 36; buffer_poke(_b, _o, buffer_f32, _i); buffer_poke(_b, _o + 4, buffer_f32, 1); buffer_poke(_b, _o + 8, buffer_f32, 0); buffer_poke(_b, _o + 12, buffer_f32, 10); buffer_poke(_b, _o + 16, buffer_f32, 20); buffer_poke(_b, _o + 20, buffer_f32, 30); buffer_poke(_b, _o + 24, buffer_f32, 1); buffer_poke(_b, _o + 28, buffer_f32, 2); buffer_poke(_b, _o + 32, buffer_f32, 3); }
    r3_ok(render3d_nodes_set_transforms(_h, 0, 100, _b, 0, 0, Render3DLayout.PositionRotationScale, Render3DSpace.Parent) == 100, "position, rotation, scale");
    r3_ok(render3d_nodes_write_matrices(_h, 0, 100, _b, 0, Render3DSpace.World) == 100, "write_matrices");
    var _g = r3_matrix(7, 1, 0, 10, 20, 30, 1, 2, 3), _e = 0;
    for (var _i = 0; _i < 16; _i++) _e = max(_e, abs(_g[_i] - buffer_peek(_b, 7 * 64 + _i * 4, buffer_f32)));
    r3_near(_e, 0, 0.0005, "the same matrix as matrix_build");
    for (var _i = 0; _i < 100; _i++) buffer_poke(_b, _i * 64 + 48, buffer_f32, 1000 + _i);
    r3_ok(render3d_nodes_set_transforms(_h, 0, 100, _b, 0, 0, Render3DLayout.Matrix, Render3DSpace.World) == 100, "matrices");
    r3_near(render3d_node_get(buffer_peek(_h, 80 * 8, buffer_f64), Render3DNode.WorldX), 1080, 0.001, "matrix 80");
    r3_near(render3d_node_get(buffer_peek(_h, 80 * 8, buffer_f64), Render3DNode.ScaleZ), 3, 0.001, "its scale");
    // one that is gone is left out
    render3d_node_destroy(buffer_peek(_h, 0, buffer_f64));
    r3_ok(render3d_nodes_set_transforms(_h, 0, 100, _b, 0, 64, Render3DLayout.Position, Render3DSpace.World) == 99, "one is gone");
    for (var _i = 0; _i < 600; _i++) buffer_poke(_b, _i * 4, buffer_f32, _i % 6 == 2 ? 1 : 0);
    r3_ok(render3d_nodes_set_motions(_h, 0, 100, _b, 0) == 99, "motions");
    var _z = render3d_node_get(buffer_peek(_h, 8, buffer_f64), Render3DNode.Z);
    render3d_update(0.25);
    r3_near(render3d_node_get(buffer_peek(_h, 8, buffer_f64), Render3DNode.Z) - _z, 0.25, 0.001, "it moved");
    var _a = render3d_handles_buffer([1, 2, 3]);
    r3_ok(buffer_get_size(_a) == 24 && buffer_peek(_a, 16, buffer_f64) == 3, "handles_buffer");
    buffer_delete(_a); buffer_delete(_h); buffer_delete(_b);
    render3d_scene_destroy(_s); render3d_mesh_destroy(_m);
    return true;
}

/// A quad that looks at +y, 2 x 2, uv 0, 0 at its upper left
function r3_quad_mesh()
{
    var _v = buffer_create(4 * 36, buffer_fixed, 4), _c = [[-1, 1, 0, 0], [1, 1, 1, 0], [1, -1, 1, 1], [-1, -1, 0, 1]], _i = buffer_create(12, buffer_fixed, 2), _x = [0, 1, 2, 0, 2, 3];
    for (var _k = 0; _k < 4; _k++)
    {
        var _o = _k * 36;
        buffer_poke(_v, _o, buffer_f32, _c[_k][0]); buffer_poke(_v, _o + 4, buffer_f32, 0); buffer_poke(_v, _o + 8, buffer_f32, _c[_k][1]);
        buffer_poke(_v, _o + 12, buffer_f32, 0); buffer_poke(_v, _o + 16, buffer_f32, 1); buffer_poke(_v, _o + 20, buffer_f32, 0);
        buffer_poke(_v, _o + 24, buffer_u32, $ffffffff);
        buffer_poke(_v, _o + 28, buffer_f32, _c[_k][2]); buffer_poke(_v, _o + 32, buffer_f32, _c[_k][3]);
    }
    for (var _k = 0; _k < 6; _k++) buffer_poke(_i, _k * 2, buffer_u16, _x[_k]);
    var _m = render3d_mesh_create_buffer(_v, 0, 4, Render3DVertex.Position + Render3DVertex.Normal + Render3DVertex.Color + Render3DVertex.Texcoord, _i, 0, 6, Render3DIndex.U16);
    buffer_delete(_v); buffer_delete(_i);
    return _m;
}

function r3_t_meshes(_n)
{
    var _s = render3d_scene_create(), _all = [render3d_mesh_create_box(1, 2, 3), render3d_mesh_create_sphere(1, 24), render3d_mesh_create_plane(2, 4, 1, 1, 2), render3d_mesh_create_cylinder(1, 0.5, 2, 24), render3d_mesh_create_capsule(0.5, 2, 24), render3d_mesh_create_torus(1, 0.25, 32), r3_quad_mesh()];
    var _box = [[0.5, 1, 1.5], [1, 1, 1], [1, 2, 0], [1, 1, 1], [0.5, 0.5, 1], [1.25, 1.25, 0.25], [1, 0, 1]], _names = ["box", "sphere", "plane", "cylinder", "capsule", "torus", "own"];
    for (var _i = 0; _i < 7; _i++)
    {
        if (!r3_ok(_all[_i] != 0, _names[_i])) continue;
        var _b = render3d_mesh_get_bounds(_all[_i]), _e = _box[_i];
        r3_ok(abs(_b.x2 - _e[0]) < 0.02 && abs(_b.y2 - _e[1]) < 0.02 && abs(_b.z2 - _e[2]) < 0.02 && abs(_b.x1 + _e[0]) < 0.02 && abs(_b.y1 + _e[1]) < 0.02 && abs(_b.z1 + _e[2]) < 0.02, $"the box round the {_names[_i]}: {_b}");
    }
    var _a = render3d_node_create_mesh(_s, _all[0], 0), _c = render3d_node_create_mesh(_s, _all[1], 0);
    render3d_node_set_position(_a, 0, 0, 5);
    render3d_node_set_position(_c, 10, 0, 0);
    var _h = render3d_scene_raycast(_s, 0, 0, 20, 0, 0, -1, 0, -1);
    if (r3_ok(_h != undefined, "a ray down")) { r3_ok(_h.node == _a && _h.root == _a, "which node"); r3_near(_h.distance, 13.5, 0.001, "how far"); r3_at(_h, 0, 0, 6.5, 0.001, "where"); r3_near(_h.nz, 1, 0.001, "the top looks up"); }
    _h = render3d_scene_raycast(_s, 20, 0, 0, -5, 0, 0, 0, -1);
    if (r3_ok(_h != undefined, "a ray to the sphere")) { r3_near(_h.x, 11, 0.02, "its side"); r3_near(_h.nx, 1, 0.05, "looks outwards"); r3_near(_h.distance, 9, 0.02, "its length doesn't count"); }
    r3_ok(render3d_scene_raycast(_s, 20, 0, 0, -1, 0, 0, 5, -1) == undefined, "too short");
    r3_ok(render3d_scene_raycast(_s, 0, 0, 20, 0, 0, 1, 0, -1) == undefined, "the other way");
    render3d_node_set(_a, Render3DNode.Pickable, false);
    r3_ok(render3d_scene_raycast(_s, 0, 0, 20, 0, 0, -1, 0, -1) == undefined, "not pickable");
    render3d_node_set(_a, Render3DNode.Pickable, true); render3d_node_set(_a, Render3DNode.Mask, 4);
    r3_ok(render3d_scene_raycast(_s, 0, 0, 20, 0, 0, -1, 0, 1) == undefined && render3d_scene_raycast(_s, 0, 0, 20, 0, 0, -1, 0, 4) != undefined, "masks");
    var _p = render3d_node_create_mesh(_s, _all[2], 0);
    render3d_node_set_position(_p, 50, 0, 0);
    _h = render3d_scene_raycast(_s, 50, 0, 5, 0, 0, -1, 0, -1);
    r3_ok(_h != undefined && _h.nz > 0.99, "the plane looks up");
    var _q = render3d_node_create_mesh(_s, _all[6], 0);
    render3d_node_set_position(_q, -50, 0, 0);
    _h = render3d_scene_raycast(_s, -50.5, 5, 0.5, 0, -1, 0, 0, -1);
    if (r3_ok(_h != undefined, "my own mesh")) { r3_near(_h.u, 0.25, 0.001, "u"); r3_near(_h.v, 0.25, 0.001, "v"); r3_near(_h.ny, 1, 0.001, "looks at +y"); }
    var _b = render3d_node_get_bounds(_a);
    r3_near(_b.z2, 6.5, 0.001, "node_get_bounds");
    // new corners
    var _v = buffer_create(36, buffer_fixed, 4), _w = buffer_create(4, buffer_fixed, 4);
    var _z = [0, 0, 0, 1, 0, 0, 0, 0, 1];
    for (var _i = 0; _i < 9; _i++) buffer_poke(_v, _i * 4, buffer_f32, _z[_i]);
    var _t = render3d_mesh_create_buffer(_v, 0, 3, Render3DVertex.Position, _v, 0, 0, Render3DIndex.None);
    if (r3_ok(_t != 0, "a triangle without normals or numbers"))
    {
        buffer_poke(_v, 12, buffer_f32, 7);
        r3_good(render3d_mesh_update(_t, _v, 0), "mesh_update");
        r3_near(render3d_mesh_get_bounds(_t).x2, 7, 0.001, "its new size");
        r3_code(render3d_mesh_update(_t, _w, 0), Render3DError.BufferTooSmall, "too few corners");
        render3d_mesh_destroy(_t);
    }
    buffer_poke(_v, 0, buffer_u16, 99);
    r3_none(render3d_mesh_create_buffer(_v, 0, 3, Render3DVertex.Position, _v, 0, 3, Render3DIndex.U16), Render3DError.InvalidArgument, "a corner that isn't there");
    r3_none(render3d_mesh_create_buffer(_v, 0, 3, Render3DVertex.Normal, _v, 0, 0, Render3DIndex.None), Render3DError.InvalidArgument, "no positions");
    buffer_delete(_v); buffer_delete(_w);
    render3d_scene_destroy(_s);
    for (var _i = 0; _i < 7; _i++) render3d_mesh_destroy(_all[_i]);
    return true;
}

function r3_t_models(_n)
{
    if (_n == 1) global.r3_load = { model: 0, error: "", calls: 0 };
    if (_n == 1)
    {
        var _s = render3d_scene_create(), _m = render3d_model_load_file("models/fox.glb");
        if (!r3_ok(_m != 0, "fox.glb")) return true;
        var _i = render3d_model_get_info(_m);
        r3_ok(_i.clips == 3 && _i.bones == 24 && _i.meshes == 1 && _i.materials == 1 && _i.triangles == 576, $"info: {_i}");
        r3_ok(render3d_model_get_clip_name(_m, 1) == "Walk" && render3d_model_find_clip(_m, "Run") == 2 && render3d_model_find_clip(_m, "Fly") == -1, "clips");
        r3_near(render3d_model_get_clip_seconds(_m, 1), 0.708, 0.01, "the length of Walk");
        r3_ok(render3d_model_find_material(_m, "fox_material") == render3d_model_get_material(_m, 0) && render3d_model_get_material(_m, 9) == 0, "its material");
        var _a = render3d_node_create_model(_s, _m), _b = render3d_node_get_bounds(_a);
        r3_ok(_b.z2 > 70 && _b.z1 > -2 && _b.y2 - _b.y1 > 120, $"it stands on its feet, along y: {_b}");
        var _f = render3d_node_find(_a, "b_Head_05");
        r3_ok(_f != 0 && render3d_node_get(_f, Render3DNode.WorldY) > 30 && render3d_node_get(_f, Render3DNode.WorldZ) > 40, $"its head is in front: {render3d_node_get(_f, Render3DNode.WorldY)}, {render3d_node_get(_f, Render3DNode.WorldZ)}");
        var _h = render3d_scene_raycast(_s, 0, 0, 500, 0, 0, -1, 0, -1);
        r3_ok(_h != undefined && _h.root == _a && _h.z > 50, $"a ray meets its back: {_h}");
        r3_good(render3d_model_destroy(_m), "destroyed");
        r3_ok(render3d_is_valid(_a), "its nodes stay");
        render3d_scene_destroy(_s);
        if (__render3d_browser()) return true;
        r3_good(render3d_model_load_async("models/lantern.glb", function(_model, _error) { global.r3_load.model = _model; global.r3_load.error = _error; global.r3_load.calls++; }), "load_async");
        r3_good(render3d_model_load_async("models/nothing.glb", function(_model, _error) { if (_model == 0 && _error != "") global.r3_load.calls += 10; }), "load_async of nothing");
        return false;
    }
    if (global.r3_load.calls < 11 && _n < 600) return false;
    r3_ok(global.r3_load.calls == 11 && global.r3_load.model != 0, $"the callbacks: {global.r3_load}");
    var _b = render3d_model_get_bounds(global.r3_load.model);
    r3_ok(_b.z2 - _b.z1 > 20, $"the lantern is tall: {_b}");
    render3d_model_destroy(global.r3_load.model);
    return true;
}

function r3_t_anims(_n)
{
    if (_n > 1)   // callbacks come between two frames
    {
        if (global.r3_ends == -1 && _n < 60) return false;
        r3_ok(global.r3_ends == 2, $"the end was told: {global.r3_ends}");
        return true;
    }
    var _s = render3d_scene_create(), _m = render3d_model_load_file("models/fox.glb"), _a = render3d_node_create_model(_s, _m), _f = render3d_node_find(_a, "b_LeftFoot01_017");
    r3_near(render3d_anim_get(_a, Render3DAnim.Clip), -1, 0, "nothing plays");
    var _y = render3d_node_get(_f, Render3DNode.WorldY);
    r3_good(render3d_anim_play(_a, 1, true, 1, 0), "play");
    var _low = 1000, _high = -1000;
    repeat (20) { render3d_update(0.0354); var _v = render3d_node_get(_f, Render3DNode.WorldY); _low = min(_low, _v); _high = max(_high, _v); }
    r3_ok(_high - _low > 15, $"the foot goes to and fro: {_low} to {_high}");
    r3_ok(render3d_anim_get(_a, Render3DAnim.Playing) == 1 && render3d_anim_get(_a, Render3DAnim.Clip) == 1, "it plays");
    r3_near(render3d_anim_get(_a, Render3DAnim.Seconds), 0.708, 0.01, "seconds");
    r3_good(render3d_anim_set(_a, Render3DAnim.Time, 0.3), "time"); r3_near(render3d_anim_get(_a, Render3DAnim.Time), 0.3, 0.001, "time");
    render3d_anim_set(_a, Render3DAnim.Speed, 0); render3d_update(0.1); r3_near(render3d_anim_get(_a, Render3DAnim.Time), 0.3, 0.001, "speed 0");
    r3_code(render3d_anim_play(_a, 7, true, 1, 0), Render3DError.InvalidArgument, "no such clip");
    // once, then the callback
    r3_good(render3d_anim_on_end(_a, function(_node, _clip) { global.r3_ends = _clip; }), "on_end");
    global.r3_ends = -1;
    render3d_anim_play(_a, 2, false, 1, 0.1);
    repeat (60) render3d_update(0.05);
    r3_near(render3d_anim_get(_a, Render3DAnim.Playing), 0, 0, "it ended");
    render3d_anim_on_end(_a, undefined);
    r3_good(render3d_anim_stop(_a), "stop");
    // a head that looks round, and a bone set by a buffer
    var _h = render3d_node_find(_a, "b_Head_05"), _c = render3d_node_to_world(_h, 10, 0, 0);
    render3d_node_set_extra_rotation(_h, 0, 0, 60);
    var _d = render3d_node_to_world(_h, 10, 0, 0);
    r3_ok(point_distance_3d(_c.x, _c.y, _c.z, _d.x, _d.y, _d.z) > 3, "extra_rotation of a bone");
    render3d_scene_destroy(_s); render3d_model_destroy(_m);
    return false;
}

function r3_t_materials(_n)
{
    var _m = render3d_material_create(Render3DMaterial.Lit);
    var _set = [[Render3DMaterialParam.Metal, 0.5], [Render3DMaterialParam.Roughness, 0.25], [Render3DMaterialParam.TileX, 3], [Render3DMaterialParam.ScrollY, -0.5], [Render3DMaterialParam.OutlineWidth, 0.01], [Render3DMaterialParam.AlphaMode, 2], [Render3DMaterialParam.DoubleSided, 1]];
    for (var _i = 0; _i < array_length(_set); _i++) { r3_good(render3d_material_set(_m, _set[_i][0], _set[_i][1]), $"set {_set[_i][0]}"); r3_near(render3d_material_get(_m, _set[_i][0]), _set[_i][1], 0.0001, $"get {_set[_i][0]}"); }
    var _c = render3d_material_clone(_m);
    render3d_material_set(_c, Render3DMaterialParam.Metal, 0);
    r3_ok(render3d_material_get(_m, Render3DMaterialParam.Metal) == 0.5 && render3d_material_get(_c, Render3DMaterialParam.TileX) == 3, "clone");
    render3d_update(1);
    r3_near(render3d_material_get(_m, Render3DMaterialParam.OffsetY) % 1, -0.5, 0.01, "it scrolls");
    r3_code(render3d_material_set(_m, 400, 1), Render3DError.InvalidArgument, "no such value");
    r3_none(render3d_material_create(9), Render3DError.InvalidArgument, "no such kind");
    var _b = buffer_create(64, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 200, 64);
    var _t = render3d_texture_create(_b, 0, 4, 4);
    r3_ok(_t != 0, "texture_create");
    r3_good(render3d_texture_set_sampling(_t, false, false), "sampling");
    r3_good(render3d_material_set_texture(_m, Render3DPicture.Base, _t), "set_texture");
    r3_good(render3d_texture_update(_t, _b, 0), "texture_update");
    r3_code(render3d_texture_update(_t, _b, 8), Render3DError.BufferTooSmall, "too few pixels");
    r3_good(render3d_texture_destroy(_t), "texture_destroy"); r3_ok(!render3d_is_valid(_t), "gone");
    r3_good(render3d_material_set_texture(_m, Render3DPicture.Base, 0), "no texture");
    buffer_delete(_b);
    render3d_material_destroy(_m); render3d_material_destroy(_c);
    return true;
}

function r3_t_lights(_n)
{
    var _s = render3d_scene_create(), _l = render3d_node_create_light(_s, Render3DLight.Spot);
    r3_good(render3d_light_set(_l, Render3DLightParam.Angle, 30), "angle"); r3_near(render3d_light_get(_l, Render3DLightParam.Angle), 30, 0.001, "angle");
    r3_good(render3d_light_set_color(_l, c_red), "colour");
    var _e = render3d_node_create(_s, 0);
    r3_code(render3d_light_set(_e, Render3DLightParam.Angle, 30), Render3DError.WrongKind, "not a light");
    r3_none(render3d_node_create_light(_s, 7), Render3DError.InvalidArgument, "no such light");
    r3_good(render3d_scene_set(_s, Render3DSky.Strength, 2), "sky strength"); r3_near(render3d_scene_get(_s, Render3DSky.Strength), 2, 0, "sky strength");
    // a sky from a picture: 64 x 32, the upper half red
    var _f = surface_create(64, 32);
    surface_set_target(_f); draw_clear(c_blue); draw_set_colour(c_red); draw_rectangle(0, 0, 64, 15, false); draw_set_colour(c_white); surface_reset_target();
    if (!__render3d_browser())
    {
        surface_save(_f, "gmrender3d_sky.png");
        r3_good(render3d_scene_load_sky(_s, "gmrender3d_sky.png"), "load_sky from the save folder");
        var _b = buffer_load("gmrender3d_sky.png");
        r3_good(render3d_scene_load_sky_buffer(_s, _b, 0, buffer_get_size(_b)), "load_sky_buffer");
        buffer_delete(_b);
        var _v = render3d_view_create(_s, 64, 64);
    if (!r3_ok(_v > 0, "a view")) return true;
        render3d_view_set(_v, Render3DView.Delay, 0);
        render3d_view_set(_v, Render3DView.ToneCurve, Render3DTone.Linear);
        render3d_scene_set(_s, Render3DSky.Strength, 1);
        render3d_view_set_camera(_v, 0, 0, 0, 0, -5, 0);
        var _p = r3_picture(_v);
        r3_ok(r3_is(_p, 32, 8, 255, 0, 0, 12) && r3_is(_p, 32, 56, 0, 0, 255, 12), $"red above, blue below: {r3_pixel(_p, 32, 8)}, {r3_pixel(_p, 32, 56)}");
        buffer_delete(_p.data);
        render3d_view_destroy(_v);
    }
    surface_free(_f);
    render3d_scene_destroy(_s);
    return true;
}

function r3_t_cameras(_n)
{
    var _s = render3d_scene_create(), _v = render3d_view_create(_s, 800, 600);
    if (!r3_ok(_v > 0, "a view")) return true;
    r3_good(render3d_view_set_camera(_v, 0, 10, 0, 0, 0, 0), "set_camera");
    r3_good(render3d_view_set_lens(_v, 60, 0.1, 100), "set_lens");
    var _p = render3d_view_to_screen(_v, 0, 0, 0);
    r3_ok(abs(_p.x - 400) < 0.01 && abs(_p.y - 300) < 0.01 && abs(_p.depth - 10) < 0.001 && _p.visible, $"the middle: {_p}");
    _p = render3d_view_to_screen(_v, 1, 0, 0); r3_ok(_p.x > 440, $"x goes to the right: {_p}");
    _p = render3d_view_to_screen(_v, 0, 0, 1); r3_near(_p.y, 300 - 300 / (10 * dtan(30)), 0.05, "z goes up");
    _p = render3d_view_to_screen(_v, 0, 20, 0); r3_ok(!_p.visible && _p.depth < 0, "behind the camera");
    _p = render3d_view_to_screen(_v, 2, 3, -1);
    var _r = render3d_view_to_ray(_v, _p.x, _p.y), _t = (3 - _r.y) / _r.dy;
    r3_ok(abs(_r.x + _r.dx * _t - 2) < 0.001 && abs(_r.z + _r.dz * _t + 1) < 0.001, $"to_ray is to_screen backwards: {_r}");
    r3_good(render3d_view_set_ortho(_v, 6, 0.1, 100), "set_ortho");
    _p = render3d_view_to_screen(_v, 0, 0, 3); r3_near(_p.y, 0, 0.01, "ortho: 6 metres high");
    r3_code(render3d_view_set_lens(_v, 60, 5, 1), Render3DError.InvalidArgument, "near beyond far");
    render3d_view_set_lens(_v, 60, 0.1, 100);
    var _m = render3d_mesh_create_box(1, 1, 1), _a = render3d_node_create_mesh(_s, _m, 0);
    render3d_node_set_position(_a, 2, 0, 0);
    _p = render3d_view_to_screen(_v, 2, 0.5, 0);
    var _h = render3d_view_pick(_v, _p.x, _p.y, -1);
    r3_ok(_h != undefined && _h.node == _a && render3d_view_pick(_v, 10, 10, -1) == undefined, "pick");
    // a camera that is a node
    var _c = render3d_node_create(_s, 0);
    render3d_node_set_position(_c, 0, -10, 0); render3d_node_set_rotation(_c, 0, 0, 180);
    r3_good(render3d_view_set_camera_node(_v, _c), "set_camera_node");
    _p = render3d_view_to_screen(_v, 1, 0, 0); r3_ok(_p.visible && _p.x < 360, $"from the other side x goes to the left: {_p}");
    r3_good(render3d_view_set_size(_v, 400, 300), "set_size"); r3_ok(render3d_view_get_width(_v) == 400 && render3d_view_get_height(_v) == 300 && render3d_view_get_scene(_v) == _s, "its size");
    var _b = buffer_create(128, buffer_fixed, 4);
    r3_good(render3d_view_write_matrices(_v, _b, 0), "write_matrices"); r3_code(render3d_view_write_matrices(_v, _b, 4), Render3DError.BufferTooSmall, "too small");
    buffer_delete(_b);
    render3d_view_destroy(_v); r3_ok(!render3d_is_valid(_v), "view gone");
    render3d_scene_destroy(_s); render3d_mesh_destroy(_m);
    return true;
}

function r3_t_blender(_n)
{
    if (!file_exists("models/island.glb")) { r3_ok(false, "island.glb"); return true; }
    var _s = render3d_scene_create(), _o = render3d_scene_add_blender(_s, "models/island.glb");
    if (!r3_ok(_o != undefined && _o.data != undefined, "add_blender")) return true;
    var _names = variable_struct_get_names(_o.nodes), _lights = 0, _cams = variable_struct_names_count(_o.cameras);
    for (var _i = 0; _i < array_length(_o.data.objects); _i++) if (_o.data.objects[_i].kind == "light") _lights++;
    r3_ok(array_length(_names) > 3 && _lights > 0 && _cams > 0, $"{array_length(_names)} nodes, {_lights} lights, {_cams} cameras");
    r3_ok(array_length(_names) == array_length(_o.data.objects), $"every object was found: {array_length(_names)} of {array_length(_o.data.objects)}");
    var _v = render3d_view_create(_s, 320, 180);
    r3_good(render3d_view_set_blender_camera(_v, _o), "its camera");
    r3_good(render3d_view_render(_v), "drawn");
    render3d_view_destroy(_v); render3d_scene_destroy(_s); render3d_model_destroy(_o.model);
    return true;
}

// --------------------------------------------------------------------------------------------------------------------- pictures
/// The view's picture now, as bytes
function r3_picture(_view)
{
    render3d_view_render(_view);
    render3d_view_render(_view);
    var _s = render3d_view_get_surface(_view), _w = render3d_view_get_width(_view), _h = render3d_view_get_height(_view), _b = buffer_create(_w * _h * 4, buffer_fixed, 1);
    if (_s != -1) buffer_get_surface(_b, _s, 0);
    return { data: _b, w: _w, h: _h };
}
/// A gold ball in strong sunlight, out of focus, with bloom: its highlight must not spread over the picture
function r3_t_highlight(_n)
{
    var _s = render3d_scene_create(), _ball = render3d_mesh_create_sphere(1, 48), _gold = render3d_material_create(Render3DMaterial.Lit), _green = render3d_material_create(Render3DMaterial.Unlit), _v = render3d_view_create(_s, 400, 200);
    render3d_material_set_color(_gold, Render3DMaterialColor.Base, #e0b040);
    render3d_material_set(_gold, Render3DMaterialParam.Metal, 1); render3d_material_set(_gold, Render3DMaterialParam.Roughness, 0.08);
    render3d_material_set_color(_green, Render3DMaterialColor.Base, #208040);
    var _a = render3d_node_create_mesh(_s, _ball, _gold), _b = render3d_node_create_mesh(_s, _ball, _green), _l = render3d_node_create_light(_s, Render3DLight.Sun);
    render3d_node_set_position(_a, -2, 0, 0); render3d_node_set_position(_b, 2, 0, 0);
    render3d_node_set_position(_l, -2, 6, 3); render3d_node_look_at(_l, 0, 0, 0);
    render3d_light_set(_l, Render3DLightParam.Strength, 40);
    render3d_scene_set(_s, Render3DSky.Strength, 0); render3d_scene_set(_s, Render3DSky.Visible, 0);
    render3d_view_set_color(_v, Render3DViewColor.Background, #203060, 1);
    render3d_view_set_quality(_v, Render3DQuality.High);
    render3d_view_set(_v, Render3DView.Delay, 0);
    render3d_view_set(_v, Render3DView.Occlusion, 0);
    render3d_view_set(_v, Render3DView.FocusDistance, 3);
    render3d_view_set_lens(_v, 40, 0.1, 50);
    render3d_view_set_camera(_v, 0, 7, 0, 0, 0, 0);
    var _first = undefined, _names = ["sharp", "blurred", "blurred without bloom"];
    for (var _k = 0; _k < 3; _k++)
    {
        render3d_view_set(_v, Render3DView.FocusBlur, _k == 0 ? 0 : 1.5);
        render3d_view_set(_v, Render3DView.Bloom, _k == 2 ? 0 : 0.1);
        var _p = r3_picture(_v), _c = render3d_view_to_screen(_v, 2, 0, 0), _ball_c = r3_pixel(_p, _c.x, _c.y), _back = r3_pixel(_p, _c.x, 6), _max = 0;
        r3_save(_v, $"highlight{_k}");
        for (var _y = 0; _y < 200; _y += 4) for (var _x = 0; _x < 400; _x += 4) _max = max(_max, r3_light_at(_p, _x, _y));
        buffer_delete(_p.data);
        if (_k == 0) { _first = [_ball_c, _back]; r3_ok(_back[2] > _back[0] + 20, $"the background is blue: {_back}"); }
        r3_ok(_max > 500, $"{_names[_k]}: the highlight is there: {_max}");
        r3_ok(abs(_ball_c[0] - _first[0][0]) < 16 && abs(_ball_c[1] - _first[0][1]) < 16 && abs(_ball_c[2] - _first[0][2]) < 16, $"{_names[_k]}: the plain ball keeps its colour: {_ball_c}, {_first[0]}");
        r3_ok(abs(_back[0] - _first[1][0]) < 16 && abs(_back[1] - _first[1][1]) < 16 && abs(_back[2] - _first[1][2]) < 16, $"{_names[_k]}: so does the background: {_back}, {_first[1]}");
    }
    render3d_scene_destroy(_s); render3d_view_destroy(_v); render3d_mesh_destroy(_ball); render3d_material_destroy(_gold); render3d_material_destroy(_green);
    if (render3d_get_path() == Render3DPath.Light) return true;
    // the demo's room from near: on a phone's numbers its gold ball once made most of the picture white, at some focus distances
    var _page = new R3Room();
    _page.cam.distance = 4;
    _page.cam.apply(_page.view);
    render3d_view_set(_page.view, Render3DView.Delay, 0);
    render3d_view_set(_page.view, Render3DView.Temporal, 0);
    render3d_view_set(_page.view, Render3DView.FocusBlur, 1.5);
    var _f = render3d_node_get_bounds(_page.fox), _fox = render3d_view_to_screen(_page.view, (_f.x1 + _f.x2) / 2, (_f.y1 + _f.y2) / 2, (_f.z1 + _f.z2) / 2).depth, _at = [_fox, 1.5, 2, 2.5, 3, 3.5, 5];
    for (var _k = 0; _k < array_length(_at); _k++)
    {
        render3d_view_set(_page.view, Render3DView.FocusDistance, _at[_k]);
        render3d_view_set(_page.view, Render3DView.Bloom, 0); var _without = r3_mean(r3_small(_page.view));
        render3d_view_set(_page.view, Render3DView.Bloom, 0.1); var _with = r3_mean(r3_small(_page.view));
        if (_k == 0) r3_save(_page.view, "highlight_room");
        r3_ok(_without > 60 && abs(_with - _without) < 12, $"focus at {_at[_k]} m: bloom does not flood the room: {_without} without, {_with} with");
    }
    _page.clean();
    return true;
}
/// A small picture to look at
function r3_save(_v, _name) { if (os_browser == browser_not_a_browser) surface_save(render3d_view_get_surface(_v), $"gmrender3d_autotest_{render3d_get_path() == Render3DPath.Light ? "light" : "filament"}_{_name}.png"); }
function r3_pixel(_p, _x, _y) { var _o = (floor(_y) * _p.w + floor(_x)) * 4; return [buffer_peek(_p.data, _o, buffer_u8), buffer_peek(_p.data, _o + 1, buffer_u8), buffer_peek(_p.data, _o + 2, buffer_u8), buffer_peek(_p.data, _o + 3, buffer_u8)]; }
function r3_is(_p, _x, _y, _r, _g, _b, _error) { var _c = r3_pixel(_p, _x, _y); return abs(_c[0] - _r) <= _error && abs(_c[1] - _g) <= _error && abs(_c[2] - _b) <= _error; }
function r3_light_at(_p, _x, _y) { var _c = r3_pixel(_p, _x, _y); return _c[0] + _c[1] + _c[2]; }

/// How many of the 5 places of the test picture have the wrong colour
function r3_wrong(_p, _error)
{
    return !r3_is(_p, 40, 40, 230, 30, 30, _error) + !r3_is(_p, 160, 40, 30, 200, 60, _error) + !r3_is(_p, 40, 160, 40, 60, 220, _error) + !r3_is(_p, 160, 160, 240, 220, 40, _error) + !r3_is(_p, 100, 100, 20, 20, 20, _error);
}
/// Colours at known places: four plain squares, and the same as one picture on a square. Then the check itself is checked
/// with broken pictures: upside down, mirrored, black, red and blue changed over
function r3_t_flag(_n)
{
    var _s = render3d_scene_create(), _q = r3_quad_mesh(), _colours = [ #e61e1e, #1ec83c, #283cdc, #f0dc28], _mats = [], _v = render3d_view_create(_s, 200, 200), _nodes = [];
    render3d_view_set(_v, Render3DView.Delay, 0);
    render3d_view_set_quality(_v, Render3DQuality.Low);
    render3d_view_set(_v, Render3DView.ToneCurve, Render3DTone.Linear);
    render3d_scene_set(_s, Render3DSky.Visible, 0);
    render3d_view_set_color(_v, Render3DViewColor.Background, #141414, 1);
    render3d_view_set_camera(_v, 0, 5, 0, 0, 0, 0);
    render3d_view_set_ortho(_v, 2, 0.1, 10);
    for (var _i = 0; _i < 4; _i++)
    {
        _mats[_i] = render3d_material_create(Render3DMaterial.Unlit);
        render3d_material_set_color(_mats[_i], Render3DMaterialColor.Base, _colours[_i]);
        _nodes[_i] = render3d_node_create_mesh(_s, _q, _mats[_i]);
        render3d_node_set_position(_nodes[_i], _i % 2 == 0 ? -0.6 : 0.6, 0, _i < 2 ? 0.6 : -0.6);
        render3d_node_set_scale(_nodes[_i], 0.3, 0.3, 0.3);
    }
    var _p = r3_picture(_v);
    r3_ok(r3_wrong(_p, 6) == 0, $"four squares: {r3_pixel(_p, 40, 40)}, {r3_pixel(_p, 160, 40)}, {r3_pixel(_p, 40, 160)}, {r3_pixel(_p, 160, 160)}, {r3_pixel(_p, 100, 100)}");
    r3_breaks(_p);
    buffer_delete(_p.data);
    // the same as a picture
    var _f = surface_create(200, 200);
    surface_set_target(_f); draw_clear(#141414);
    for (var _i = 0; _i < 4; _i++) { draw_set_colour(_colours[_i]); var _x = _i % 2 == 0 ? 10 : 130, _y = _i < 2 ? 10 : 130; draw_rectangle(_x, _y, _x + 59, _y + 59, false); render3d_node_set(_nodes[_i], Render3DNode.Visible, 0); }
    draw_set_colour(c_white); surface_reset_target();
    if (os_browser == browser_not_a_browser) surface_save(_f, "gmrender3d_autotest_" + (render3d_get_path() == Render3DPath.Light ? "light" : "filament") + "_flag.png");
    var _t = render3d_texture_create_from_surface(_f), _m = render3d_material_create(Render3DMaterial.Unlit);
    render3d_material_set_texture(_m, Render3DPicture.Base, _t);
    var _one = render3d_node_create_mesh(_s, _q, _m);
    _p = r3_picture(_v);
    r3_save(_v, "flag_shown");
    r3_ok(r3_wrong(_p, 6) == 0, $"as a picture: {r3_pixel(_p, 40, 40)}, {r3_pixel(_p, 160, 40)}, {r3_pixel(_p, 40, 160)}, {r3_pixel(_p, 160, 160)}, {r3_pixel(_p, 100, 100)}");
    buffer_delete(_p.data);
    // pictures of other sizes
    var _sizes = [[64, 64], [100, 60], [256, 256], [300, 170], [333, 512], [640, 360], [1000, 1000]];
    for (var _k = 0; _k < array_length(_sizes); _k++)
    {
        var _w = _sizes[_k][0], _h = _sizes[_k][1], _f2 = surface_create(_w, _h);
        surface_set_target(_f2); draw_surface_stretched(_f, 0, 0, _w, _h); surface_reset_target();
        var _t2 = render3d_texture_create_from_surface(_f2);
        render3d_material_set_texture(_m, Render3DPicture.Base, _t2);
        _p = r3_picture(_v);
        r3_ok(r3_wrong(_p, 8) == 0, $"a picture of {_w} x {_h}: {r3_wrong(_p, 8)} of 5 places are wrong");
        buffer_delete(_p.data); surface_free(_f2);
        render3d_material_set_texture(_m, Render3DPicture.Base, _t);
        render3d_texture_destroy(_t2);
    }
    surface_set_target(_f); draw_clear(c_red); surface_reset_target();
    r3_good(render3d_texture_update_from_surface(_t, _f), "update_from_surface");
    _p = r3_picture(_v);
    r3_ok(r3_is(_p, 100, 100, 255, 0, 0, 10), $"the new picture: {r3_pixel(_p, 100, 100)}");
    buffer_delete(_p.data);
    // from behind there is nothing, unless it has two sides
    render3d_node_set_rotation(_one, 0, 0, 180);
    _p = r3_picture(_v); r3_ok(r3_is(_p, 100, 100, 20, 20, 20, 6), $"its back: {r3_pixel(_p, 100, 100)}"); buffer_delete(_p.data);
    render3d_material_set(_m, Render3DMaterialParam.DoubleSided, 1);
    _p = r3_picture(_v); r3_ok(r3_is(_p, 100, 100, 255, 0, 0, 10), $"two sides: {r3_pixel(_p, 100, 100)}"); buffer_delete(_p.data);
    render3d_material_set(_m, Render3DMaterialParam.DoubleSided, 0);
    render3d_node_set_rotation(_one, 0, 0, 0); render3d_node_set_scale(_one, -1, 1, 1);
    _p = r3_picture(_v); r3_ok(r3_is(_p, 100, 100, 255, 0, 0, 10), $"a mirrored scale still shows its front: {r3_pixel(_p, 100, 100)}"); buffer_delete(_p.data);
    // what is in front hides what is behind
    render3d_node_set_scale(_one, 1, 1, 1); render3d_node_set_position(_one, 0, -1, 0);
    for (var _i = 0; _i < 4; _i++) render3d_node_set(_nodes[_i], Render3DNode.Visible, 1);
    _p = r3_picture(_v); r3_ok(r3_is(_p, 40, 40, 230, 30, 30, 6) && r3_is(_p, 160, 40, 30, 200, 60, 6) && r3_is(_p, 100, 100, 255, 0, 0, 10), "in front and behind"); buffer_delete(_p.data);
    surface_free(_f);
    render3d_view_destroy(_v); render3d_scene_destroy(_s); render3d_mesh_destroy(_q); render3d_texture_destroy(_t); render3d_material_destroy(_m);
    for (var _i = 0; _i < 4; _i++) render3d_material_destroy(_mats[_i]);
    return true;
}
function r3_breaks(_p)
{
    var _names = ["upside down", "mirrored", "black", "red and blue changed over", "too bright"];
    for (var _k = 0; _k < 5; _k++)
    {
        var _q = { data: buffer_create(_p.w * _p.h * 4, buffer_fixed, 1), w: _p.w, h: _p.h };
        buffer_fill(_q.data, 0, buffer_u8, 0, _p.w * _p.h * 4);
        var _places = [[40, 40], [160, 40], [40, 160], [160, 160], [100, 100]];
        for (var _i = 0; _i < 5; _i++)
        {
            var _x = _places[_i][0], _y = _places[_i][1], _c = r3_pixel(_p, _k == 1 ? 199 - _x : _x, _k == 0 ? 199 - _y : _y), _o = (_y * _p.w + _x) * 4;
            if (_k == 2) _c = [0, 0, 0, 0];
            if (_k == 3) _c = [_c[2], _c[1], _c[0], 255];
            if (_k == 4) _c = [min(255, _c[0] * 1.3), min(255, _c[1] * 1.3), min(255, _c[2] * 1.3), 255];
            for (var _j = 0; _j < 4; _j++) buffer_poke(_q.data, _o + _j, buffer_u8, _c[_j]);
        }
        r3_ok(r3_wrong(_q, 6) > 0, $"a broken picture ({_names[_k]}) has to be noticed");
        buffer_delete(_q.data);
    }
}

function r3_t_shadow(_n)
{
    var _s = render3d_scene_create(), _ball = render3d_mesh_create_sphere(0.5, 48), _plane = render3d_mesh_create_plane(6, 6, 1, 1, 1), _m = render3d_material_create(Render3DMaterial.Lit), _v = render3d_view_create(_s, 200, 200);
    render3d_material_set_color(_m, Render3DMaterialColor.Base, #c0c0c0);
    render3d_scene_set(_s, Render3DSky.Strength, 0);
    var _b = render3d_node_create_mesh(_s, _ball, _m), _g = render3d_node_create_mesh(_s, _plane, _m), _l = render3d_node_create_light(_s, Render3DLight.Sun);
    render3d_node_set_position(_b, 0, 0, 1);
    render3d_node_set_position(_l, -4, 0, 4); render3d_node_look_at(_l, 0, 0, 0);      // from the left
    render3d_view_set(_v, Render3DView.Delay, 0);
    render3d_view_set_quality(_v, Render3DQuality.Medium);
    render3d_view_set(_v, Render3DView.Bloom, 0); render3d_view_set(_v, Render3DView.Occlusion, 0);
    render3d_view_set_lens(_v, 40, 0.1, 50);
    render3d_view_set_camera(_v, 0, 6, 3, 0, 0, 0.6);
    var _names = ["sun", "spot"];
    for (var _k = 0; _k < 2; _k++)
    {
        if (_k == 1)
        {
            render3d_node_destroy(_l);
            _l = render3d_node_create_light(_s, Render3DLight.Spot);
            render3d_light_set(_l, Render3DLightParam.Strength, 1500); render3d_light_set(_l, Render3DLightParam.Angle, 60);
            render3d_node_set_position(_l, -4, 0, 5); render3d_node_look_at(_l, 0, 0, 0);
        }
        for (var _kind = 0; _kind < 3; _kind++)
        {
            render3d_view_set(_v, Render3DView.ShadowKind, _kind);
            var _p = r3_picture(_v);
            r3_save(_v, $"shadow_{_names[_k]}{_kind}");
            var _a = render3d_view_to_screen(_v, -0.35, 0.2, 1.3), _c = render3d_view_to_screen(_v, 0.3, 0.3, 0.72), _d = render3d_view_to_screen(_v, _k == 0 ? 1 : 0.9, 0, 0), _e = render3d_view_to_screen(_v, -1.2, 0, 0);
            var _lit = r3_light_at(_p, _a.x, _a.y), _dark = r3_light_at(_p, _c.x, _c.y), _shade = r3_light_at(_p, _d.x, _d.y), _floor = r3_light_at(_p, _e.x, _e.y);
            r3_ok(_lit > 250 && _dark < 40, $"{_names[_k]} {_kind}: the ball is lit from the left: {_lit}, {_dark}");
            r3_ok(_floor > 200 && _shade < _floor * 0.25, $"{_names[_k]} {_kind}: its shadow falls to the right: {_shade} of {_floor}");
            // the lit floor in front is even: no stripes
            var _worst = 0;
            for (var _y = 150; _y < 190; _y += 3) for (var _x = 60; _x < 180; _x++) _worst = max(_worst, abs(r3_light_at(_p, _x, _y) * 2 - r3_light_at(_p, _x - 1, _y) - r3_light_at(_p, _x + 1, _y)) / 2);
            r3_ok(_worst < 12, $"{_names[_k]} {_kind}: no stripes on the floor: {_worst}");
            buffer_delete(_p.data);
        }
    }
    render3d_node_set(_b, Render3DNode.CastShadow, 0);
    var _p = r3_picture(_v), _d = render3d_view_to_screen(_v, 0.9, 0, 0);
    r3_save(_v, "shadow_none");
    r3_ok(r3_light_at(_p, _d.x, _d.y) > 200, $"no shadow when it doesn't cast one: {r3_light_at(_p, _d.x, _d.y)}");
    render3d_node_destroy(_l); buffer_delete(_p.data);
    _p = r3_picture(_v);
    r3_ok(r3_light_at(_p, _d.x, _d.y) < 8, $"without any light it is dark: {r3_pixel(_p, _d.x, _d.y)}, {r3_pixel(_p, 3, 3)}");
    buffer_delete(_p.data);
    render3d_view_destroy(_v); render3d_scene_destroy(_s); render3d_mesh_destroy(_ball); render3d_mesh_destroy(_plane); render3d_material_destroy(_m);
    return true;
}

/// A scene where nothing moves: every frame has to be the same, with each quality and tone curve, at two sizes
/// (on a Mac every 4th frame was scrambled with one of them)
// 64 pixels, each with a colour of its own: none may be lost, moved or swapped on its way to the graphics card
function r3_t_texels(_n)
{
    var _s = render3d_scene_create(), _v = render3d_view_create(_s, 80, 80), _b = buffer_create(256, buffer_fixed, 1), _t = [], _m = render3d_material_create(Render3DMaterial.Unlit);
    static colour = function(_x, _y, _k) { return [30 + _x * 28, 30 + _y * 28, _k == 0 ? 60 + (_x + _y) % 2 * 120 : 200 - (_x + _y) % 2 * 120]; };
    // two pictures one after the other: the second must not change the first
    for (var _k = 0; _k < 2; _k++)
    {
        for (var _y = 0; _y < 8; _y++) for (var _x = 0; _x < 8; _x++)
        {
            var _c = colour(_x, _y, _k), _o = (_y * 8 + _x) * 4;
            buffer_poke(_b, _o, buffer_u8, _c[0]); buffer_poke(_b, _o + 1, buffer_u8, _c[1]); buffer_poke(_b, _o + 2, buffer_u8, _c[2]); buffer_poke(_b, _o + 3, buffer_u8, 255);
        }
        _t[_k] = render3d_texture_create(_b, 0, 8, 8);
        render3d_texture_set_sampling(_t[_k], false, false);
    }
    buffer_delete(_b);
    render3d_material_set_texture(_m, Render3DPicture.Base, _t[0]);
    render3d_node_create_mesh(_s, r3_quad_mesh(), _m);
    render3d_scene_set(_s, Render3DSky.Visible, 0);
    render3d_view_set_quality(_v, Render3DQuality.Low);
    render3d_view_set(_v, Render3DView.SmoothEdges, 0);
    render3d_view_set(_v, Render3DView.Delay, 0);
    render3d_view_set(_v, Render3DView.ToneCurve, Render3DTone.Linear);
    render3d_view_set_camera(_v, 0, 5, 0, 0, 0, 0);
    render3d_view_set_ortho(_v, 2, 0.1, 10);
    for (var _k = 0; _k < 4; _k++)
    {
        render3d_material_set_texture(_m, Render3DPicture.Base, _t[_k % 2]);
        var _p = r3_picture(_v), _wrong = 0, _first = "";
        for (var _y = 0; _y < 8; _y++) for (var _x = 0; _x < 8; _x++)
        {
            var _c = colour(_x, _y, _k % 2), _q = r3_pixel(_p, _x * 10 + 5, _y * 10 + 5);
            if (abs(_q[0] - _c[0]) > 14 || abs(_q[1] - _c[1]) > 14 || abs(_q[2] - _c[2]) > 14) { _wrong++; if (_first == "") _first = $"{_x}, {_y}: {_q}, expected {_c}"; }
        }
        buffer_delete(_p.data);
        r3_ok(_wrong == 0, $"picture {_k}: {_wrong} of 64 pixels are wrong. {_first}");
    }
    render3d_scene_destroy(_s);
    render3d_view_destroy(_v);
    render3d_material_destroy(_m);
    render3d_texture_destroy(_t[0]); render3d_texture_destroy(_t[1]);
    return true;
}

function r3_t_same(_n)
{
    var _s = render3d_scene_create(), _q = r3_quad_mesh(), _v = render3d_view_create(_s, 200, 200), _f = surface_create(64, 64);
    var _colours = [ #e61e1e, #1ec83c, #283cdc, #f0dc28];
    surface_set_target(_f); draw_clear(#141414);
    for (var _i = 0; _i < 4; _i++) { draw_set_colour(_colours[_i]); var _x = _i % 2 * 32 + 4, _y = _i div 2 * 32 + 4; draw_rectangle(_x, _y, _x + 23, _y + 23, false); }
    draw_set_colour(c_white); surface_reset_target();
    var _t = render3d_texture_create_from_surface(_f), _m = render3d_material_create(Render3DMaterial.Unlit);
    surface_free(_f);
    render3d_material_set_texture(_m, Render3DPicture.Base, _t);
    render3d_node_create_mesh(_s, _q, _m);
    render3d_scene_set(_s, Render3DSky.Visible, 0);
    render3d_view_set(_v, Render3DView.Delay, 0);
    render3d_view_set_color(_v, Render3DViewColor.Background, #141414, 1);
    render3d_view_set_camera(_v, 0, 5, 0, 0, 0, 0);
    render3d_view_set_ortho(_v, 2, 0.1, 10);
    var _slow = __render3d_browser();
    for (var _size = 0; _size < (_slow ? 1 : 2); _size++) for (var _quality = 0; _quality < 4; _quality++) for (var _tone = 0; _tone < 5; _tone += _slow ? 4 : 1)
    {
        render3d_view_set_size(_v, _size == 0 ? 200 : 320, _size == 0 ? 200 : 180);
        render3d_view_set_quality(_v, _quality);
        render3d_view_set(_v, Render3DView.Temporal, 0);
        render3d_view_set(_v, Render3DView.ToneCurve, _tone);
        render3d_view_render(_v);
        var _first = r3_picture(_v), _w = _first.w, _h = _first.h, _bad = 0;
        for (var _k = 0; _k < 6; _k++)
        {
            render3d_view_render(_v);
            var _b = buffer_create(_w * _h * 4, buffer_fixed, 1);
            buffer_get_surface(_b, render3d_view_get_surface(_v), 0);
            for (var _i = 0; _i < _w * _h * 4; _i += 148) if (abs(buffer_peek(_b, _i, buffer_u8) - buffer_peek(_first.data, _i, buffer_u8)) > 12) { _bad++; break; }
            buffer_delete(_b);
        }
        buffer_delete(_first.data);
        r3_ok(_bad == 0, $"{_w} x {_h}, quality {_quality}, tone {_tone}: {_bad} of 6 frames differ");
    }
    render3d_view_destroy(_v); render3d_scene_destroy(_s); render3d_mesh_destroy(_q); render3d_material_destroy(_m); render3d_texture_destroy(_t);
    return true;
}

/// Every setting of a view changes the picture, and putting it back gives the first picture again
function r3_t_settings(_n)
{
    var _page = new R3Room(), _v = _page.view, _k;
    render3d_node_set(_page.fox, Render3DNode.Visible, 0);
    render3d_view_set_size(_v, 320, 180);
    render3d_view_set(_v, Render3DView.Delay, 0);
    render3d_view_set(_v, Render3DView.Temporal, 0); render3d_view_set(_v, Render3DView.FocusDistance, 3);
    _page.cam.apply(_v);
    var _first = r3_small(_v), _light = render3d_get_path() == Render3DPath.Light;
    var _bright = 0;
    for (var _i = 0; _i < array_length(_first); _i++) _bright += _first[_i];
    _bright /= array_length(_first);
    r3_ok(_bright > 70 && _bright < 220, $"the room's brightness: {_bright}");
    // both paths look alike
    if (!variable_global_exists("r3_room_look")) global.r3_room_look = {};
    global.r3_room_look[$ _light ? "light" : "filament"] = _first;
    if (_light && global.r3_room_look[$ "filament"] != undefined) { var _d = r3_difference(_first, global.r3_room_look.filament); r3_ok(_d < 16, $"both paths look alike: {_d} of 255"); global.r3_run.log($"  the two paths differ by {_d} of 255"); }
    var _set = [["Exposure", Render3DView.Exposure, 1], ["ToneCurve Aces", Render3DView.ToneCurve, 1], ["ToneCurve Filmic", Render3DView.ToneCurve, 2], ["ToneCurve Agx", Render3DView.ToneCurve, 3], ["ToneCurve Linear", Render3DView.ToneCurve, 4],
        ["Contrast", Render3DView.Contrast, 1.5], ["Saturation", Render3DView.Saturation, 0], ["Temperature", Render3DView.Temperature, 0.6], ["Scale", Render3DView.Scale, 0.25], ["Shadows", Render3DView.Shadows, 0],
        ["Bloom", Render3DView.Bloom, 0.6], ["Occlusion", Render3DView.Occlusion, 3], ["FogDensity", Render3DView.FogDensity, 0.2], ["FocusBlur", Render3DView.FocusBlur, 3],
        ["Vignette", Render3DView.Vignette, 1], ["Grain", Render3DView.Grain, 1], ["Blur", Render3DView.Blur, 0.6], ["Outline", Render3DView.Outline, 3]];
    for (_k = 0; _k < array_length(_set); _k++)
    {
        var _was = render3d_view_get(_v, _set[_k][1]);
        r3_good(render3d_view_set(_v, _set[_k][1], _set[_k][2]), _set[_k][0]);
        var _now = r3_small(_v), _d = r3_difference(_now, _first), _key = (_light ? "light " : "filament ") + _set[_k][0];
        global.r3_room_look[$ _key] = _now;
        if (_light && global.r3_room_look[$ "filament " + _set[_k][0]] != undefined)
        {
            var _o = global.r3_room_look[$ "filament " + _set[_k][0]], _apart = r3_difference(_now, _o);
            r3_ok(_apart < 22, $"{_set[_k][0]} looks alike on both paths: {_apart} of 255");
            global.r3_run.log($"  {_set[_k][0]}: {_apart} apart, {r3_mean(_now)} and {r3_mean(_o)} bright");
        }
        r3_ok(_d > 0.4, $"{_set[_k][0]} changes the picture: {_d}");
        render3d_view_set(_v, _set[_k][1], _was);
    }
    var _dark = [0, 0];
    for (_k = 0; _k < 2; _k++) { render3d_view_set(_v, Render3DView.Exposure, -3 - _k * 2); _dark[_k] = r3_mean(r3_small(_v)); }
    render3d_view_set(_v, Render3DView.Exposure, 0);
    r3_ok(_dark[1] < _dark[0] * 0.6, $"exposure has no lower end: {_dark}");
    var _d = r3_difference(r3_small(_v), _first);
    r3_ok(_d < 1.5, $"everything put back: {_d}");
    for (_k = 0; _k < 4; _k++) { r3_good(render3d_view_set_quality(_v, _k), $"quality {_k}"); r3_good(render3d_view_render(_v), $"quality {_k}"); }
    for (_k = 1; _k < 3; _k++) { render3d_view_set(_v, Render3DView.Samples, _k * 2); r3_good(render3d_view_render(_v), $"samples {_k * 2}"); }
    render3d_view_set(_v, Render3DView.Temporal, 1); render3d_view_set(_v, Render3DView.Reflections, 1);
    repeat (4) r3_good(render3d_view_render(_v), "temporal and reflections");
    _page.clean();
    return true;
}
/// A picture as 32 x 18 brightnesses of each colour
function r3_small(_v)
{
    var _p = r3_picture(_v), _a = array_create(32 * 18 * 3, 0), _sx = _p.w div 32, _sy = _p.h div 18;
    for (var _y = 0; _y < 18; _y++) for (var _x = 0; _x < 32; _x++)
    {
        var _r = 0, _g = 0, _b = 0;
        for (var _j = 0; _j < _sy; _j += 2) for (var _i = 0; _i < _sx; _i += 2) { var _o = ((_y * _sy + _j) * _p.w + _x * _sx + _i) * 4; _r += buffer_peek(_p.data, _o, buffer_u8); _g += buffer_peek(_p.data, _o + 1, buffer_u8); _b += buffer_peek(_p.data, _o + 2, buffer_u8); }
        var _c = ceil(_sx / 2) * ceil(_sy / 2), _q = (_y * 32 + _x) * 3;
        _a[_q] = _r / _c; _a[_q + 1] = _g / _c; _a[_q + 2] = _b / _c;
    }
    buffer_delete(_p.data);
    return _a;
}
function r3_mean(_a) { var _d = 0, _n = array_length(_a); for (var _i = 0; _i < _n; _i++) _d += _a[_i]; return _d / _n; }
function r3_difference(_a, _b) { var _d = 0, _n = array_length(_a); for (var _i = 0; _i < _n; _i++) _d += abs(_a[_i] - _b[_i]); return _d / _n; }

function r3_t_clear(_n)
{
    var _s = render3d_scene_create(), _m = render3d_mesh_create_sphere(1, 32), _a = render3d_node_create_mesh(_s, _m, 0), _v = render3d_view_create(_s, 100, 100);
    render3d_scene_set(_s, Render3DSky.Visible, 0);
    r3_good(render3d_view_set_color(_v, Render3DViewColor.Background, c_black, 0), "background");
    render3d_view_set(_v, Render3DView.Delay, 0);
    render3d_view_set_camera(_v, 0, 5, 0, 0, 0, 0);
    var _p = r3_picture(_v);
    r3_ok(r3_pixel(_p, 3, 3)[3] == 0 && r3_pixel(_p, 50, 50)[3] == 255, $"alpha: {r3_pixel(_p, 3, 3)}, {r3_pixel(_p, 50, 50)}");
    buffer_delete(_p.data);
    // over a green surface
    var _f = surface_create(100, 100);
    surface_set_target(_f); draw_clear(c_lime); r3_good(render3d_view_draw(_v, 0, 0), "view_draw"); r3_good(render3d_view_draw_again(_v, 0, 0, 10, 10, 0.5), "draw_again"); surface_reset_target();
    var _c = surface_getpixel(_f, 97, 97);
    r3_ok(_c == c_lime, $"green beside it: {_c}");
    surface_free(_f);
    render3d_view_destroy(_v); render3d_scene_destroy(_s); render3d_mesh_destroy(_m);
    return true;
}

/// Views that change size after some frames: no call may take long (on Windows one once took 30 s), and the next picture has the new size
/// and the right colours. A new Scale and a see-through background make new pictures inside as well
function r3_t_resize(_n)
{
    var _s = render3d_scene_create(), _q = r3_quad_mesh(), _v = render3d_view_create(_s, 200, 200), _colours = [ #e61e1e, #1ec83c, #283cdc, #f0dc28], _mats = [];
    for (var _i = 0; _i < 4; _i++)
    {
        _mats[_i] = render3d_material_create(Render3DMaterial.Unlit);
        render3d_material_set_color(_mats[_i], Render3DMaterialColor.Base, _colours[_i]);
        var _o = render3d_node_create_mesh(_s, _q, _mats[_i]);
        render3d_node_set_position(_o, _i % 2 - 0.5, 0, 0.5 - _i div 2);
        render3d_node_set_scale(_o, 0.4, 0.4, 0.4);
    }
    render3d_scene_set(_s, Render3DSky.Visible, 0);
    render3d_view_set_quality(_v, Render3DQuality.Low);
    render3d_view_set(_v, Render3DView.ToneCurve, Render3DTone.Linear);
    render3d_view_set_color(_v, Render3DViewColor.Background, #141414, 1);
    render3d_view_set_camera(_v, 0, 5, 0, 0, 0, 0);
    render3d_view_set_ortho(_v, 2, 0.1, 10);
    repeat (4) render3d_view_render(_v);   // the shaders are ready after this
    var _longest = 0, _longest_at = "";
    // what, width, height, Scale, the background's alpha, frames
    var _steps = [["first", 200, 200, 1, 1, 6], ["wider", 320, 180, 1, 1, 6], ["the same size", 320, 180, 1, 1, 4], ["smaller", 100, 60, 1, 1, 1], ["again at once", 260, 300, 1, 1, 1], ["and again", 200, 200, 1, 1, 2], ["and after 2 frames", 64, 64, 1, 1, 3],
        ["big", 480, 270, 1, 1, 5], ["half the Scale", 480, 270, 0.5, 1, 5], ["the whole Scale", 480, 270, 1, 1, 5], ["see-through", 480, 270, 1, 0, 5], ["not see-through", 200, 200, 1, 1, 5]];
    for (var _delay = 1; _delay >= 0; _delay--)
    {
        render3d_view_set(_v, Render3DView.Delay, _delay);
        for (var _i = 0; _i < array_length(_steps); _i++)
        {
            var _e = _steps[_i], _w = _e[1], _h = _e[2], _slowest = 0, _error = 0, _what = $"{_e[0]}, Delay {_delay}";
            // two sizes in a row: only the second one is ever drawn
            if (_i % 2 == 1) { var _t0 = get_timer(); render3d_view_set_size(_v, 333, 77); _slowest = get_timer() - _t0; }
            var _t1 = get_timer();
            render3d_view_set_size(_v, _w, _h);
            render3d_view_set(_v, Render3DView.Scale, _e[3]);
            render3d_view_set_color(_v, Render3DViewColor.Background, #141414, _e[4]);
            _slowest = max(_slowest, get_timer() - _t1);
            repeat (_e[5])
            {
                _t1 = get_timer();
                var _r = render3d_view_render(_v);
                _slowest = max(_slowest, get_timer() - _t1);
                if (_r != Render3DError.Ok) _error = _r;
            }
            r3_ok(_error == 0, $"{_what}: error {_error}");
            if (_slowest > _longest) { _longest = _slowest; _longest_at = _what; }
            if (!r3_ok(_slowest < 2000000, $"{_what}: one call took {_slowest div 1000} ms")) { _delay = -1; break; }   // all of them would take minutes
            var _f = render3d_view_get_surface(_v);
            r3_ok(_f != -1 && surface_get_width(_f) == _w && surface_get_height(_f) == _h, $"{_what}: the picture's size");
            if (_f == -1) continue;
            var _p = { data: buffer_create(_w * _h * 4, buffer_fixed, 1), w: _w, h: _h }, _x = _w / 2, _y = _h / 2, _k = _h / 4;
            buffer_get_surface(_p.data, _f, 0);
            r3_ok(r3_is(_p, _x - _k, _y - _k, 230, 30, 30, 14) && r3_is(_p, _x + _k, _y - _k, 30, 200, 60, 14) && r3_is(_p, _x - _k, _y + _k, 40, 60, 220, 14) && r3_is(_p, _x + _k, _y + _k, 240, 220, 40, 14),
                $"{_what}: the colours: {r3_pixel(_p, _x - _k, _y - _k)}, {r3_pixel(_p, _x + _k, _y - _k)}, {r3_pixel(_p, _x - _k, _y + _k)}, {r3_pixel(_p, _x + _k, _y + _k)}");
            r3_ok(_e[4] == 0 ? r3_pixel(_p, _x, _y)[3] == 0 : r3_is(_p, _x, _y, 20, 20, 20, 14), $"{_what}: the background: {r3_pixel(_p, _x, _y)}");
            buffer_delete(_p.data);
        }
    }
    global.r3_run.log($"  the slowest call: {_longest div 1000} ms ({_longest_at})");
    // a plain background follows its colour
    render3d_view_set_size(_v, 200, 200);
    render3d_view_set_color(_v, Render3DViewColor.Background, #1ec83c, 1);
    var _g = r3_picture(_v);
    r3_ok(r3_is(_g, 100, 100, 30, 200, 60, 14) && r3_is(_g, 50, 50, 230, 30, 30, 14), $"another background: {r3_pixel(_g, 100, 100)}, {r3_pixel(_g, 50, 50)}");
    buffer_delete(_g.data);
    // drawn, but never shown: that may not stop the game either
    if (render3d_get_path() == Render3DPath.Filament)
    {
        var _t2 = get_timer();
        render3d_view_set_size(_v, 128, 128);
        repeat (12) __render3d_view_render(_v);
        r3_ok(get_timer() - _t2 < 2000000, $"12 frames that nobody shows: {(get_timer() - _t2) div 1000} ms");
        r3_good(render3d_view_render(_v), "and then one that is shown");
    }
    render3d_view_destroy(_v); render3d_scene_destroy(_s); render3d_mesh_destroy(_q);
    for (var _i = 0; _i < 4; _i++) render3d_material_destroy(_mats[_i]);
    return true;
}

/// The window goes to full screen and back, twice, and the view takes the window's size each time. A ball in the middle has to stay round
/// in the picture of the window, and the window has to have the shape of that picture: GameMaker may show it stretched
function r3_t_full(_n)
{
    static t = undefined;
    if (os_browser != browser_not_a_browser || (os_type != os_windows && os_type != os_macosx && os_type != os_linux)) return true;
    if (_n == 1)
    {
        // without this GameMaker on Windows only takes the frame away when the window is not in front, and squashes the picture
        window_enable_borderless_fullscreen(true);
        t = { s: render3d_scene_create(), m: render3d_mesh_create_sphere(0.5, 64), a: render3d_material_create(Render3DMaterial.Unlit), v: undefined,
            k: 0, now: 0, since: get_timer(), size: "", still: 0, w0: window_get_width(), h0: window_get_height() };
        render3d_material_set_color(t.a, Render3DMaterialColor.Base, #ff2090);
        render3d_node_create_mesh(t.s, t.m, t.a);
        render3d_scene_set(t.s, Render3DSky.Visible, 0);
        t.v = render3d_view_create(t.s, 320, 180);
        render3d_view_set(t.v, Render3DView.ToneCurve, Render3DTone.Linear);
        render3d_view_set_color(t.v, Render3DViewColor.Background, #101820, 1);
        render3d_view_set_camera(t.v, 0, 5, 0, 0, 0, 0);
        render3d_view_set_ortho(t.v, 2, 0.1, 10);
        render3d_view_render(t.v);
        display_set_gui_maximise(1, 1, 0, 0);
        global.r3_run.screen = function() { var _t = global.r3_full; if (_t.v != undefined) render3d_view_draw_again(_t.v, 0, 0, display_get_gui_width(), display_get_gui_height()); };
        global.r3_full = t;
        return false;
    }
    var _names = ["a window", "full screen", "a window again", "full screen again", "a window at last"];
    var _full = t.k % 2 == 1, _what = _names[t.k], _wait = os_type == os_windows ? 700000 : 2500000;
    if (t.k == 0) _wait = 300000;
    var _size = $"{window_get_width()}x{window_get_height()}";
    switch (t.now)
    {
        case 0:   // the switch; macOS takes its time to show it
            if (_size != t.size) { t.size = _size; t.still = 0; }
            if (++t.still < 15 || get_timer() - t.since < _wait) { render3d_view_render(t.v); return false; }
            r3_ok(bool(window_get_fullscreen()) == _full, $"{_what}: window_get_fullscreen says {window_get_fullscreen()}");
            if (_full) r3_ok(os_type == os_macosx ? window_get_width() > t.w0 && window_get_height() > t.h0 : window_get_width() == display_get_width() && window_get_height() == display_get_height(), $"{_what}: the window is {_size}, the screen {display_get_width()}x{display_get_height()}");
            else r3_ok(abs(window_get_width() - t.w0) < 3 && abs(window_get_height() - t.h0) < 3, $"{_what}: the window is {_size}, it was {t.w0}x{t.h0}");
            var _t = get_timer();
            r3_good(render3d_view_set_size(t.v, display_get_gui_width(), display_get_gui_height()), $"{_what}: a view of {display_get_gui_width()}x{display_get_gui_height()}");
            render3d_view_render(t.v);
            r3_ok(get_timer() - _t < 4000000, $"{_what}: a new size and its first picture took {(get_timer() - _t) div 1000} ms");
            t.now = 1; t.still = 0;
            return false;
        case 1:
            render3d_view_render(t.v);
            if (++t.still == 4) global.r3_run.demo.shot = "window";
            if (t.still < 7) return false;
            break;
    }
    var _file = game_save_id + "gmrender3d_autotest_window.png", _p = sprite_add(_file, 1, false, false, 0, 0);
    if (r3_ok(_p != -1, $"{_what}: the picture of the window"))
    {
        var _w = sprite_get_width(_p), _h = sprite_get_height(_p), _f = surface_create(_w, _h), _q = { data: buffer_create(_w * _h * 4, buffer_fixed, 1), w: _w, h: _h };
        surface_set_target(_f); draw_clear(c_black); draw_sprite(_p, 0, 0, 0); surface_reset_target();
        buffer_get_surface(_q.data, _f, 0);
        surface_free(_f); sprite_delete(_p);
        // along the middle row, the middle column and both slanting lines
        var _cx = _w div 2, _cy = _h div 2, _l = [], _ways_x = [1, -1, 0, 0, 1, -1, 1, -1], _ways_y = [0, 0, 1, -1, 1, -1, -1, 1];
        for (var _i = 0; _i < 8; _i++)
        {
            var _dx = _ways_x[_i], _dy = _ways_y[_i], _far = 0;
            while (_far < min(_cx, _cy) - 1 && r3_is(_q, _cx + _dx * _far, _cy + _dy * _far, 255, 32, 144, 40)) _far++;
            _l[_i] = _far * (_i < 4 ? 1 : sqrt(2));
        }
        var _most = 0, _least = infinity, _text = "";
        for (var _i = 0; _i < 8; _i++) { _most = max(_most, _l[_i]); _least = min(_least, _l[_i]); _text += $" {round(_l[_i])}"; }
        r3_ok(_most - _least <= max(3, _h * 0.006), $"{_what}: the ball is not round, from its middle:{_text}");
        // on a screen that is not 16:9 the file can lack strips at its edges, at the same scale: so measured against the window
        var _scale = _w / window_get_width(), _r = window_get_height() * _scale / 4;
        r3_ok(abs(_most - _r) < max(3, _r * 0.032), $"{_what}: the ball's radius is {_most}, not {_r}");
        r3_ok(r3_is(_q, 4, 4, 16, 24, 32, 12) && r3_is(_q, _w - 5, _h - 5, 16, 24, 32, 12), $"{_what}: the picture fills the window: {r3_pixel(_q, 4, 4)}, {r3_pixel(_q, _w - 5, _h - 5)}");
        r3_ok(_h <= window_get_height() * _scale + 2 && (os_type == os_linux || _h >= window_get_height() * _scale - 2), $"{_what}: a picture of {_w}x{_h} in a window of {_size}");
        global.r3_run.log($"  {_what}: window {_size}, picture {_w}x{_h}, the ball from its middle:{_text}");
        buffer_delete(_q.data);
    }
    file_delete(_file);
    t.k++; t.now = 0; t.still = 0; t.since = get_timer();
    if (t.k < 5) { window_set_fullscreen(t.k % 2 == 1); return false; }
    global.r3_run.screen = undefined;
    render3d_view_destroy(t.v); render3d_scene_destroy(t.s); render3d_mesh_destroy(t.m); render3d_material_destroy(t.a);
    t = undefined; global.r3_full = undefined;
    display_set_gui_size(R3_W, R3_H);
    return true;
}

/// A quad of GameMaker's own at the same place as one of the scene
function r3_t_own(_n)
{
    var _s = render3d_scene_create(), _v = render3d_view_create(_s, 200, 200);
    render3d_view_set(_v, Render3DView.Delay, 0);
    render3d_view_set_camera(_v, 2, 5, 1.5, 0, 0, 0);
    r3_good(render3d_view_render(_v), "render");
    vertex_format_begin(); vertex_format_add_position_3d(); vertex_format_add_colour(); vertex_format_add_texcoord();
    var _f = vertex_format_end(), _b = vertex_create_buffer(), _c = [[-0.2, 1.2], [0.2, 1.2], [0.2, 0.8], [-0.2, 1.2], [0.2, 0.8], [-0.2, 0.8]];
    vertex_begin(_b, _f);
    for (var _i = 0; _i < 6; _i++) { vertex_position_3d(_b, _c[_i][0] + 0.5, 0, _c[_i][1]); vertex_colour(_b, c_red, 1); vertex_texcoord(_b, 0, 0); }
    vertex_end(_b);
    surface_set_target(render3d_view_get_surface(_v));
    r3_good(render3d_view_begin(_v), "view_begin");
    gpu_set_cullmode(cull_noculling);
    vertex_submit(_b, pr_trianglelist, -1);
    render3d_view_end();
    surface_reset_target();
    var _p = render3d_view_to_screen(_v, 0.5, 0, 1), _x = surface_getpixel(render3d_view_get_surface(_v), _p.x, _p.y), _y = surface_getpixel(render3d_view_get_surface(_v), _p.x, 199 - _p.y);
    r3_ok(_x == c_red && _y != c_red, $"my quad is where the scene says: {_x}, {_y}");
    vertex_delete_buffer(_b); vertex_format_delete(_f);
    render3d_view_destroy(_v); render3d_scene_destroy(_s);
    return true;
}

function r3_t_many(_n)
{
    // nothing is left over: make and destroy a scene 30 times
    var _before = render3d_get_stat(Render3DStat.Nodes);
    var _m = render3d_model_load_file("models/lantern.glb");
    repeat (30)
    {
        var _s = render3d_scene_create(), _v = render3d_view_create(_s, 64, 64);
        repeat (5) render3d_node_create_model(_s, _m);
        render3d_view_render(_v);
        render3d_view_destroy(_v); render3d_scene_destroy(_s);
    }
    render3d_model_destroy(_m);
    r3_near(render3d_get_stat(Render3DStat.Nodes), _before, 0, "nodes left over");
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
/// Measures the speed instead of testing: GMRENDER3D_SPEED=1. Both paths take turns, in two rounds, so that heat does not favour one.
/// The same picture is made 1, 2, 4... times in each frame until the screen's own 60 fps no longer hide what one costs.
/// GMRENDER3D_SPEED=2 measures only render3d_prepare and the first picture after it
function R3Speed(_demo) constructor
{
    global.r3_run = self;
    demo = _demo; buttons = false; lines = []; plan = []; at = 0; times = 1; since = 0; drawn = -1; ended = false;
    static log = function(_line) { array_push(lines, _line); show_debug_message("R3: " + _line); };
    static write = function(_end)
    {
        var _f = file_text_open_write("gmrender3d_speed_log.txt");
        for (var _i = 0; _i < array_length(lines); _i++) file_text_write_string(_f, lines[_i] + "\n");
        file_text_write_string(_f, _end);
        file_text_close(_f);
    };
    static draw = function() {};
    static add = function(_round, _light, _what, _quality, _count = 0, _extra = []) { array_push(plan, { round: _round, light: _light, what: _what, quality: _quality, count: _count, extra: _extra }); };
    only_first = environment_get_variable("GMRENDER3D_SPEED") == "2";
    for (var _r = 1; _r < 3; _r++) for (var _q = 0; _q < 4; _q++) { add(_r, _r == 2, "room", _q); add(_r, _r == 1, "room", _q); }
    for (var _i = 0; _i < 2; _i++) for (var _c = 1000; _c < 10000; _c *= 4) add(1, _i == 1, "many", 1, _c);
    // what makes Ultra slower than High
    add(1, false, "room + 4 samples", 2, 0, [[Render3DView.Samples, 4]]);
    add(1, false, "room + reflections", 2, 0, [[Render3DView.Reflections, 1]]);
    add(1, false, "room + best dark corners", 2, 0, [[Render3DView.OcclusionQuality, 3]]);
    add(1, false, "room + focus blur", 2, 0, [[Render3DView.FocusBlur, 1]]);
    static make = function(_p)
    {
        var _path = _p.light ? Render3DPath.Light : Render3DPath.Filament;
        if (at == 0 || render3d_get_path() != _path) demo.start(_path);
        var _t = get_timer();
        if (_p.count == 0) demo.open(function() { return new R3Room(); });
        else { demo.open(function() { return new R3Many(); }); demo.page.set_count(_p.count); }
        render3d_view_set_quality(demo.page.view, _p.quality);
        for (var _i = 0; _i < array_length(_p.extra); _i++) render3d_view_set(demo.page.view, _p.extra[_i][0], _p.extra[_i][1]);
        return (get_timer() - _t) div 1000;
    };
    static step = function()
    {
        if (ended) return;
        var _now = get_timer();
        if (only_first)
        {
            if (at == 0) { log($"load {make(plan[0])} ms"); prepared = false; at = 1; since = get_timer(); render3d_prepare(function() { global.r3_run.prepared = true; }); }
            else if (prepared)
            {
                log($"render3d_prepare: {(_now - since) div 1000} ms");
                render3d_view_render(demo.page.view);
                log($"first picture after it: {(get_timer() - _now) div 1000} ms");
                write("RESULT=PASS\n"); ended = true; game_end();
            }
            return;
        }
        if (at >= array_length(plan)) { ended = true; write("RESULT=PASS\n"); game_end(); return; }
        var _p = plan[at];
        if (since == 0)
        {
            if (times == 1)
            {
                var _load = make(_p), _t = get_timer();
                render3d_view_render(demo.page.view);
                name = $"{_p.light ? "light" : "filament"} {_p.what}{_p.count > 0 ? " " + string(_p.count) : ""}, {["Low", "Medium", "High", "Ultra"][_p.quality]}, round {_p.round}";
                text = $"{name}: load {_load} ms, first picture {(get_timer() - _t) div 1000} ms";
            }
            since = get_timer(); drawn = -1;
            return;
        }
        repeat (times - 1) render3d_view_render(demo.page.view);
        if (drawn < 0) { if (_now - since > (times == 1 ? 2500000 : 700000)) { drawn = 0; since = _now; } return; }
        drawn++;
        if (_now - since < 4000000) return;
        var _ms = (_now - since) / drawn / 1000;
        if (times == 1) text += $", {string_format(1000 / _ms, 1, 1)} fps";
        since = 0;
        if (_ms < 22 && times < 32) { times *= 2; return; }
        log($"{text}, {string_format(_ms / times, 1, 1)} ms a picture ({times} in a frame)");
        write(""); times = 1; at++;
    };
    log($"{render3d_get_version()}, pictures of {R3_W} x {R3_H}, screen {display_get_width()} x {display_get_height()} at {display_get_frequency()}");
}
