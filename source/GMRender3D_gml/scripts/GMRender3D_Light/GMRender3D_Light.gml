// The light path: GameMaker's shaders draw what the extension lists. Used by render3d_view_render; games don't call it.
// The numbers of a frame come in one buffer, laid out as src/core/r3_light.cpp writes them: most go into shader uniforms as
// they are. One draw call here is one material and one mesh, with up to 60 copies of it.

/// @ignore
function __Render3DLightPath() constructor
{
    blob = buffer_create(65536, buffer_fixed, 8);      // the frame
    data = buffer_create(65536, buffer_fixed, 8);      // meshes, pictures
    parts = [];         // by number: { vb, version, capacity, skin }
    materials = [];     // by number: { version, block, pictures... }
    textures = [];      // by number: { sprite, version }
    skies = {};         // by scene: { surface, version }
    white = -1;
    mirror_flip = os_type == os_windows && !__render3d_browser() ? 1 : -1;   // OpenGL's pictures start at the bottom
    single = mirror_flip == 1 ? surface_r32float : surface_rgba8unorm;       // the shadow picture
    made = false;   // a texture was made just now
    float = surface_format_is_supported(surface_rgba16float);
    mips = mirror_flip == 1;        // GameMaker makes no smaller copies of a surface's picture with OpenGL: such textures would be black
    wrap_sky = os_type != os_ios && !__render3d_browser();                   // OpenGL ES 2 can't repeat a picture of 1024 x 1280

    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
    vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
    format = vertex_format_end();
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
    vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
    vertex_format_add_custom(vertex_type_colour, vertex_usage_colour);
    vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
    format_skin = vertex_format_end();

    /// What a shader needs, looked up once
    static names = ["u_f", "u_m", "u_c", "u_t", "u_flip", "u_wave", "u_direct", "u_z", "u_kind", "u_cut", "u_tile", "u_grow", "u_eye", "u_colour"];
    static samplers = ["u_env", "u_shadow", "u_tnormal", "u_trough", "u_tglow", "u_tocclusion", "u_ao", "u_behind"];
    static describe = function(_shader)
    {
        var _o = { shader: _shader };
        for (var _i = 0; _i < array_length(names); _i++) variable_struct_set(_o, names[_i], shader_get_uniform(_shader, names[_i]));
        for (var _i = 0; _i < array_length(samplers); _i++) variable_struct_set(_o, samplers[_i], shader_get_sampler_index(_shader, samplers[_i]));
        return _o;
    }
    surface_s = [describe(shd_render3d_surface), describe(shd_render3d_surface_skin)];
    bend_s = [describe(shd_render3d_surface_bend), describe(shd_render3d_surface_skin_bend)];
    depth_s = [describe(shd_render3d_depth), describe(shd_render3d_depth_skin)];
    line_s = [describe(shd_render3d_line), describe(shd_render3d_line_skin)];

    browser = __render3d_browser();
    uploads = []; uploads_old = [];
    size = 0;
    call_offset = 0;
    time = 0;
    line_all = 0;
    flat = false;
    away = [0, 0, 0, 0];
    /// A buffer with room for so many bytes
    static need = function(_buffer, _bytes)
    {
        if (_bytes <= buffer_get_size(_buffer)) return _buffer;
        buffer_delete(_buffer);
        return buffer_create(_bytes + _bytes div 4, buffer_fixed, 8);
    }

    /// A buffer for buffer_set_surface. A browser reads it later: there every picture gets a buffer of its own, for two frames
    static upload = function(_bytes)
    {
        if (!browser) { data = need(data, _bytes); return data; }
        var _b = buffer_create(_bytes, buffer_fixed, 1);
        array_push(uploads, _b);
        return _b;
    }

    static vertices = function(_id, _version, _how, _node, _capacity)
    {
        var _p = _id < array_length(parts) ? parts[_id] : 0;
        if (is_struct(_p))
        {
            if (_how != 2 && _p.version == _version && _p.capacity >= _capacity && _p.how == _how) return _p;
            vertex_delete_buffer(_p.vb);
        }
        var _copies = _how == 1 ? 0 : (_how == 2 ? 1 : _capacity), _n = _how == 0 ? 0 : _node;
        size = __render3d_light_mesh(_id, _copies, _n, data);
        if (size > buffer_get_size(data)) { data = need(data, size); size = __render3d_light_mesh(_id, _copies, _n, data); }
        if (size <= 0) { parts[_id] = 0; return undefined; }
        buffer_set_used_size(data, size);   // an extension's bytes don't count as used: in a browser the mesh would be empty
        var _stride = _how == 1 ? 88 : 68, _count = size div _stride;
        var _vb = vertex_create_buffer_from_buffer_ext(data, _how == 1 ? format_skin : format, 0, _count);
        if (_how != 2) vertex_freeze(_vb);
        _p = { vb: _vb, version: _version, capacity: _capacity, how: _how, each: _count div max(_copies, 1) };
        parts[_id] = _p;
        return _p;
    }

    static picture = function(_id, _version)
    {
        var _t = _id < array_length(textures) ? textures[_id] : 0;
        if (is_struct(_t))
        {
            if (_t.version == _version) return _t.texture;
            sprite_delete(_t.sprite);
        }
        var _b = upload(16);
        size = __render3d_light_texture(_id, _b);
        if (size > buffer_get_size(_b)) { _b = upload(size); size = __render3d_light_texture(_id, _b); }
        if (size <= 0) return -1;
        // how big it is: 16 bytes in front of the pixels, in a browser behind them
        var _head = browser ? size - 16 : 0, _w = buffer_peek(_b, _head, buffer_s32), _h = buffer_peek(_b, _head + 4, buffer_s32), _was = surface_get_depth_disable();
        surface_depth_disable(true);
        var _s = surface_create(_w, _h);
        surface_depth_disable(_was);
        buffer_set_surface(_b, _s, browser ? 0 : 16);
        gpu_push_state();
        if (mips) gpu_set_tex_mip_enable(mip_on);
        var _spr = sprite_create_from_surface(_s, 0, 0, _w, _h, false, false, 0, 0);
        gpu_pop_state();
        surface_free(_s);
        _t = { sprite: _spr, version: _version, texture: sprite_get_texture(_spr, 0) };
        textures[_id] = _t;
        made = true;
        return _t.texture;
    }

    static material = function(_id, _version)
    {
        var _m = _id < array_length(materials) ? materials[_id] : 0;
        if (is_struct(_m) && _m.version == _version) return _m;
        if (!is_struct(_m)) { _m = { version: -1, block: buffer_create(296, buffer_fixed, 4), tex: array_create(5, -1), repeats: array_create(5, true), smooth: array_create(5, true), ids: array_create(5, 0), versions: array_create(5, 0), kind: 0, mode: 0, both: false, deep: true, line: 0, cut: 0, alpha: 1, tile: [1, 1, 0, 0] }; materials[_id] = _m; }
        var _b = _m.block;
        if (__render3d_light_material(_id, _b) <= 0) return undefined;
        for (var _i = 0; _i < 5; _i++)
        {
            _m.ids[_i] = buffer_peek(_b, 192 + _i * 16, buffer_f32);
            _m.versions[_i] = buffer_peek(_b, 196 + _i * 16, buffer_f32);
            _m.repeats[_i] = buffer_peek(_b, 200 + _i * 16, buffer_f32) > 0;
            _m.smooth[_i] = buffer_peek(_b, 204 + _i * 16, buffer_f32) > 0;
        }
        _m.kind = buffer_peek(_b, 272, buffer_f32);
        _m.mode = buffer_peek(_b, 276, buffer_f32);
        _m.both = buffer_peek(_b, 280, buffer_f32) > 0.5;
        _m.deep = buffer_peek(_b, 284, buffer_f32) > 0.5;
        _m.line = buffer_peek(_b, 288, buffer_f32);
        _m.alpha = buffer_peek(_b, 12, buffer_f32);
        _m.cut = buffer_peek(_b, 56, buffer_f32);
        for (var _i = 0; _i < 4; _i++) _m.tile[_i] = buffer_peek(_b, 64 + _i * 4, buffer_f32);
        _m.version = _version;
        return _m;
    }
    /// Its pictures: also when only a picture changed
    static texture = function(_m, _i)
    {
        return _m.ids[_i] > 0 ? picture(_m.ids[_i], _m.versions[_i]) : -1;
    }
    static bind = function(_stage, _texture, _repeat, _smooth)
    {
        if (_stage < 0 || _texture == -1) return;
        texture_set_stage(_stage, _texture);
        gpu_set_tex_repeat_ext(_stage, _repeat);
        gpu_set_tex_filter_ext(_stage, _smooth);
    }

    static forget = function(_offset, _count)
    {
        for (var _i = 0; _i < _count; _i++)
        {
            var _x = buffer_peek(blob, _offset + _i * 8, buffer_f64), _id = floor(_x), _f = _x - _id;
            if (_f < 0.1) { if (_id < array_length(parts) && is_struct(parts[_id])) { vertex_delete_buffer(parts[_id].vb); parts[_id] = 0; } }
            else if (_f < 0.4) { if (_id < array_length(materials) && is_struct(materials[_id])) { buffer_delete(materials[_id].block); materials[_id] = 0; } }
            else if (_id < array_length(textures) && is_struct(textures[_id])) { sprite_delete(textures[_id].sprite); textures[_id] = 0; }
        }
    }

    static sky = function(_scene, _version)
    {
        var _k = string(_scene), _s = skies[$ _k];
        if (_s != undefined && _s.version == _version && surface_exists(_s.surface)) return _s.surface;
        if (_s != undefined && surface_exists(_s.surface)) surface_free(_s.surface);
        var _b = upload(1024 * 1280 * 4);
        if (__render3d_light_sky(_scene, _b) < 0) return -1;
        var _was = surface_get_depth_disable();
        surface_depth_disable(true);
        var _raw = surface_create(1024, 1280), _out = float ? surface_create(1024, 1280, surface_rgba16float) : _raw;
        surface_depth_disable(_was);
        buffer_set_surface(_b, _raw, 0);
        if (float)
        {
            gpu_push_state();
            gpu_set_blendenable(false);
            gpu_set_tex_filter(false);
            __quad(shd_render3d_unpack, _raw, _out);
            gpu_pop_state();
            surface_free(_raw);
        }
        skies[$ _k] = { surface: _out, version: _version };
        return _out;
    }

    static __quad = function(_shader, _from, _to)
    {
        surface_set_target(_to);
        shader_set(_shader);
        draw_surface_stretched(_from, 0, 0, surface_get_width(_to), surface_get_height(_to));
        shader_reset();
        surface_reset_target();
    }

    /// Draws records of the frame. _pass 0: the shadow's light, 1: how far things are, 2: the picture, 3: lines round things
    static calls = function(_pass, _first, _count, _scene_textures, _direct)
    {
        var _at = 0, _now = undefined, _shown = undefined, _cull = -1;
        for (var _i = 0; _i < _count; _i++)
        {
            _at = call_offset + (_first + _i) * 72;
            var _how = buffer_peek(blob, _at, buffer_f64), _mat = buffer_peek(blob, _at + 32, buffer_f64), _right = _mat >= 0;
            _mat = abs(_mat);
            var _m = _mat > 0 ? material(_mat, buffer_peek(blob, _at + 64, buffer_f64)) : undefined;
            if (_pass == 3 && _m.line <= 0 && (line_all <= 0 || _m.mode >= 2 || _m.kind == 2 || _m.kind == 4)) continue;
            var _count_here = buffer_peek(blob, _at + 48, buffer_f64), _capacity = buffer_peek(blob, _at + 56, buffer_f64);
            var _p = vertices(buffer_peek(blob, _at + 8, buffer_f64), buffer_peek(blob, _at + 16, buffer_f64), _how, buffer_peek(blob, _at + 24, buffer_f64), _count_here > 1 ? _capacity : 1);
            if (_p == undefined) continue;
            if (_m != undefined && _m != _shown)
            {
                // its pictures before any number of the shader: making one ends a browser's list of commands, and the shader with it
                made = false;
                for (var _k = _pass == 2 ? 4 : 0; _k >= 0; _k--) texture(_m, _k);
                if (made && _now != undefined) { shader_reset(); _now = undefined; }
            }
            var _set = _pass < 2 ? depth_s : (_pass == 3 ? line_s : (_m.kind == 2 || _m.kind == 4 ? bend_s : surface_s)), _s = _set[_how == 1];
            if (_s != _now)
            {
                _now = _s;
                _shown = undefined;
                shader_set(_s.shader);
                shader_set_uniform_f(_s.u_flip, mirror_flip);
                shader_set_uniform_f_buffer(_s.u_c, blob, _pass == 0 ? 224 : 64, 16);
                if (_pass == 0) { shader_set_uniform_f(_s.u_kind, 1); shader_set_uniform_f_buffer(_s.u_z, blob, 288, 4); }
                else if (_pass == 1) { shader_set_uniform_f(_s.u_kind, 0); shader_set_uniform_f(_s.u_z, away[0], away[1], away[2], away[3]); }
                else if (_pass == 3) shader_set_uniform_f_buffer(_s.u_eye, blob, 128, 4);
                else
                {
                    shader_set_uniform_f_buffer(_s.u_f, blob, 0, 63 * 4);
                    shader_set_uniform_f(_s.u_direct, _direct);
                    bind(_s.u_env, _scene_textures.env, wrap_sky, true);
                    bind(_s.u_shadow, _scene_textures.shadow, false, false);
                    bind(_s.u_ao, _scene_textures.ao, false, true);
                    bind(_s.u_behind, _scene_textures.behind, false, true);
                }
            }
            if (_m != _shown)
            {
                _shown = _m;
                if (_pass < 2) shader_set_uniform_f(_s.u_cut, _m == undefined ? 1 : _m.alpha, _m == undefined ? 0 : (_m.ids[0] > 0 ? _m.cut : 0), 0, 0);
                if (_pass < 2 && _m != undefined) shader_set_uniform_f_array(_s.u_tile, _m.tile);
                if (_pass == 2)
                {
                    shader_set_uniform_f_buffer(_s.u_m, _m.block, 0, 48);
                    if (_m.kind == 4) shader_set_uniform_f(_s.u_wave, buffer_peek(_m.block, 144, buffer_f32), buffer_peek(_m.block, 148, buffer_f32), buffer_peek(_m.block, 152, buffer_f32), time);
                    else shader_set_uniform_f(_s.u_wave, 0, 1, 0, 0);
                    bind(_s.u_tnormal, texture(_m, 1), _m.repeats[1], _m.smooth[1]);
                    bind(_s.u_trough, texture(_m, 2), _m.repeats[2], _m.smooth[2]);
                    bind(_s.u_tocclusion, texture(_m, 3), _m.repeats[3], _m.smooth[3]);
                    bind(_s.u_tglow, texture(_m, 4), _m.repeats[4], _m.smooth[4]);
                    var _see = _m.mode >= 2 && _m.kind != 2 && _m.kind != 4;
                    gpu_set_blendenable(_see);
                    gpu_set_zwriteenable(_see ? _m.deep : true);
                }
                if (_pass == 3)
                {
                    var _own = _m.line > 0, _b = _own ? _m.block : blob, _o = _own ? 128 : 928;
                    shader_set_uniform_f(_s.u_colour, buffer_peek(_b, _o, buffer_f32), buffer_peek(_b, _o + 4, buffer_f32), buffer_peek(_b, _o + 8, buffer_f32), 1);
                    shader_set_uniform_f(_s.u_grow, _own ? _m.line : line_all, !_own && !flat, 0, 0);
                }
            }
            var _c = _pass < 2 ? cull_noculling : (_pass == 2 && _m.both ? cull_noculling : ((_right ^^ (_pass == 3)) ? cull_clockwise : cull_counterclockwise));
            if (_c != _cull) { gpu_set_cullmode(_c); _cull = _c; }
            shader_set_uniform_f_buffer(_s.u_t, blob, buffer_peek(blob, _at + 40, buffer_f64), _count_here * 12);
            var _t = _m != undefined ? texture(_m, 0) : -1;
            if (_t != -1) { gpu_set_tex_repeat_ext(0, _m.repeats[0]); gpu_set_tex_filter_ext(0, _m.smooth[0]); }
            if (_how == 0 && _count_here < _p.capacity) vertex_submit_ext(_p.vb, pr_trianglelist, _t, 0, _p.each * _count_here);
            else vertex_submit(_p.vb, pr_trianglelist, _t);
        }
        shader_reset();
    }

    static draw = function(_view, _v)
    {
        for (var _i = 0; _i < array_length(uploads_old); _i++) buffer_delete(uploads_old[_i]);
        uploads_old = uploads; uploads = [];
        size = __render3d_light_frame(_view, blob);
        if (size > buffer_get_size(blob)) { blob = need(blob, size); size = __render3d_light_frame(_view, blob); }
        if (size <= 0) return;
        var _f = function(_i) { return buffer_peek(blob, _i * 4, buffer_f32); };
        var _solid = _f(0), _clear = _f(1), _shadows = _f(2);
        call_offset = _f(3);
        time = _f(10);
        var _w = _f(12), _h = _f(13);
        if (_f(4) > 0) forget(_f(5), _f(4));
        if (white == -1 || !surface_exists(white)) { white = surface_create(4, 4); surface_set_target(white); draw_clear(c_white); surface_reset_target(); }
        var _white = surface_get_texture(white);
        var _env_s = _f(9) > 0 ? sky(render3d_view_get_scene(_view), _f(6)) : -1;
        var _tex = { env: _env_s != -1 ? surface_get_texture(_env_s) : _white, shadow: _white, ao: _white, behind: _white };
        var _ao = _f(216), _focus = _f(221), _bloom = _f(214), _bends = _f(7) > 0, _outline = _f(225), _smooth = _f(226) > 0.5, _flat = _f(39);
        var _hdr = float ? surface_rgba16float : surface_rgba8unorm, _direct = !float;
        var _th = _f(47), _tw = _f(43);
        flat = _flat > 0.5;
        line_all = _outline > 0 ? _outline * 2 * _th / _h : 0;
        away = [_f(36), _f(37), _f(38), -(_f(32) * _f(36) + _f(33) * _f(37) + _f(34) * _f(38))];

        gpu_push_state();
        gpu_set_blendenable(false);
        gpu_set_alphatestenable(false);
        gpu_set_fog(false, c_black, 0, 1);
        gpu_set_zfunc(cmpfunc_lessequal);
        gpu_set_tex_mip_enable(mip_off);
        // 1. what the light sees
        if (_f(8) > 0 && _shadows > 0)
        {
            var _s = __render3d_surface(_v, "shadow", _f(8), _f(8), single, true);
            surface_set_target(_s);
            draw_clear(c_white);
            gpu_set_ztestenable(true); gpu_set_zwriteenable(true);
            calls(0, _solid + _clear, _shadows, _tex, _direct);
            surface_reset_target();
            _tex.shadow = surface_get_texture(_s);
        }
        // 2. how far everything is, for dark corners and for the focus
        var _far = -1;
        if (float && (_ao > 0 || _focus > 0))
        {
            _far = __render3d_surface(_v, "far", _w, _h, surface_rgba16float, true);
            surface_set_target(_far);
            gpu_set_ztestenable(false); gpu_set_zwriteenable(false); gpu_set_cullmode(cull_noculling);
            draw_clear_alpha(c_black, 1);
            shader_set(shd_render3d_fill);
            shader_set_uniform_f(__render3d_uniform(shd_render3d_fill, "u_colour"), 1000, 0, 0, 1);
            draw_surface_stretched(white, 0, 0, _w, _h);
            shader_reset();
            gpu_set_ztestenable(true); gpu_set_zwriteenable(true);
            calls(1, 0, _solid, _tex, _direct);
            surface_reset_target();
        }
        gpu_set_tex_repeat(false);
        if (_far != -1 && _ao > 0)
        {
            var _q = _f(218) > 2.5 ? 1 : 2, _aw = max(1, _w div _q), _ah = max(1, _h div _q);
            var _a = __render3d_surface(_v, "ao", _aw, _ah, surface_rgba16float, false), _b = __render3d_surface(_v, "ao2", _aw, _ah, surface_rgba16float, false);
            flat2d();
            gpu_set_tex_filter(false);
            surface_set_target(_a);
            shader_set(shd_render3d_ao);
            shader_set_uniform_f(__render3d_uniform(shd_render3d_ao, "u_p"), _tw, _th, max(_f(217), 0.01), 0.8 * _ao);
            shader_set_uniform_f(__render3d_uniform(shd_render3d_ao, "u_size"), _w, _h / _w, 1 / _w, 1 / _h);
            shader_set_uniform_f(__render3d_uniform(shd_render3d_ao, "u_flat"), _flat);
            draw_surface_stretched(_far, 0, 0, _aw, _ah);
            shader_reset();
            surface_reset_target();
            for (var _i = 0; _i < 2; _i++)
            {
                surface_set_target(_i == 0 ? _b : _a);
                shader_set(shd_render3d_aoblur);
                shader_set_uniform_f(__render3d_uniform(shd_render3d_aoblur, "u_dir"), _i == 0 ? 1 / _aw : 0, _i == 0 ? 0 : 1 / _ah);
                draw_surface(_i == 0 ? _a : _b, 0, 0);
                shader_reset();
                surface_reset_target();
            }
            _tex.ao = surface_get_texture(_a);
        }
        // 3. the picture
        var _main = __render3d_surface(_v, "main", _w, _h, _hdr, true);
        surface_set_target(_main);
        draw_clear_alpha(c_black, 0);
        flat2d();
        shader_set(shd_render3d_sky);
        shader_set_uniform_f_buffer(__render3d_uniform(shd_render3d_sky, "u_f"), blob, 0, 63 * 4);
        shader_set_uniform_f(__render3d_uniform(shd_render3d_sky, "u_direct"), _direct);
        bind(__render3d_sampler(shd_render3d_sky, "u_env"), _tex.env, true, true);
        draw_surface_stretched(white, 0, 0, _w, _h);
        shader_reset();
        gpu_set_ztestenable(true); gpu_set_zwriteenable(true);
        if (mips) { gpu_set_tex_mip_enable(mip_on); gpu_set_tex_mip_filter(tf_anisotropic); gpu_set_tex_max_aniso(4); }
        mips_off(_tex);
        if (_f(9) > 0)
        {
            gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
            calls(2, 0, _solid, _tex, _direct);
            gpu_set_blendenable(false); gpu_set_zwriteenable(true);
            calls(3, 0, _solid, _tex, _direct);
            if (_clear > 0)
            {
                if (_bends)
                {
                    surface_reset_target();
                    var _copy = __render3d_surface(_v, "behind", _w, _h, _hdr, false);
                    flat2d();
                    __quad(shd_render3d_copy, _main, _copy);
                    _tex.behind = surface_get_texture(_copy);
                    surface_set_target(_main);
                    gpu_set_ztestenable(true); gpu_set_zwriteenable(true);
                    gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
                }
                calls(2, _solid, _clear, _tex, _direct);
                gpu_set_blendenable(false); gpu_set_zwriteenable(true);
                calls(3, _solid, _clear, _tex, _direct);
            }
        }
        surface_reset_target();
        flat2d();
        gpu_set_tex_mip_enable(mip_off);
        gpu_set_tex_filter(true);
        gpu_set_tex_repeat(false);
        // 4. focus
        var _src = _main;
        if (_far != -1 && _focus > 0)
        {
            var _o = __render3d_surface(_v, "focus", _w, _h, _hdr, false);
            surface_set_target(_o);
            shader_set(shd_render3d_focus);
            shader_set_uniform_f_buffer(__render3d_uniform(shd_render3d_focus, "u_f"), blob, 0, 63 * 4);
            bind(__render3d_sampler(shd_render3d_focus, "u_depth"), surface_get_texture(_far), false, false);
            draw_surface(_src, 0, 0);
            shader_reset();
            surface_reset_target();
            _src = _o;
        }
        // 5. glow: smaller and smaller, then back up
        var _glow = white;
        if (float && _bloom > 0)
        {
            var _steps = clamp(round(_f(215)), 1, 8), _list = [], _pw = _w, _ph = _h, _from = _src;
            for (var _i = 0; _i < _steps; _i++)
            {
                _pw = max(1, _pw div 2); _ph = max(1, _ph div 2);
                _list[_i] = __render3d_surface(_v, "glow" + string(_i), _pw, _ph, _hdr, false);
                surface_set_target(_list[_i]);
                shader_set(shd_render3d_down);
                shader_set_uniform_f(__render3d_uniform(shd_render3d_down, "u_px"), 0.5 / _pw, 0.5 / _ph, _i == 0);
                draw_surface_stretched(_from, 0, 0, _pw, _ph);
                shader_reset();
                surface_reset_target();
                _from = _list[_i];
            }
            gpu_set_blendenable(true); gpu_set_blendmode_ext(bm_one, bm_one);
            for (var _i = _steps - 2; _i >= 0; _i--)
            {
                _from = _list[_i + 1];
                surface_set_target(_list[_i]);
                shader_set(shd_render3d_up);
                shader_set_uniform_f(__render3d_uniform(shd_render3d_up, "u_px"), 1 / surface_get_width(_from), 1 / surface_get_height(_from), 1);
                draw_surface_stretched(_from, 0, 0, surface_get_width(_list[_i]), surface_get_height(_list[_i]));
                shader_reset();
                surface_reset_target();
            }
            gpu_set_blendenable(false);
            _glow = _list[0];
        }
        // 6. tone curve, then smooth edges
        var _out = __render3d_surface(_v, "shown", _v.w, _v.h, surface_rgba8unorm, false);
        var _toned = _smooth ? __render3d_surface(_v, "toned", _w, _h, surface_rgba8unorm, false) : _out;
        surface_set_target(_toned);
        shader_set(shd_render3d_tone);
        shader_set_uniform_f_buffer(__render3d_uniform(shd_render3d_tone, "u_f"), blob, 0, 63 * 4);
        shader_set_uniform_f(__render3d_uniform(shd_render3d_tone, "u_direct"), _direct);
        shader_set_uniform_f(__render3d_uniform(shd_render3d_tone, "u_glowing"), _glow != white);
        bind(__render3d_sampler(shd_render3d_tone, "u_glow"), surface_get_texture(_glow), false, true);
        draw_surface_stretched(_src, 0, 0, surface_get_width(_toned), surface_get_height(_toned));
        shader_reset();
        surface_reset_target();
        if (_smooth)
        {
            surface_set_target(_out);
            shader_set(shd_render3d_fxaa);
            shader_set_uniform_f(__render3d_uniform(shd_render3d_fxaa, "u_px"), 1 / _w, 1 / _h);
            draw_surface_stretched(_toned, 0, 0, _v.w, _v.h);
            shader_reset();
            surface_reset_target();
        }
        gpu_pop_state();
        _v.full = true;
    }
    static flat2d = function()
    {
        gpu_set_blendenable(false);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(cull_noculling);
    }
    /// Our own pictures have no smaller versions
    static mips_off = function(_tex)
    {
        var _all = [surface_s, bend_s];
        for (var _a = 0; _a < 2; _a++) for (var _i = 0; _i < 2; _i++)
        {
            var _s = _all[_a][_i];
            if (_s.u_env >= 0) gpu_set_tex_mip_enable_ext(_s.u_env, mip_off);
            if (_s.u_shadow >= 0) gpu_set_tex_mip_enable_ext(_s.u_shadow, mip_off);
        }
    }
    static free = function()
    {
        for (var _i = 0; _i < array_length(parts); _i++) if (is_struct(parts[_i])) vertex_delete_buffer(parts[_i].vb);
        for (var _i = 0; _i < array_length(materials); _i++) if (is_struct(materials[_i])) buffer_delete(materials[_i].block);
        for (var _i = 0; _i < array_length(textures); _i++) if (is_struct(textures[_i])) sprite_delete(textures[_i].sprite);
        var _n = variable_struct_get_names(skies);
        for (var _i = 0; _i < array_length(_n); _i++) if (surface_exists(skies[$ _n[_i]].surface)) surface_free(skies[$ _n[_i]].surface);
        if (surface_exists(white)) surface_free(white);
        buffer_delete(blob);
        buffer_delete(data);
        for (var _i = 0; _i < array_length(uploads); _i++) buffer_delete(uploads[_i]);
        for (var _i = 0; _i < array_length(uploads_old); _i++) buffer_delete(uploads_old[_i]);
        vertex_format_delete(format);
        vertex_format_delete(format_skin);
    }
}
