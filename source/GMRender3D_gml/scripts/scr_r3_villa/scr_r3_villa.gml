// A villa in the hills, with eight shows: each has its own camera flight, which goes on until you drag or press an arrow
// key. The place comes from Blender (villa.glb and villa.json); everything else is made here, in a few lines each.

/// A smooth way through places: [[seconds, x, y, z, look at x, y, z], ...]
function r3_flight(_keys, _time)
{
    var _n = array_length(_keys), _i = 0;
    while (_i < _n - 2 && _time > _keys[_i + 1][0]) _i++;
    var _a = _keys[max(_i - 1, 0)], _b = _keys[_i], _c = _keys[_i + 1], _d = _keys[min(_i + 2, _n - 1)], _out = [];
    var _t = clamp((_time - _b[0]) / (_c[0] - _b[0]), 0, 1);
    if (_n == 2) _t = _t * _t * (3 - 2 * _t);
    for (var _k = 1; _k < 7; _k++)
    {
        // slow at both ends, never stopping in between
        var _s = _c[0] - _b[0], _u = _i == 0 ? 0 : (_c[_k] - _a[_k]) / (_c[0] - _a[0]) * _s, _v = _i >= _n - 2 ? 0 : (_d[_k] - _b[_k]) / (_d[0] - _b[0]) * _s;
        if (_n == 2) _out[_k - 1] = lerp(_b[_k], _c[_k], _t);
        else _out[_k - 1] = (2 * power(_t, 3) - 3 * _t * _t + 1) * _b[_k] + (power(_t, 3) - 2 * _t * _t + _t) * _u + (3 * _t * _t - 2 * power(_t, 3)) * _c[_k] + (power(_t, 3) - _t * _t) * _v;
    }
    return _out;
}
function r3_smooth(_from, _to, _v) { var _t = clamp((_v - _from) / (_to - _from), 0, 1); return _t * _t * (3 - 2 * _t); }
/// The same numbers on every machine, always from 0 to 1
function r3_dice(_i, _kind) { return frac(abs(sin(_i * 12.9898 + _kind * 78.233)) * 43758.5453); }

#macro R3_SHOWS ["The villa", "Day and night", "Materials", "Many lamps", "Shadows", "Mirror floor", "Dancers", "Sky lanterns"]

function R3Villa(_wide = R3_W, _tall = R3_H) constructor
{
    static folder = "villa/";
    wide = _wide; tall = _tall;
    scene = render3d_scene_create();
    models = []; things = []; made = [];
    place = render3d_scene_add_blender(scene, folder + "villa.glb");
    array_push(models, place.model);
    render3d_scene_load_sky_file(scene, folder + "sky.hdr");
    render3d_scene_set(scene, Render3DSky.Rotation, -94.6);     // its sun stands where our sun shines from
    sun = place.nodes.sun;
    render3d_light_set(sun, Render3DLightParam.CastShadow, true);
    render3d_light_set(sun, Render3DLightParam.ShadowDistance, 45);
    render3d_light_set(sun, Render3DLightParam.ShadowSize, 2048);
    render3d_light_set(sun, Render3DLightParam.ShadowSteps, 3);

    // --- the lamps of the house: how far they reach and flicker was written in Blender
    lamps = []; fire = [];
    var _names = variable_struct_get_names(place.props);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _p = place.props[$ _names[_i]], _n = place.nodes[$ _names[_i]];
        if (_p[$ "flame"] != undefined) array_push(fire, [_n, _p.flame * 2.6]);
        if (_p[$ "range"] == undefined) continue;
        render3d_light_set(_n, Render3DLightParam.Range, _p.range);
        render3d_light_set(_n, Render3DLightParam.CastShadow, false);
        array_push(lamps, { node: _n, strength: render3d_light_get(_n, Render3DLightParam.Strength), flicker: _p[$ "flicker"] ?? 0, seed: _i * 7.3 });
    }

    // --- moving water in the fountain
    var _w = render3d_material_create(Render3DMaterial.Water);
    array_push(things, _w);
    render3d_material_set_color(_w, Render3DMaterialColor.Base, #6fb3b4);
    render3d_material_set_color(_w, Render3DMaterialColor.Deep, #1c4a4c);
    render3d_material_set(_w, Render3DMaterialParam.Transmission, 0.75);
    render3d_material_set(_w, Render3DMaterialParam.Roughness, 0.06);
    render3d_material_set(_w, Render3DMaterialParam.WaveHeight, 0.012);
    render3d_material_set(_w, Render3DMaterialParam.WaveLength, 0.55);
    render3d_material_set(_w, Render3DMaterialParam.WaveSpeed, 0.7);
    render3d_node_set_material(place.nodes.water_basin, -1, _w);
    render3d_node_set_material(place.nodes.water_bowl, -1, _w);

    // --- the evening and the night: two balls round everything, with pictures that are drawn here
    var _ball = render3d_mesh_create_sphere(1, 48);
    array_push(things, _ball);
    static dome = function(_mesh, _size, _paint)
    {
        var _s = surface_create(4096, 2048);
        surface_set_target(_s); draw_clear(c_black); matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 2, 2, 1)); _paint(); matrix_set(matrix_world, matrix_build_identity()); draw_set_colour(c_white); surface_reset_target();
        var _t = render3d_texture_create_from_surface(_s), _m = render3d_material_create(Render3DMaterial.Unlit), _n = render3d_node_create_mesh(scene, _mesh, _m);
        surface_free(_s);
        render3d_material_set_texture(_m, Render3DPicture.Base, _t);
        render3d_material_set(_m, Render3DMaterialParam.AlphaMode, 2);
        render3d_material_set(_m, Render3DMaterialParam.DoubleSided, true);
        render3d_material_set(_m, Render3DMaterialParam.Alpha, 0);
        render3d_node_set_scale(_n, _size, _size, _size);
        render3d_node_set(_n, Render3DNode.CastShadow, false);
        render3d_node_set(_n, Render3DNode.Pickable, false);
        array_push(things, _t, _m);
        return { node: _n, material: _m };
    };
    dusk = dome(_ball, 330, function()
    {
        draw_rectangle_colour(0, 0, 2048, 300, #1c2752, #1c2752, #4d5580, #4d5580, false);
        draw_rectangle_colour(0, 300, 2048, 420, #4d5580, #4d5580, #c98a92, #c98a92, false);
        draw_rectangle_colour(0, 420, 2048, 512, #c98a92, #c98a92, #f2c08c, #f2c08c, false);
        draw_rectangle_colour(0, 512, 2048, 1024, #f2c08c, #f2c08c, #6a4a50, #6a4a50, false);
    });
    dark = dome(_ball, 320, function()
    {
        draw_rectangle_colour(0, 0, 2048, 380, #070d24, #070d24, #13224c, #13224c, false);
        draw_rectangle_colour(0, 380, 2048, 512, #13224c, #13224c, #31508a, #31508a, false);
        draw_rectangle_colour(0, 512, 2048, 1024, #31508a, #31508a, #0c1530, #0c1530, false);
        for (var _i = 0; _i < 1500; _i++)
        {
            var _y = 500 * r3_dice(_i, 1), _b = power(r3_dice(_i, 2), 3);
            draw_set_colour(merge_colour(#4a5a8a, c_white, _b));
            draw_circle(2048 * r3_dice(_i, 3), _y, 0.4 + 0.65 * _b, false);
        }
    });

    // --- polished tiles for the mirror floor: a chequered picture, drawn here
    var _s = surface_create(512, 512);
    surface_set_target(_s); draw_clear(#d8c6a8); draw_set_colour(#4a3a32);
    for (var _i = 0; _i < 16; _i++) if (((_i mod 4) + (_i div 4)) mod 2 == 0) draw_rectangle((_i mod 4) * 128, (_i div 4) * 128, (_i mod 4) * 128 + 127, (_i div 4) * 128 + 127, false);
    draw_set_colour(c_white); surface_reset_target();
    var _tiles = render3d_texture_create_from_surface(_s);
    surface_free(_s);
    mirror = render3d_material_create(Render3DMaterial.Lit);
    render3d_material_set_texture(mirror, Render3DPicture.Base, _tiles);
    render3d_material_set(mirror, Render3DMaterialParam.Metal, 0.8);
    render3d_material_set(mirror, Render3DMaterialParam.Roughness, 0.04);
    array_push(things, _tiles, mirror);

    // --- the robot
    robot_model = render3d_model_load_file(folder + "robot.glb");
    array_push(models, robot_model);
    static robot = function(_model, _x, _y, _z, _turn, _clip)
    {
        var _n = render3d_node_create_model(scene, _model);
        render3d_node_set_transform(_n, _x, _y, _z, 0, 0, _turn, 0.34, 0.34, 0.34);
        render3d_anim_play(_n, render3d_model_find_clip(_model, _clip), true, 1, 0);
        return _n;
    };

    view = render3d_view_create(scene, wide, tall);
    quality = Render3DQuality.High;
    static set_quality = function(_quality)
    {
        quality = _quality;
        render3d_view_set_quality(view, quality);
        // our look, the same at every quality
        render3d_view_set(view, Render3DView.ToneCurve, Render3DTone.Aces);
        render3d_view_set(view, Render3DView.Saturation, 1.05);
        render3d_view_set(view, Render3DView.Vignette, 0.25);
        render3d_view_set(view, Render3DView.FogDensity, 0.0032);
        render3d_view_set(view, Render3DView.FogStart, 25);
        render3d_view_set(view, Render3DView.FogHeight, 0);
        render3d_view_set(view, Render3DView.FogFalloff, 0.06);
        render3d_view_set(view, Render3DView.FogSun, 0.3);
        if (quality > Render3DQuality.Low) render3d_view_set(view, Render3DView.Bloom, show == 3 || show == 7 ? 0.2 : 0.08);
        if (quality == Render3DQuality.Ultra && show != 5) render3d_view_set(view, Render3DView.Reflections, 0);   // only the mirror floor needs them
    };

    /// The light of a time of the day. _night: 0 day, 0.5 sunset, 1 night. _way: where the sun stands, _high: how high
    static set_light = function(_night, _way = 37, _high = 45)
    {
        night = _night;
        var _low = r3_smooth(0, 0.55, _night), _off = r3_smooth(0.4, 0.6, _night), _moon = r3_smooth(0.6, 0.85, _night), _deg = _high - _low * (_high - 5);
        if (_moon > 0) { _way = -38; _deg = 52; }
        render3d_node_set_position(sun, -dsin(_way) * dcos(_deg) * 28, dcos(_way) * dcos(_deg) * 28, dsin(_deg) * 28);
        render3d_node_look_at(sun, 0, 0, 0);
        render3d_light_set(sun, Render3DLightParam.Strength, 5.2 * (1 - _off) * (1 - 0.35 * _low) + 2.4 * _moon);
        render3d_light_set_color(sun, _moon > 0 ? #9dbbff : merge_colour(#ffdca8, #ff9440, _low));
        render3d_scene_set(scene, Render3DSky.Strength, lerp(1.5, 0.75, _low) * (1 - _off) + lerp(0.22, 0.3, _moon) * _off);
        render3d_material_set(dusk.material, Render3DMaterialParam.Alpha, r3_smooth(0.12, 0.5, _night) * (1 - r3_smooth(0.6, 0.9, _night)));
        render3d_material_set(dark.material, Render3DMaterialParam.Alpha, r3_smooth(0.52, 0.86, _night));
        render3d_node_set(dusk.node, Render3DNode.Visible, _night > 0.12 && _night < 0.9);
        render3d_node_set(dark.node, Render3DNode.Visible, _night > 0.52);
        render3d_view_set_color(view, Render3DViewColor.Fog, merge_colour(merge_colour(#b9cbe0, #d79a86, _low), #16244a, r3_smooth(0.5, 0.85, _night)), 1);
        lamp_strength = lerp(1, 1.5, _off);
    };

    // -----------------------------------------------------------------------------------------------------------------
    static clear_show = function()
    {
        for (var _i = array_length(made) - 1; _i >= 0; _i--)
        {
            var _h = made[_i];
            switch (render3d_handle_kind(_h))
            {
                case Render3DKind.Node: render3d_node_destroy(_h); break;
                case Render3DKind.Material: render3d_material_destroy(_h); break;
                case Render3DKind.Mesh: render3d_mesh_destroy(_h); break;
                case Render3DKind.Model: render3d_model_destroy(_h); break;
            }
        }
        made = []; walker = undefined; moving = []; turning = [];
        if (many != -1) { buffer_delete(many); many = -1; }
    };
    static make = function(_kind, _colour, _metal, _rough)
    {
        var _m = render3d_material_create(_kind);
        render3d_material_set_color(_m, Render3DMaterialColor.Base, _colour);
        render3d_material_set(_m, Render3DMaterialParam.Metal, _metal);
        render3d_material_set(_m, Render3DMaterialParam.Roughness, _rough);
        array_push(made, _m);
        return _m;
    };
    many = -1; made = []; walker = undefined; moving = []; turning = []; show = -1; night = 0; lamp_strength = 1; time = 0; flying = true; cam = undefined; eye = [0, 0, 0, 0, 0, 0]; fps_shown = 60; sun_way = 37;
    set_quality(quality);

    static start = function(_show)
    {
        clear_show();
        show = _show; time = 0; flying = true; lens = 50;
        set_quality(quality);
        render3d_node_set_material(place.nodes.hall_hall_floor, -1, show == 5 ? mirror : render3d_model_find_material(place.model, "hall_floor"));
        render3d_node_set(place.nodes.hall_carpet, Render3DNode.Visible, show != 5);
        render3d_node_set(place.nodes.hall_carpet_edge, Render3DNode.Visible, show != 5);
        render3d_node_set(place.nodes.firepit, Render3DNode.Visible, true);
        render3d_material_set(render3d_model_find_material(place.model, "paving"), Render3DMaterialParam.Occlusion, show == 2 ? 0 : 1);     // the ready-made shade of the fire pit
        switch (show)
        {
            case 0:     // the villa
                flight = [[0, 30, 30, 21, 0, -6, 2], [3.4, 12, 22, 12.5, 0, -6, 2.8], [6.6, 1.6, 11, 7.4, -0.2, -5, 2.4], [9, 0.5, 6.4, 3.2, -0.4, -5.5, 2.4]];
                walker = robot(robot_model, 0, 0, 0, 0, "Running");
                array_push(made, walker);
                set_light(0);
                break;
            case 1:     // day and night
                flight = [[0, 3.2, 7.6, 3.5, -1.4, -6, 3.0], [10, 1.0, 6.9, 2.6, -1.6, -6.4, 3.3]];
                walker = robot(robot_model, 0, 0, 0, 0, "Walking");
                array_push(made, walker);
                break;
            case 2:     // the same statue in six materials
                lens = 40;
                flight = [[0, -13.4, 6.2, 2.75, -18.4, 5.4, 2.6], [9, -13.4, -1.5, 2.75, -18.4, -1.3, 2.6]];
                set_light(0, -48, 38);
                var _horse = render3d_model_load_file(folder + "horse.glb"), _box = render3d_mesh_create_box(0.95, 0.95, 0.45), _stone = make(Render3DMaterial.Lit, #8d7860, 0, 0.75), _m = [];
                render3d_node_set(place.nodes.firepit, Render3DNode.Visible, false);           // it stands in the way
                array_push(made, _horse, _box);
                _m[0] = make(Render3DMaterial.Lit, #ffc24a, 1, 0.16);
                _m[1] = make(Render3DMaterial.Glass, c_white, 0, 0.02); render3d_material_set(_m[1], Render3DMaterialParam.Thickness, 0.22); render3d_material_set_color(_m[1], Render3DMaterialColor.Deep, #b4eee0);
                _m[2] = make(Render3DMaterial.Lit, #b5121b, 0.25, 0.45); render3d_material_set(_m[2], Render3DMaterialParam.ClearCoat, 1); render3d_material_set(_m[2], Render3DMaterialParam.ClearCoatRoughness, 0.03);
                _m[3] = undefined;                                                          // marble, as it is in the file
                _m[4] = make(Render3DMaterial.Toon, #3f8ae0, 0, 0.5); render3d_material_set(_m[4], Render3DMaterialParam.OutlineWidth, 0.012);
                _m[5] = make(Render3DMaterial.Lit, #0c1a20, 0, 0.4); render3d_material_set_color(_m[5], Render3DMaterialColor.Glow, #1ab0ff); render3d_material_set(_m[5], Render3DMaterialParam.GlowStrength, 0.9);
                for (var _i = 0; _i < 6; _i++)
                {
                    var _y = 5.6 - _i * 1.5, _n = render3d_node_create_model(scene, _horse), _b = render3d_node_create_mesh(scene, _box, _stone);
                    render3d_node_set_position(_b, -18, _y, 1.6 + 0.225);
                    render3d_node_set_transform(_n, -18, _y, 1.6 + 0.45, 0, 0, 0, 6.6, 6.6, 6.6);
                    if (_m[_i] != undefined) render3d_node_set_material(_n, -1, _m[_i]);
                    array_push(made, _n, _b);
                    array_push(turning, _n);
                }
                break;
            case 3:     // forty lamps that fly round the fountain
                flight = [[0, -3.2, 7.6, 4.6, 0, -0.8, 1.2], [4.5, 0, 7.7, 3.0, 0, -1, 1.6], [9, 2.8, 7.4, 2.2, -0.2, -1.8, 1.8]];
                set_light(1);
                render3d_light_set(sun, Render3DLightParam.Strength, 0.7);                      // a thin moon
                render3d_scene_set(scene, Render3DSky.Strength, 0.16);
                walker = robot(robot_model, 0, 0, 0, 0, "Running");
                array_push(made, walker);
                var _bead = render3d_mesh_create_sphere(0.042, 16), _hues = [ #ff4a3a, #ff9a2a, #ffe05a, #56f08a, #3ac8ff, #5a6cff, #c45aff, #ff5ab0];
                array_push(made, _bead);
                for (var _i = 0; _i < (render3d_get_path() == Render3DPath.Filament ? 40 : 8); _i++)
                {
                    var _g = make(Render3DMaterial.Lit, c_black, 0, 1), _b = render3d_node_create_mesh(scene, _bead, _g), _l = render3d_node_create_light(scene, Render3DLight.Point);
                    render3d_material_set_color(_g, Render3DMaterialColor.Glow, _hues[_i mod 8]);
                    render3d_material_set(_g, Render3DMaterialParam.GlowStrength, 5);
                    render3d_node_set(_b, Render3DNode.CastShadow, false);
                    render3d_light_set_color(_l, _hues[_i mod 8]);
                    render3d_light_set(_l, Render3DLightParam.Strength, 30);
                    render3d_light_set(_l, Render3DLightParam.Range, 3.8);
                    render3d_light_set(_l, Render3DLightParam.CastShadow, _i < 8);
                    array_push(made, _b, _l);
                    array_push(moving, [_b, _l]);
                }
                break;
            case 4:     // the sun goes round, the shadows go with it
                flight = [[0, -2.2, 7.7, 5.4, 0.3, -3.5, 0.4], [9, 2.0, 7.7, 4.8, -0.3, -3.5, 0.6]];
                walker = robot(robot_model, 0, 0, 0, 0, "Walking");
                array_push(made, walker);
                break;
            case 5:     // a mirror floor
                flight = [[0, 1.6, -13.0, 0.85, -1.2, -18, 0.95], [9, -2.8, -13.0, 1.1, -0.8, -18, 0.9]];
                set_light(1);
                var _xs = [-2.6, -1, 0.6];
                for (var _i = 0; _i < 3; _i++) array_push(made, robot(robot_model, _xs[_i], -17 - 0.8 * (_i == 1), 0.1, 0, "Dance"));
                var _front = render3d_node_create_light(scene, Render3DLight.Point);        // so that their faces are not dark before the fire
                array_push(made, _front);
                render3d_node_set_position(_front, -0.5, -12.8, 3.4);
                render3d_light_set_color(_front, #ffd9a8);
                render3d_light_set(_front, Render3DLightParam.Strength, 420);
                render3d_light_set(_front, Render3DLightParam.Range, 12);
                render3d_light_set(_front, Render3DLightParam.CastShadow, true);
                break;
            case 6:     // a crowd
                flight = [[0, 0.8, 6.9, 1.9, 0, -3, 1.7], [3.2, 0.5, 7.2, 5.6, 0, -3, 0.8], [5.4, -0.4, 9.8, 8.2, 0, -3, 0], [9, -2.2, 13.5, 11, 0, -3, -0.5]];
                set_light(0, 37, 40);
                var _c = [ #ef6a2f, #2f9fd0, #f2c230, #58b368, #d9508a];
                for (var _k = 0; _k < 5; _k++)
                {
                    var _model = render3d_model_load_file(folder + "robot.glb");
                    render3d_material_set_color(render3d_model_find_material(_model, "Main"), Render3DMaterialColor.Base, _c[_k]);
                    array_push(made, _model);
                    for (var _i = _k; _i < 260; _i += 5)
                    {
                        // rings round the fountain
                        var _r = 3.6 + 1.05 * floor(_i / 26), _a = _i * 360 / 26 + 7 * floor(_i / 26), _x = _r * dsin(_a), _y = _r * dcos(_a);
                        if (abs(_x) > 10 || _y > 6.6 || _y < -7.6 || (abs(_x) > 3.5 && abs(_y) > 2.6)) continue;      // not in the flower beds
                        array_push(made, robot(_model, _x, _y, 0, -_a, "Dance"));
                    }
                }
                break;
            case 7:     // three thousand lanterns
                flight = [[0, 0.5, 6.7, 2.2, -0.8, -5, 4.6], [4, 0.2, 7.2, 5.9, -0.8, -6.5, 7.6], [9, -0.8, 12, 9, -0.8, -8, 10]];
                set_light(1);
                var _lantern = render3d_mesh_create_cylinder(0.13, 0.19, 0.34, 10), _paper = make(Render3DMaterial.Lit, #402008, 0, 1), _count = 3000;
                render3d_material_set_color(_paper, Render3DMaterialColor.Glow, #ff9a45);
                render3d_material_set(_paper, Render3DMaterialParam.GlowStrength, 2.4);
                array_push(made, _lantern);
                many = buffer_create(_count * 8, buffer_fixed, 8);
                render3d_node_create_many(scene, _lantern, _paper, _count, many, 0);
                for (var _i = 0; _i < _count; _i++) { var _n = buffer_peek(many, _i * 8, buffer_f64); render3d_node_set(_n, Render3DNode.CastShadow, false); array_push(made, _n); }
                var _b = buffer_create(_count * 36, buffer_fixed, 4), _v = buffer_create(_count * 24, buffer_fixed, 4);
                for (var _i = 0; _i < _count; _i++)
                {
                    var _far = power(r3_dice(_i, 1), 0.6) * 75, _dir = r3_dice(_i, 2) * 360, _o = _i * 36, _s = 0.8 + 0.5 * r3_dice(_i, 5);
                    var _x = _far * dcos(_dir), _y = _far * dsin(_dir) - 10;
                    if (point_distance(_x, _y, 0, 11) < 9) _y -= 32;                          // none right before the camera
                    buffer_poke(_b, _o, buffer_f32, _x); buffer_poke(_b, _o + 4, buffer_f32, _y); buffer_poke(_b, _o + 8, buffer_f32, 1.5 + _far * 0.12 + 34 * power(r3_dice(_i, 3), 1.4));
                    buffer_poke(_b, _o + 12, buffer_f32, 0); buffer_poke(_b, _o + 16, buffer_f32, 0); buffer_poke(_b, _o + 20, buffer_f32, 360 * r3_dice(_i, 4));
                    for (var _k = 0; _k < 3; _k++) buffer_poke(_b, _o + 24 + _k * 4, buffer_f32, _s);
                    buffer_poke(_v, _i * 24, buffer_f32, 0.12 + 0.1 * r3_dice(_i, 6)); buffer_poke(_v, _i * 24 + 4, buffer_f32, -0.08); buffer_poke(_v, _i * 24 + 8, buffer_f32, 0.35 + 0.4 * r3_dice(_i, 7));
                    buffer_poke(_v, _i * 24 + 12, buffer_f32, 0); buffer_poke(_v, _i * 24 + 16, buffer_f32, 0); buffer_poke(_v, _i * 24 + 20, buffer_f32, 20 * r3_dice(_i, 8));
                }
                render3d_nodes_set_transforms(many, 0, _count, _b, 0, 0, Render3DLayout.PositionRotationScale, Render3DSpace.World);
                render3d_nodes_set_motions(many, 0, _count, _v, 0);
                buffer_delete(_b); buffer_delete(_v);
                break;
        }
        render3d_view_set_lens(view, lens, 0.08, 700);
        move(0);
    };

    /// Everything that moves, _dt seconds later
    static move = function(_dt)
    {
        time += _dt;
        // light
        if (show == 1) set_light(flying ? r3_smooth(0.8, 7.4, time) : night);
        if (show == 4) set_light(0, lerp(-80, 80, 0.5 - 0.5 * cos(time * pi / 9)), 26);
        for (var _i = 0; _i < array_length(lamps); _i++)
        {
            var _f = lamps[_i], _t = time * 9 + _f.seed;
            render3d_light_set(_f.node, Render3DLightParam.Strength, _f.strength * lamp_strength * (1 + _f.flicker * (0.6 * sin(_t) * sin(_t * 0.37) + 0.4 * sin(_t * 2.3))));
        }
        for (var _i = 0; _i < array_length(fire); _i++)
        {
            var _t = time * 7 + fire[_i][1], _s = 1 + 0.22 * sin(_t) + 0.14 * sin(_t * 2.7);
            render3d_node_set_scale(fire[_i][0], 1.12 - _s * 0.12, 1.12 - _s * 0.12, _s);
            render3d_node_set(fire[_i][0], Render3DNode.RotationZ, _t * 25);
        }
        // the robot
        if (walker != undefined)
        {
            {
                var _fast = (show == 1 || show == 4) ? 1.05 : 2.7, _r = 4.1, _a = (show == 0 ? -75 : (show == 1 ? 62 : 20)) + radtodeg(_fast * time / _r);
                render3d_node_set_position(walker, _r * dsin(_a), _r * dcos(_a), 0);
                render3d_node_set(walker, Render3DNode.RotationZ, -90 - _a);
            }
        }
        for (var _i = 0; _i < array_length(turning); _i++) render3d_node_set(turning[_i], Render3DNode.RotationZ, 55 + time * 32);
        // the flying lamps, in three rings that turn against each other
        var _n = array_length(moving);
        for (var _i = 0; _i < _n; _i++)
        {
            var _ring = _i mod 3, _r = 3.3 + 1.7 * _ring, _a = _i * 360 / _n + time * (_ring == 1 ? -26 : 34 - 6 * _ring), _z = 1.25 + 0.75 * sin(time * 1.3 + _i * 1.7) + 0.3 * _ring;
            for (var _k = 0; _k < 2; _k++) render3d_node_set_position(moving[_i][_k], _r * dcos(_a), _r * dsin(_a) - 0.3, _z);
        }
        // the camera
        var _long = flight[array_length(flight) - 1][0];
        if (flying) eye = r3_flight(flight, time < _long ? time : _long);
    };

    static step = function()
    {
        var _dt = min(delta_time / 1000000, 0.1), _keys = keyboard_check(vk_left) || keyboard_check(vk_right) || keyboard_check(vk_up) || keyboard_check(vk_down);
        for (var _i = 0; _i < 8; _i++) if (keyboard_check_pressed(ord("1") + _i)) start(_i);
        if (mouse_check_button_pressed(mb_left)) { press_x = mouse_x; press_y = mouse_y; }
        // drag or an arrow key: from here on the camera is yours
        if (flying && (_keys || (mouse_check_button(mb_left) && !global.r3_on_button && point_distance(mouse_x, mouse_y, press_x, press_y) > 14)))
        {
            flying = false;
            var _dx = eye[0] - eye[3], _dy = eye[1] - eye[4], _dz = eye[2] - eye[5], _far = min(point_distance_3d(0, 0, 0, _dx, _dy, _dz), 12), _flat = point_distance(0, 0, _dx, _dy), _k = _far / point_distance_3d(0, 0, 0, _dx, _dy, _dz);
            cam = new R3Orbit(eye[0] - _dx * _k, eye[1] - _dy * _k, eye[2] - _dz * _k, _far, darctan2(_dx, _dy), darctan2(_dz, _flat));
        }
        if (!flying)
        {
            cam.angle += (keyboard_check(vk_right) - keyboard_check(vk_left)) * 60 * _dt;
            cam.height = clamp(cam.height + (keyboard_check(vk_up) - keyboard_check(vk_down)) * 40 * _dt, -5, 85);
            cam.step();
        }
        global.r3_on_button = false;
        move(_dt);
        fps_shown = lerp(fps_shown, fps, 0.05);
    };
    press_x = mouse_x; press_y = mouse_y;
    static draw = function()
    {
        if (flying) render3d_view_set_camera(view, eye[0], eye[1], eye[2], eye[3], eye[4], eye[5]); else cam.apply(view);
        render3d_view_draw(view, 0, 0, R3_W, R3_H);
    };
    static gui = function()
    {
        var _names = R3_SHOWS, _q = ["Low", "Medium", "High", "Ultra"];
        for (var _i = 0; _i < 4; _i++) if (r3_button(226 + _i * 118, 16, 110, 60, _q[_i], quality == _i)) set_quality(_i);
        for (var _i = 0; _i < 8; _i++) if (r3_button(R3_W - 216, 16 + _i * 62, 200, 54, $"{_i + 1}  {_names[_i]}", show == _i)) start(_i);
        if (show == 1 && r3_button(706, 16, 110, 60, night > 0.5 ? "Night" : "Day", night > 0.5)) { if (flying) { eye = r3_flight(flight, time); var _e = eye; flight = [array_concat([0], _e), array_concat([10], _e)]; } night = night > 0.5 ? 0 : 1; time = night * 20; }
        r3_text(20, R3_H - 24, $"{round(fps_shown)} fps   {render3d_get_path() == Render3DPath.Filament ? "Filament" : "GameMaker's shaders"}   1 to 8: another show   drag or arrow keys: look round yourself");
    };
    static clean = function()
    {
        clear_show();
        render3d_view_destroy(view);
        render3d_scene_destroy(scene);
        for (var _i = 0; _i < array_length(models); _i++) render3d_model_destroy(models[_i]);
        for (var _i = 0; _i < array_length(things); _i++) switch (render3d_handle_kind(things[_i]))
        {
            case Render3DKind.Material: render3d_material_destroy(things[_i]); break;
            case Render3DKind.Mesh: render3d_mesh_destroy(things[_i]); break;
            case Render3DKind.Texture: render3d_texture_destroy(things[_i]); break;
        }
    };
    start(0);
}

// ---------------------------------------------------------------------------------------------------------------------
/// Films a show, one picture for every _every-th step of 1/60 s, not in real time (tools/mac/r3_film.sh).
/// GMRENDER3D_FILM = show : pictures : every how many : quality : light (1 = GameMaker's shaders) : first picture
function R3Film(_demo, _text) constructor
{
    demo = _demo; buttons = false; own_time = true;
    var _s = string_split(_text + ":::::", ":");
    static number = function(_t, _else) { return _t == "" ? _else : real(_t); };
    show = number(_s[0], 0); pictures = number(_s[1], 540); every = max(1, number(_s[2], 1)); quality = number(_s[3], Render3DQuality.Ultra); first = number(_s[5], 0);
    ok = demo.start(number(_s[4], 0) ? Render3DPath.Light : Render3DPath.Filament);
    page = undefined; frame = -8;
    static step = function()
    {
        if (!ok) { show_debug_message("R3: no film: " + render3d_last_error()); game_end(); return; }
        if (page == undefined)
        {
            page = new R3Villa(1920, 1080);
            page.set_quality(quality);
            page.start(show);
            render3d_view_set(page.view, Render3DView.Delay, 0);
            if (first > 0) { page.move(first / 60); render3d_update(first / 60); }
        }
        // eight pictures to get everything ready, then the film
        var _n = frame > 0 ? every : 0;
        if (_n > 0) { page.move(_n / 60); render3d_update(_n / 60); }
    };
    static draw = function()
    {
        if (page == undefined) return;
        page.draw();
        if (frame >= 0)
        {
            var _b = buffer_create(1920 * 1080 * 4, buffer_fixed, 1), _name = string_replace_all(string_format(frame, 5, 0), " ", "0");
            buffer_get_surface(_b, render3d_view_get_surface(page.view), 0);
            buffer_save(_b, $"gmrender3d_film/{_name}.raw");
            buffer_delete(_b);
        }
        frame++;
        if (frame * every >= pictures) { page.clean(); game_end(); }
    };
}
