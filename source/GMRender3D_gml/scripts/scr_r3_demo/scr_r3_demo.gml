// The demo's pages. Everything here works the same on both paths.
#macro R3_W 1280
#macro R3_H 720
#macro R3_AUTOTEST false   // the test scripts turn it on where a game gets no environment variables

function r3_text(_x, _y, _t, _colour = c_white, _size = 1, _align = fa_left)
{
    draw_set_halign(_align); draw_set_valign(fa_middle);
    draw_set_colour(c_black); draw_text_transformed(_x + 1, _y + 1, _t, _size, _size, 0);
    draw_set_colour(_colour); draw_text_transformed(_x, _y, _t, _size, _size, 0);
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white);
}
function r3_button(_x, _y, _w, _h, _label, _on = false, _possible = true)
{
    var _over = _possible && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
    if (_over) global.r3_on_button = true;
    draw_set_alpha(_possible ? 0.88 : 0.4);
    draw_set_colour(_on ? #2f7d8f : (_over ? #465060 : #2a313b));
    draw_roundrect(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
    r3_text(_x + _w / 2, _y + _h / 2, _label, _possible ? c_white : c_gray, 1, fa_center);
    return _over && mouse_check_button_pressed(mb_left);
}

/// A camera that turns round a place: drag, the wheel, two fingers
function R3Orbit(_x, _y, _z, _distance, _angle, _height) constructor
{
    x = _x; y = _y; z = _z; distance = _distance; angle = _angle; height = _height;
    mx = 0; my = 0; moved = 0; held = false; tapped = false; pinch = 0;
    static step = function()
    {
        tapped = false;
        var _x = device_mouse_x_to_gui(0), _y = device_mouse_y_to_gui(0), _two = device_mouse_check_button(1, mb_left);
        if (mouse_check_button_pressed(mb_left)) { held = !global.r3_on_button; moved = 0; mx = _x; my = _y; }
        if (held && mouse_check_button(mb_left) && !_two)
        {
            angle -= (_x - mx) * 0.3;
            height = clamp(height + (_y - my) * 0.25, -5, 85);
            moved += abs(_x - mx) + abs(_y - my);
        }
        if (mouse_check_button_released(mb_left)) { tapped = held && moved < 12; held = false; }
        if (_two)
        {
            var _d = point_distance(_x, _y, device_mouse_x_to_gui(1), device_mouse_y_to_gui(1));
            if (pinch > 0) distance *= pinch / max(_d, 1);
            pinch = _d; moved = 100;
        }
        else pinch = 0;
        if (mouse_wheel_up()) distance *= 0.9;
        if (mouse_wheel_down()) distance *= 1.1;
        distance = clamp(distance, 1.2, 40);
        mx = _x; my = _y;
        global.r3_on_button = false;
    };
    static apply = function(_view)
    {
        var _c = dcos(height) * distance;
        render3d_view_set_camera(_view, x + dsin(angle) * _c, y + dcos(angle) * _c, z + dsin(height) * distance, x, y, z);
    };
}
global.r3_on_button = false;

// ---------------------------------------------------------------------------------------------------------------------
/// A room with a fox: tap the floor and it walks there
function R3Room() constructor
{
    scene = render3d_scene_create();
    models = [];
    static put = function(_file, _x, _y, _z, _turn, _size)
    {
        var _m = render3d_model_load_file("models/" + _file + ".glb"), _n = render3d_node_create_model(scene, _m);
        array_push(models, _m);
        render3d_node_set_transform(_n, _x, _y, _z, 0, 0, _turn, _size, _size, _size);
        return _n;
    };
    room_node = put("room", 0, 0, 0, 0, 1);
    put("avocado", -0.60, -0.72, 0.755, 25, 4);
    put("water_bottle", 0.05, -0.95, 0.952, 200, 1.5);
    put("boom_box", 0.70, -0.85, 0.912, 160, 16);
    put("lantern", 2.75, -1.9, 0, 0, 0.09);
    fox = put("fox", -0.45, 0.75, 0, 50, 0.011);
    render3d_anim_play(fox, 0, true, 1, 0);
    clip = 0;
    goal = undefined;

    render3d_scene_set_sky_colors(scene, #6f9fd8, #dfe6ea, #6b5f52);
    render3d_scene_set(scene, Render3DSky.Strength, 0.8);
    sun = render3d_node_create_light(scene, Render3DLight.Sun);
    render3d_node_set_position(sun, 4.5, 5, 7.5);
    render3d_node_look_at(sun, 0, 0, 0);
    render3d_light_set(sun, Render3DLightParam.Strength, 4.2);
    render3d_light_set(sun, Render3DLightParam.Radius, 1.2);
    render3d_light_set_color(sun, #fff7e8);
    lamps = [];
    var _l = [[1.84, -1.9, 1.32, #ffc27f, 140], [-3.45, 0.95, 1.9, #89bcff, 110], [-1.3, -2.6, 2.1, #ff90b3, 100]];
    for (var _i = 0; _i < 3; _i++)
    {
        var _n = render3d_node_create_light(scene, Render3DLight.Point);
        render3d_node_set_position(_n, _l[_i][0], _l[_i][1], _l[_i][2]);
        render3d_light_set_color(_n, _l[_i][3]);
        render3d_light_set(_n, Render3DLightParam.Strength, _l[_i][4]);
        render3d_light_set(_n, Render3DLightParam.Range, 5);
        render3d_light_set(_n, Render3DLightParam.CastShadow, false);
        lamps[_i] = _n;
    }
    view = render3d_view_create(scene, R3_W, R3_H);
    quality = Render3DQuality.High;
    render3d_view_set_quality(view, quality);
    render3d_view_set_lens(view, 42, 0.1, 100);
    cam = new R3Orbit(0.05, -0.4, 0.85, 6, 12, 14);
    night = false;
    fps_shown = 60;
    options = [["Bloom", Render3DView.Bloom, 0.1], ["Dark corners", Render3DView.Occlusion, 1], ["Smooth edges", Render3DView.SmoothEdges, 1], ["Shadows", Render3DView.Shadows, 1],
        ["Fog", Render3DView.FogDensity, 0.06], ["Focus on the fox", Render3DView.FocusBlur, 1.5], ["Outlines", Render3DView.Outline, 2], ["Vignette", Render3DView.Vignette, 0.5]];

    static step = function()
    {
        cam.step();
        if (cam.tapped)
        {
            var _h = render3d_view_pick(view, cam.mx, cam.my, -1);
            if (_h != undefined && _h.nz > 0.9 && _h.z < 0.05) goal = [clamp(_h.x, -3.6, 3.4), clamp(_h.y, -2.6, 2.7)];
        }
        var _dt = min(delta_time / 1000000, 0.1), _want = 0;
        if (goal != undefined)
        {
            var _x = render3d_node_get(fox, Render3DNode.X), _y = render3d_node_get(fox, Render3DNode.Y), _dx = goal[0] - _x, _dy = goal[1] - _y, _d = point_distance(0, 0, _dx, _dy);
            if (_d < 0.06) goal = undefined;
            else
            {
                _want = _d > 2 || clip == 2 && _d > 0.8 ? 2 : 1;
                var _s = min(_want == 2 ? 2.6 : 0.95, _d / _dt) * _dt;
                render3d_node_set(fox, Render3DNode.X, _x + _dx / _d * _s);
                render3d_node_set(fox, Render3DNode.Y, _y + _dy / _d * _s);
                // its front is along +y
                var _a = render3d_node_get(fox, Render3DNode.RotationZ), _to = darctan2(_dx, _dy);
                render3d_node_set(fox, Render3DNode.RotationZ, _a + angle_difference(_to, _a) * min(1, _dt * 8));
            }
        }
        if (_want != clip) { clip = _want; render3d_anim_play(fox, clip, true, 1, 0.25); }
        if (render3d_view_get(view, Render3DView.FocusBlur) > 0)
        {
            var _p = render3d_node_get_bounds(fox), _q = render3d_view_to_screen(view, (_p.x1 + _p.x2) / 2, (_p.y1 + _p.y2) / 2, (_p.z1 + _p.z2) / 2);
            render3d_view_set(view, Render3DView.FocusDistance, _q.depth);
        }
        fps_shown = lerp(fps_shown, fps, 0.05);
    };
    static draw = function() { cam.apply(view); render3d_view_draw(view, 0, 0); };
    static set_night = function(_night)
    {
        night = _night;
        render3d_light_set(sun, Render3DLightParam.Strength, night ? 0.12 : 4.2);
        render3d_light_set_color(sun, night ? #a9c4ff : #fff7e8);
        render3d_scene_set(scene, Render3DSky.Strength, night ? 0.04 : 0.8);
    };
    static gui = function()
    {
        var _x = R3_W - 216, _names = ["Low", "Medium", "High", "Ultra"];
        for (var _i = 0; _i < 4; _i++) if (r3_button(226 + _i * 118, 16, 110, 60, _names[_i], quality == _i)) { quality = _i; render3d_view_set_quality(view, _i); }
        if (r3_button(_x, 16, 200, 60, night ? "Night" : "Day", night)) set_night(!night);
        for (var _i = 0; _i < array_length(options); _i++)
        {
            var _o = options[_i], _on = render3d_view_get(view, _o[1]) > 0;
            if (r3_button(_x, 84 + _i * 62, 200, 54, _o[0], _on)) render3d_view_set(view, _o[1], _on ? 0 : _o[2]);
        }
        r3_text(20, R3_H - 24, $"{round(fps_shown)} fps   {render3d_get_path() == Render3DPath.Filament ? "Filament" : "GameMaker's shaders"}   tap the floor: the fox goes there   drag: look round");
    };
    static clean = function()
    {
        render3d_view_destroy(view);
        render3d_scene_destroy(scene);
        for (var _i = 0; _i < array_length(models); _i++) render3d_model_destroy(models[_i]);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
/// Every kind of material
function R3Materials() constructor
{
    scene = render3d_scene_create();
    things = [];
    var _ball = render3d_mesh_create_sphere(0.42, 48), _plane = render3d_mesh_create_plane(14, 9, 14, 9, 1);
    static make = function(_kind, _colour, _metal, _rough)
    {
        var _m = render3d_material_create(_kind);
        render3d_material_set_color(_m, Render3DMaterialColor.Base, _colour);
        render3d_material_set(_m, Render3DMaterialParam.Metal, _metal);
        render3d_material_set(_m, Render3DMaterialParam.Roughness, _rough);
        array_push(things, _m);
        return _m;
    };
    array_push(things, _ball, _plane);
    // a chequered floor out of a surface
    var _s = surface_create(64, 64);
    surface_set_target(_s); draw_clear(#b9b4a8); draw_set_colour(#8d8a84); draw_rectangle(0, 0, 31, 31, false); draw_rectangle(32, 32, 63, 63, false); draw_set_colour(c_white); surface_reset_target();
    var _t = render3d_texture_create_from_surface(_s);
    surface_free(_s);
    array_push(things, _t);
    var _f = make(Render3DMaterial.Lit, c_white, 0, 0.55);
    render3d_material_set_texture(_f, Render3DPicture.Base, _t);
    render3d_node_create_mesh(scene, _plane, _f);
    for (var _i = 0; _i < 6; _i++)
    {
        render3d_node_set_position(render3d_node_create_mesh(scene, _ball, make(Render3DMaterial.Lit, #ffc55f, 1, _i / 5)), -2.5 + _i, -1.6, 0.42);
        render3d_node_set_position(render3d_node_create_mesh(scene, _ball, make(Render3DMaterial.Lit, #c8342a, 0, _i / 5)), -2.5 + _i, -0.5, 0.42);
    }
    var _m = [];
    _m[0] = make(Render3DMaterial.Lit, #1d4f9e, 0.3, 0.5); render3d_material_set(_m[0], Render3DMaterialParam.ClearCoat, 1);
    _m[1] = make(Render3DMaterial.Glass, c_white, 0, 0.02); render3d_material_set(_m[1], Render3DMaterialParam.Thickness, 0.5);
    _m[2] = make(Render3DMaterial.Glass, #d8ffe8, 0, 0.35); render3d_material_set(_m[2], Render3DMaterialParam.Thickness, 0.5); render3d_material_set_color(_m[2], Render3DMaterialColor.Deep, #5fd6a0);
    _m[3] = make(Render3DMaterial.Toon, #f08a3c, 0, 0.4); render3d_material_set(_m[3], Render3DMaterialParam.OutlineWidth, 0.015);
    _m[4] = make(Render3DMaterial.Lit, #111111, 0, 0.5); render3d_material_set_color(_m[4], Render3DMaterialColor.Glow, #4fe0ff); render3d_material_set(_m[4], Render3DMaterialParam.GlowStrength, 4);
    _m[5] = make(Render3DMaterial.Lit, #c060e0, 0, 0.3); render3d_material_set(_m[5], Render3DMaterialParam.Alpha, 0.45); render3d_material_set(_m[5], Render3DMaterialParam.AlphaMode, 2);
    for (var _i = 0; _i < 6; _i++) render3d_node_set_position(render3d_node_create_mesh(scene, _ball, _m[_i]), -2.5 + _i, 0.6, 0.42);
    // a pond
    var _pond = render3d_mesh_create_plane(6.4, 1.4, 1, 1, 48), _wall = render3d_mesh_create_box(6.8, 0.2, 0.34), _side = render3d_mesh_create_box(0.2, 1.4, 0.34), _floor = render3d_mesh_create_plane(6.4, 1.4, 16, 3.5, 1);
    array_push(things, _pond, _wall, _side, _floor);
    var _w = make(Render3DMaterial.Water, #7fc8d8, 0, 0.06);
    render3d_material_set_color(_w, Render3DMaterialColor.Deep, #0f4f63);
    render3d_material_set(_w, Render3DMaterialParam.WaveHeight, 0.03); render3d_material_set(_w, Render3DMaterialParam.WaveLength, 0.9); render3d_material_set(_w, Render3DMaterialParam.WaveSpeed, 0.5);
    var _stone = make(Render3DMaterial.Lit, #8f877f, 0, 0.8), _tiles = make(Render3DMaterial.Lit, #e8e2d0, 0, 0.6);
    render3d_material_set_texture(_tiles, Render3DPicture.Base, _t);
    for (var _i = -1; _i < 2; _i += 2)
    {
        render3d_node_set_position(render3d_node_create_mesh(scene, _wall, _stone), 0, 2 + _i * 0.8, 0.17);
        render3d_node_set_position(render3d_node_create_mesh(scene, _side, _stone), _i * 3.3, 2, 0.17);
    }
    render3d_node_set_position(render3d_node_create_mesh(scene, _floor, _tiles), 0, 2, 0.01);
    render3d_node_set_position(render3d_node_create_mesh(scene, _pond, _w), 0, 2, 0.25);

    render3d_scene_set_sky_colors(scene, #5f93d0, #f0ece2, #7a6f63);
    var _sun = render3d_node_create_light(scene, Render3DLight.Sun);
    render3d_node_set_position(_sun, -4, 5, 7);
    render3d_node_look_at(_sun, 0, 0, 0);
    render3d_light_set(_sun, Render3DLightParam.Strength, 3.5);
    view = render3d_view_create(scene, R3_W, R3_H);
    render3d_view_set_quality(view, Render3DQuality.High);
    render3d_view_set_lens(view, 38, 0.1, 100);
    cam = new R3Orbit(0, 0.2, 0.3, 8.4, 0, 28);
    static step = function() { cam.step(); };
    static draw = function() { cam.apply(view); render3d_view_draw(view, 0, 0); };
    static gui = function() { r3_text(20, R3_H - 24, "Back: metal and paint from smooth to matt. Front: varnish, glass, cloudy glass, toon, glow, see-through, and water   drag: look round"); };
    static clean = function()
    {
        render3d_view_destroy(view);
        render3d_scene_destroy(scene);
        for (var _i = 0; _i < array_length(things); _i++) switch (render3d_handle_kind(things[_i]))
        {
            case Render3DKind.Material: render3d_material_destroy(things[_i]); break;
            case Render3DKind.Mesh: render3d_mesh_destroy(things[_i]); break;
            case Render3DKind.Texture: render3d_texture_destroy(things[_i]); break;
        }
    };
}

// ---------------------------------------------------------------------------------------------------------------------
/// Thousands of objects, moved in native code or from one buffer
function R3Many() constructor
{
    static most = 10000;
    scene = render3d_scene_create();
    model = render3d_model_load_file("models/avocado.glb");
    floor_mesh = render3d_mesh_create_plane(60, 60, 1, 1, 1);
    floor_mat = render3d_material_create(Render3DMaterial.Lit);
    render3d_material_set_color(floor_mat, Render3DMaterialColor.Base, #56616b);
    render3d_material_set(floor_mat, Render3DMaterialParam.Roughness, 0.7);
    render3d_node_create_mesh(scene, floor_mesh, floor_mat);
    var _sun = render3d_node_create_light(scene, Render3DLight.Sun);
    render3d_node_set_position(_sun, 5, 6, 9);
    render3d_node_look_at(_sun, 0, 0, 0);
    view = render3d_view_create(scene, R3_W, R3_H);
    render3d_view_set_quality(view, Render3DQuality.Medium);
    render3d_view_set_lens(view, 42, 0.1, 200);
    handles = buffer_create(most * 8, buffer_fixed, 8);
    places = buffer_create(most * 36, buffer_fixed, 4);
    count = 0; by_buffer = false; time = 0; fps_shown = 60;
    cam = new R3Orbit(0, 0, 1.5, 16, 20, 22);
    static set_count = function(_n)
    {
        for (var _i = 0; _i < count; _i++) render3d_node_destroy(buffer_peek(handles, _i * 8, buffer_f64));
        count = render3d_node_create_many(scene, model, 0, _n, handles, 0);
        place();
        // 6 numbers each: metres and degrees per second
        var _b = buffer_create(count * 24, buffer_fixed, 4);
        for (var _i = 0; _i < count; _i++) { buffer_poke(_b, _i * 24 + 20, buffer_f32, 40 + (_i * 37) % 90); buffer_poke(_b, _i * 24 + 12, buffer_f32, (_i * 53) % 40); }
        render3d_nodes_set_motions(handles, 0, count, _b, 0);
        buffer_delete(_b);
    };
    static place = function()
    {
        var _side = ceil(power(count, 1 / 3) * 1.3), _tall = max(1, ceil(count / (_side * _side)));
        for (var _i = 0; _i < count; _i++)
        {
            var _o = _i * 36, _x = _i mod _side, _y = (_i div _side) mod _side, _z = _i div (_side * _side);
            buffer_poke(places, _o, buffer_f32, (_x - (_side - 1) / 2) * 0.55);
            buffer_poke(places, _o + 4, buffer_f32, (_y - (_side - 1) / 2) * 0.55);
            buffer_poke(places, _o + 8, buffer_f32, 0.3 + _z * 0.55 + 0.1 * sin(time * 2 + _i));
            buffer_poke(places, _o + 12, buffer_f32, 0); buffer_poke(places, _o + 16, buffer_f32, 0); buffer_poke(places, _o + 20, buffer_f32, time * 60 + _i * 37);
            buffer_poke(places, _o + 24, buffer_f32, 5); buffer_poke(places, _o + 28, buffer_f32, 5); buffer_poke(places, _o + 32, buffer_f32, 5);
        }
        render3d_nodes_set_transforms(handles, 0, count, places, 0, 0, Render3DLayout.PositionRotationScale, Render3DSpace.Parent);
    };
    set_count(1000);
    static step = function()
    {
        cam.step();
        time += min(delta_time / 1000000, 0.1);
        if (by_buffer) place();
        fps_shown = lerp(fps_shown, fps, 0.05);
    };
    static draw = function() { cam.apply(view); render3d_view_draw(view, 0, 0); };
    static gui = function()
    {
        var _n = [100, 1000, 4000, 10000];
        for (var _i = 0; _i < 4; _i++) if (r3_button(226 + _i * 118, 16, 110, 60, string(_n[_i]), count == _n[_i])) set_count(_n[_i]);
        if (r3_button(R3_W - 286, 16, 270, 60, by_buffer ? "Moved by GML + a buffer" : "Moved by the extension", by_buffer)) by_buffer = !by_buffer;
        r3_text(20, R3_H - 24, $"{round(fps_shown)} fps   {render3d_get_stat(Render3DStat.Drawn)} drawn   moving them: {string_format(render3d_get_stat(Render3DStat.UpdateMs), 1, 2)} ms   drag: look round");
    };
    static clean = function()
    {
        render3d_view_destroy(view);
        render3d_scene_destroy(scene);
        render3d_model_destroy(model);
        render3d_mesh_destroy(floor_mesh);
        render3d_material_destroy(floor_mat);
        buffer_delete(handles); buffer_delete(places);
    };
}
