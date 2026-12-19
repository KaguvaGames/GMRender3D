#!/usr/bin/env python3
"""Writes spec.gmidl (extgen's input) and src/core/r3_params.h from the tables below. Edit this file, not those.
   python tools/make_spec.py      (tools/extgen.sh runs it and then extgen)"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXT = os.path.join(ROOT, 'source/GMRender3D_gml/extensions/GMRender3D/source')
o, hdr = [], []
w = o.append
w('''[gml_api]
module GMRender3D;

// GMRender3D: 3D scenes for GameMaker, drawn by Google Filament (Apache 2.0) or by GameMaker's own shaders.
// Written by tools/make_spec.py: edit that, not this file.
//
// Axes: GameMaker's, and z goes UP. Models look along +y; seen from there (the camera at +y), x goes to the right. Lengths are metres, angles are degrees. Rotations
// are the three angles of matrix_build (xrotation, yrotation, zrotation), or a quaternion.
// Colours are GameMaker's (make_color_rgb, c_red). Light is in Blender's units: watts for lamps, watts per square metre for suns.
//
// Handles: scenes, views, models, nodes, materials, meshes and textures are numbers above 0, never used twice. A function that
// makes something returns 0 when it fails. Functions that change something return a Render3DError (Ok = 0).
// render3d_last_error() says what went wrong in the last call that failed.
//
// Functions with two underscores in front are used by scripts/GMRender3D_Tools, not by games.
''')


def enum(name, comment, items):
    w('// ' + comment)
    w('[global, bind = typed_gml]')
    w('enum %s : int32\n{' % name)
    v, out = -1, []
    for i, it in enumerate(items):
        if isinstance(it, str): it = (it, '')
        n, c = it[0], it[-1]
        v = it[1] if len(it) == 3 else v + 1
        out.append((n, v))
        w('    %s = %d%s%s' % (n, v, ',' if i < len(items) - 1 else '', ('     // ' + c) if c else ''))
    w('}\n')
    hdr.append('namespace %s\n{\nenum : int { %s };\n}' % (name[8:], ', '.join('%s_ = %d' % x for x in out)))


enum('Render3DError', 'Result of functions that change something, and of render3d_last_error_code()', [
    ('Ok', 0, ''),
    ('NotReady', -1, 'render3d_init was not called, or failed'),
    ('InvalidHandle', -2, 'no such thing (any more)'),
    ('WrongKind', -3, 'a model where a node is needed...'),
    ('InvalidArgument', -4, 'a value out of range: render3d_last_error() says which'),
    ('NotFound', -5, 'no such file, clip, bone or node'),
    ('InvalidData', -6, 'the file is damaged or of another kind'),
    ('NotSupported', -7, 'not on this path, device or platform'),
    ('BufferTooSmall', -8, 'the buffer ends too early'),
    ('OutOfMemory', -9, ''),
    ('Graphics', -10, 'the graphics card or its driver refused')])
enum('Render3DPath', 'Who draws (render3d_init)', [
    ('Filament', 0, 'Google Filament: faster, more effects. Not on HTML5'),
    ('Light', 1, "GameMaker's own shaders: works everywhere, nothing to wait for"),
    ('Best', 2, 'Filament where it runs, the light path elsewhere')])
enum('Render3DKind', 'What a number is (render3d_handle_kind)', [
    'None', 'Scene', 'View', 'Model', 'Node', 'Material', 'Mesh', 'Texture'])
enum('Render3DSky', 'render3d_scene_set(scene, Render3DSky..., value)', [
    ('Strength', '1: as the picture is'), ('Rotation', 'degrees'), ('Visible', '0: only its light. The background is then the colour of Render3DViewColor.Background'),
    ('Blur', '0 to 1: how blurred it is behind the scene')])
enum('Render3DNode', 'render3d_node_set(node, Render3DNode..., value) and render3d_node_get', [
    ('X', 'in its parent, as all of these'), 'Y', 'Z', ('RotationX', 'degrees'), 'RotationY', 'RotationZ', 'ScaleX', 'ScaleY', 'ScaleZ',
    ('WorldX', 'read only: in the scene'), 'WorldY', 'WorldZ',
    ('Visible', '0 hides its children too'), ('CastShadow', 'its children too'), ('ReceiveShadow', 'its children too'),
    ('Pickable', '0: rays go through it and its children'), ('Mask', 'bits: views and rays only see nodes with a bit of their own mask. 1 at the start. Its children too'),
    ('User', 'a number of your own')])
enum('Render3DSpace', 'What transforms are relative to', [
    ('Parent', ''), ('Model', 'the root of its model: bone poses of animation libraries'), ('World', 'the scene')])
enum('Render3DLayout', 'How a transform is written in a buffer, in f32', [
    ('Matrix', "16: as GameMaker's matrix_build"), ('Matrix3x4', '12: x axis, y axis, z axis, position'), ('Position', '3: the rest stays'),
    ('PositionQuaternion', '7: x y z, qx qy qz qw. The scale stays'), ('PositionRotationScale', '9: x y z, three angles, three scales'),
    ('PositionQuaternionScale', '10')])
enum('Render3DLight', 'Kinds of light', [('Sun', ''), ('Point', ''), ('Spot', '')])
enum('Render3DLightParam', 'render3d_light_set(node, Render3DLightParam..., value)', [
    ('Strength', 'point and spot: watts, as in Blender. Sun: watts per square metre, 3 is a clear day'),
    ('Range', 'metres: no light beyond. 0: as far as it matters'), ('Radius', 'metres (a sun: degrees): the bigger, the softer its shadow'),
    ('Angle', 'spot: the whole cone in degrees'), ('Blend', 'spot: 0 a hard edge, 1 all soft'),
    ('CastShadow', ''), ('ShadowSize', 'pixels of the shadow picture: 256 to 4096'), ('ShadowBias', 'metres: against dark stripes'),
    ('ShadowDistance', 'sun: metres from the camera. 0: the whole scene'), ('ShadowSteps', 'sun: 1 to 4 shadow pictures, the near ones sharper')])
enum('Render3DMaterial', 'Kinds of material', [
    ('Lit', ''), ('Unlit', 'its colour as it is'), ('Glass', 'shows what is behind it, bent'), ('Toon', 'light in steps'), ('Water', 'moving waves')])
enum('Render3DMaterialParam', 'render3d_material_set(material, Render3DMaterialParam..., value)', [
    ('Metal', '0 to 1'), ('Roughness', '0 a mirror, 1 matt'), ('Specular', '0.5 is usual'), ('Alpha', ''), ('AlphaCutoff', 'AlphaMode 1: below it there is nothing'),
    ('AlphaMode', '0 solid, 1 with holes, 2 see-through'), ('DoubleSided', ''), ('NormalStrength', ''), ('Occlusion', 'strength of its picture'), ('GlowStrength', ''),
    ('ClearCoat', '0 to 1: a layer of varnish'), ('ClearCoatRoughness', ''), ('Transmission', 'Glass and Water: how much goes through'), ('Ior', 'Glass: 1.5 glass, 1.33 water'),
    ('Thickness', 'Glass: metres'), ('TileX', 'how often its pictures repeat'), 'TileY', 'OffsetX', 'OffsetY', ('ScrollX', 'OffsetX per second'), 'ScrollY',
    ('ToonSteps', 'Toon: 2 to 8'), ('OutlineWidth', 'metres. 0: none'), ('WaveHeight', 'Water: metres'), ('WaveLength', 'Water: metres'), ('WaveSpeed', 'Water: metres per second'),
    ('DepthWrite', ''), ('VertexColor', "0 leaves the mesh's colours out")])
enum('Render3DMaterialColor', 'render3d_material_set_color', ['Base', 'Glow', ('Outline', ''), ('Deep', 'Water: where it is deep. Glass: the tint of its inside')])
enum('Render3DPicture', 'Pictures of a material (render3d_material_set_texture)', [
    'Base', 'Normal', ('MetalRoughness', 'glTF: green roughness, blue metal'), ('Occlusion', 'red'), 'Glow'])
enum('Render3DAnim', 'render3d_anim_set(node, Render3DAnim..., value) and render3d_anim_get', [
    ('Time', 'seconds'), ('Speed', '1 as it was made, -1 backwards'), ('Loop', ''), ('Clip', 'read only: -1 when nothing plays'), ('Seconds', 'read only: how long the clip is'),
    ('Playing', 'read only')])
enum('Render3DQuality', 'render3d_view_set_quality: sets several Render3DView values at once. Nothing is ever changed by itself', [
    ('Low', 'hard shadows, no effects'), ('Medium', 'phones'), ('High', 'computers'), ('Ultra', 'strong graphics cards')])
enum('Render3DView', 'render3d_view_set(view, Render3DView..., value) and render3d_view_get', [
    ('Exposure', 'steps of light: 1 is twice as bright, -1 half'), ('ToneCurve', 'a Render3DTone'), ('Contrast', '1'), ('Saturation', '1'), ('Temperature', '-1 cold to 1 warm'),
    ('Scale', 'pixels per pixel: 0.5 draws a quarter of them, 2 four times as many'),
    ('SmoothEdges', '0 or 1: a filter, cheap'), ('Samples', '1, 2, 4: real edges'), ('Temporal', '0 or 1: smooths over several frames'),
    ('Shadows', '0 or 1'), ('ShadowKind', 'a Render3DShadow'), ('ShadowSoftness', '1'),
    ('Bloom', 'strength: 0 off, 0.1 usual'), ('BloomSize', '1 to 8'), ('Occlusion', 'dark corners: 0 off, 1 usual'), ('OcclusionRadius', 'metres'), ('OcclusionQuality', '0 to 3'),
    ('Reflections', '0 or 1: mirrors show the scene, not only the sky'), ('Refraction', '0 or 1: Glass bends what is behind it'),
    ('FogDensity', '0 off, 0.02 light'), ('FogStart', 'metres'), ('FogHeight', 'z of the ground fog'), ('FogFalloff', 'how fast it ends upwards: 0 everywhere'), ('FogSun', 'how much the sun lights it'),
    ('FocusDistance', 'metres'), ('FocusBlur', '0 off, 1 usual'), ('Vignette', '0 to 1: dark borders'), ('Grain', '0 to 1'),
    ('Blur', '0 to 1: the whole picture, for menus'), ('Outline', 'pixels of the line round everything. 0: none'),
    ('Delay', 'frames from render3d_view_draw to the screen: 1, or 0 (slower). The light path has no delay'),
    ('Mask', 'bits: which nodes it sees. Filament: the first 8 bits')])
enum('Render3DViewColor', 'render3d_view_set_color', [('Background', 'alpha 0: the game shows through'), 'Fog', 'Vignette', 'Outline'])
enum('Render3DTone', 'How bright light becomes colour (Render3DView.ToneCurve)', [
    ('Neutral', 'keeps the colours'), ('Aces', 'strong, like films'), ('Filmic', ''), ('Agx', "Blender's"), ('Linear', 'none: bright light is cut off')])
enum('Render3DShadow', 'Render3DView.ShadowKind', [('Hard', 'the cheapest'), ('Soft', 'the same softness everywhere'), ('Real', 'sharp at the foot, softer further away')])
enum('Render3DVertex', 'What a vertex has, for render3d_mesh_create_buffer. Add them together; they follow each other in this order', [
    ('Position', 1, '3 f32'), ('Normal', 2, '3 f32'), ('Color', 4, "4 u8: GameMaker's colour and alpha"), ('Texcoord', 8, '2 f32'), ('Tangent', 16, '4 f32'), ('Texcoord2', 32, '2 f32')])
enum('Render3DIndex', 'Index numbers, for render3d_mesh_create_buffer', [('None', ''), ('U16', ''), ('U32', '')])
enum('Render3DStat', 'render3d_get_stat', [
    ('Nodes', 'in all scenes'), ('Drawn', 'of the last view'), ('DrawCalls', 'light path'), ('Triangles', 'of the last view, light path'), ('UpdateMs', 'the last render3d_update'), ('RenderMs', 'the last view, on the processor'),
    ('GraphicsMs', 'the last view, on the graphics card. Filament only, 0 when unknown'), ('WaitMs', 'waiting for the graphics card'), ('DelayFrames', 'how old the shown picture is')])


def struct(name, comment, fields):
    w('// ' + comment)
    w('[global]\nclass `[[%s]]` prototype Object\n{' % name)
    for f in fields:
        if len(f) == 3: w('    // ' + f[2])
        w('    [field] property %s : %s { get; set; }' % (f[0], f[1]))
    w('}\n')


struct('Render3DVector', 'A point or a direction', [(c, 'real') for c in 'xyz'])
struct('Render3DPoint', 'render3d_view_to_screen', [('x', 'real', 'pixels of the view'), ('y', 'real'), ('depth', 'real', 'metres in front of the camera. Below 0: behind it'), ('visible', 'bool', 'inside the picture')])
struct('Render3DRay', 'render3d_view_to_ray', [(c, 'real') for c in ('x', 'y', 'z')] + [('dx', 'real', 'its direction, 1 long')] + [(c, 'real') for c in ('dy', 'dz')])
struct('Render3DHit', 'What a ray meets first', [
    ('node', 'real', 'the node that was met'), ('root', 'real', 'the node render3d_node_create_... gave: the whole model'), ('distance', 'real'), ('x', 'real'), ('y', 'real'), ('z', 'real'),
    ('nx', 'real', 'the direction the surface looks'), ('ny', 'real'), ('nz', 'real'), ('u', 'real', 'texture coordinates'), ('v', 'real'), ('part', 'int32', 'which of its materials'), ('triangle', 'int32')])
struct('Render3DBounds', 'A box round something', [(c + n, 'real') for n in '12' for c in 'xyz'])
struct('Render3DModelInfo', 'render3d_model_get_info', [(n, 'int32') for n in ('nodes', 'meshes', 'materials', 'textures', 'clips', 'bones', 'morphs', 'lights', 'cameras', 'vertices', 'triangles')])


def fn(comment, sig, hint=None):
    for c in comment.split('\n'):
        if c: w('// ' + c)
    w('[global, bind = typed_gml%s]' % (', type_hint = `%s`' % hint if hint else ''))
    w('function ' + sig.replace('BUF ', '[type_hint = buffer] ') + ';\n')


w('// ------------------------------------------------------------------ system\n')
fn('', '__render3d_set_graphics(device : int64, context : int64) : int32')
fn('', '__render3d_set_files(working_folder : string, save_folder : string) : int32')
fn('', '__render3d_init(path : int32) : int32')
fn('', '__render3d_supports(path : int32) : bool')
fn('Ends everything: all handles become invalid. The game end does it by itself', 'render3d_shutdown() : int32')
fn('true after a successful render3d_init', 'render3d_is_ready() : bool')
fn('The Render3DPath that draws', 'render3d_get_path() : int32')
fn("This extension's version", 'render3d_get_version() : string')
fn('What draws: the graphics card and its interface', 'render3d_get_card() : string')
fn('Why the last call that failed did so', 'render3d_last_error() : string')
fn('Its Render3DError', 'render3d_last_error_code() : int32')
fn('true while the thing exists', 'render3d_is_valid(handle : real) : bool')
fn('A Render3DKind', 'render3d_handle_kind(handle : real) : int32')
fn('Moves animations, motions, scrolling pictures and waves on by so many seconds (delta_time / 1000000). Once per step', 'render3d_update(seconds : real) : int32')
fn('A Render3DStat', 'render3d_get_stat(stat : int32) : real')
fn('Prepares the materials of everything that exists now, so that the first pictures do not wait for them. The callback gets no arguments and is called once', 'render3d_prepare([type_hint = `func?`] callback : gmval) : int32')
w('// ------------------------------------------------------------------ scenes\n')
fn('A new scene, with a small sky of its own and no lights', 'render3d_scene_create() : real')
fn('With its nodes. Views that show it become empty', 'render3d_scene_destroy(scene : real) : int32')
fn('A Render3DSky value', 'render3d_scene_set(scene : real, param : int32, value : real) : int32')
fn('', 'render3d_scene_get(scene : real, param : int32) : real')
fn('A sky of three colours, also the light and the reflections that come from it', 'render3d_scene_set_sky_colors(scene : real, top : real, horizon : real, ground : real) : int32')
fn('A sky picture that goes all round: .hdr, .png or .jpg, twice as wide as high', 'render3d_scene_load_sky(scene : real, path : string) : int32')
fn('The same from a file in a buffer', 'render3d_scene_load_sky_buffer(scene : real, BUF buffer : gmval, offset : int32, size : int32) : int32')
fn('The first thing a ray meets. distance 0: no end. mask: bits, -1 all', 'render3d_scene_raycast(scene : real, x : real, y : real, z : real, dx : real, dy : real, dz : real, distance : real, mask : real) : gmval', 'Render3DHit?')
w('// ------------------------------------------------------------------ models\n')
fn('Reads a .glb or .gltf file with its pictures', 'render3d_model_load(path : string) : real')
fn('The same from a .glb file in a buffer', 'render3d_model_load_buffer(BUF buffer : gmval, offset : int32, size : int32) : real')
fn('Reads the file beside the game. callback(model, error): the model is 0 when it failed', 'render3d_model_load_async(path : string, [type_hint = `func`] callback : gmval) : int32')
fn('Nodes made from it stay until they are destroyed', 'render3d_model_destroy(model : real) : int32')
fn('', 'render3d_model_get_info(model : real) : gmval', 'Render3DModelInfo?')
fn('The box round it, at rest', 'render3d_model_get_bounds(model : real) : gmval', 'Render3DBounds?')
fn('', 'render3d_model_get_clip_name(model : real, clip : int32) : string')
fn('', 'render3d_model_get_clip_seconds(model : real, clip : int32) : real')
fn('The number of a clip, or -1', 'render3d_model_find_clip(model : real, name : string) : int32')
fn('One of its materials, from 0. Changing it changes every node that uses it', 'render3d_model_get_material(model : real, index : int32) : real')
fn('A material by its name, or 0', 'render3d_model_find_material(model : real, name : string) : real')
w('// ------------------------------------------------------------------ meshes\n')
fn('', 'render3d_mesh_create_box(size_x : real, size_y : real, size_z : real) : real')
fn('', 'render3d_mesh_create_sphere(radius : real, segments : int32) : real')
fn('Flat, looks up. repeat: how often its picture fits in', 'render3d_mesh_create_plane(size_x : real, size_y : real, repeat_x : real, repeat_y : real, parts : int32) : real')
fn('Along z. A cone has one radius 0', 'render3d_mesh_create_cylinder(radius_bottom : real, radius_top : real, height : real, segments : int32) : real')
fn('Along z. height is the whole height', 'render3d_mesh_create_capsule(radius : real, height : real, segments : int32) : real')
fn('A ring, flat on the ground', 'render3d_mesh_create_torus(radius : real, tube : real, segments : int32) : real')
fn("A mesh of your own: triangles. format: Render3DVertex values added. Missing normals are made. The front of a triangle is where\nits corners go clockwise. indices: the same buffer again when index_type is None",
   'render3d_mesh_create_buffer(BUF vertices : gmval, offset : int32, count : int32, format : int32, BUF indices : gmval, index_offset : int32, index_count : int32, index_type : int32) : real')
fn('New corners for it: the same format and count as before', 'render3d_mesh_update(mesh : real, BUF vertices : gmval, offset : int32) : int32')
fn('Nodes that use it stay until they are destroyed', 'render3d_mesh_destroy(mesh : real) : int32')
fn('', 'render3d_mesh_get_bounds(mesh : real) : gmval', 'Render3DBounds?')
w('// ------------------------------------------------------------------ nodes\n')
fn('An empty node, to hold others. parent 0: the scene', 'render3d_node_create(scene : real, parent : real) : real')
fn('A model in the scene. Its parts and bones are nodes below it: render3d_node_find', 'render3d_node_create_model(scene : real, model : real) : real')
fn('A mesh in the scene. material 0: plain grey', 'render3d_node_create_mesh(scene : real, mesh : real, material : real) : real')
fn('A light in the scene. Suns and spots shine along their own -y: render3d_node_look_at turns them', 'render3d_node_create_light(scene : real, kind : int32) : real')
fn('Many at once. source: a model or a mesh. Writes their handles (f64) into the buffer; returns how many', 'render3d_node_create_many(scene : real, source : real, material : real, count : int32, BUF handles : gmval, offset : int32) : int32')
fn('With its children', 'render3d_node_destroy(node : real) : int32')
fn('', 'render3d_node_set_position(node : real, x : real, y : real, z : real) : int32')
fn('', 'render3d_node_set_rotation(node : real, xrotation : real, yrotation : real, zrotation : real) : int32')
fn('', 'render3d_node_set_quaternion(node : real, x : real, y : real, z : real, w : real) : int32')
fn('', 'render3d_node_set_scale(node : real, x : real, y : real, z : real) : int32')
fn('The scales go along its own axes: first scale, then rotation, then position', 'render3d_node_set_transform(node : real, x : real, y : real, z : real, xrotation : real, yrotation : real, zrotation : real, xscale : real, yscale : real, zscale : real) : int32')
fn('Turns it so that its front (+y; -y of a light or a camera) points at a place in the scene', 'render3d_node_look_at(node : real, x : real, y : real, z : real) : int32')
fn('Turned further, after the animation: a head that looks round', 'render3d_node_set_extra_rotation(node : real, xrotation : real, yrotation : real, zrotation : real) : int32')
fn('Moves by itself: metres and degrees per second, in its parent', 'render3d_node_set_motion(node : real, x : real, y : real, z : real, spin_x : real, spin_y : real, spin_z : real) : int32')
fn('A Render3DNode value', 'render3d_node_set(node : real, param : int32, value : real) : int32')
fn('', 'render3d_node_get(node : real, param : int32) : real')
fn('A point of the node, in the scene', 'render3d_node_to_world(node : real, x : real, y : real, z : real) : gmval', 'Render3DVector?')
fn('parent 0: the scene. keep: it stays where it is in the scene', 'render3d_node_set_parent(node : real, parent : real, keep : bool) : int32')
fn('0: the scene itself', 'render3d_node_get_parent(node : real) : real')
fn('', 'render3d_node_get_scene(node : real) : real')
fn('', 'render3d_node_count_children(node : real) : int32')
fn('', 'render3d_node_get_child(node : real, index : int32) : real')
fn('The first node below it with this name, or 0', 'render3d_node_find(node : real, name : string) : real')
fn('', 'render3d_node_get_name(node : real) : string')
fn('', 'render3d_node_set_name(node : real, name : string) : int32')
fn('The box round it and its children, in the scene', 'render3d_node_get_bounds(node : real) : gmval', 'Render3DBounds?')
fn('Gives it, or all its parts (part -1), another material', 'render3d_node_set_material(node : real, part : int32, material : real) : int32')
fn('', 'render3d_node_get_material(node : real, part : int32) : real')
fn('How far a morph target (shape key) is applied: 0 to 1. Works on every part below the node', 'render3d_node_set_morph(node : real, index : int32, weight : real) : int32')
fn('The number of a morph target, or -1', 'render3d_node_find_morph(node : real, name : string) : int32')
w('// Many nodes in one call. handles: f64 each, from handles_offset\n')
fn('stride: bytes from one to the next, 0: no gap. Returns how many were set', 'render3d_nodes_set_transforms(BUF handles : gmval, handles_offset : int32, count : int32, BUF buffer : gmval, offset : int32, stride : int32, layout : int32, space : int32) : int32')
fn('6 f32 each: render3d_node_set_motion', 'render3d_nodes_set_motions(BUF handles : gmval, handles_offset : int32, count : int32, BUF buffer : gmval, offset : int32) : int32')
fn('Writes their matrices: 16 f32 each', 'render3d_nodes_write_matrices(BUF handles : gmval, handles_offset : int32, count : int32, BUF buffer : gmval, offset : int32, space : int32) : int32')
w('// ------------------------------------------------------------------ animation. node: what render3d_node_create_model gave\n')
fn('fade: seconds to change over from what plays now', 'render3d_anim_play(node : real, clip : int32, loop : bool, speed : real, fade : real) : int32')
fn('It stays as it is', 'render3d_anim_stop(node : real) : int32')
fn('A Render3DAnim value', 'render3d_anim_set(node : real, param : int32, value : real) : int32')
fn('', 'render3d_anim_get(node : real, param : int32) : real')
fn('callback(node, clip): a clip without loop came to its end. undefined: none', 'render3d_anim_on_end(node : real, [type_hint = `func?`] callback : gmval) : int32')
w('// ------------------------------------------------------------------ lights: nodes from render3d_node_create_light, or of a model\n')
fn('A Render3DLightParam value', 'render3d_light_set(node : real, param : int32, value : real) : int32')
fn('', 'render3d_light_get(node : real, param : int32) : real')
fn('', 'render3d_light_set_color(node : real, color : real) : int32')
w('// ------------------------------------------------------------------ materials\n')
fn('', 'render3d_material_create(kind : int32) : real')
fn('A copy to change by itself', 'render3d_material_clone(material : real) : real')
fn('Nodes that use it keep it until they are destroyed', 'render3d_material_destroy(material : real) : int32')
fn('A Render3DMaterialParam value', 'render3d_material_set(material : real, param : int32, value : real) : int32')
fn('', 'render3d_material_get(material : real, param : int32) : real')
fn('A Render3DMaterialColor', 'render3d_material_set_color(material : real, param : int32, color : real) : int32')
fn('A Render3DPicture. texture 0: none', 'render3d_material_set_texture(material : real, picture : int32, texture : real) : int32')
w('// ------------------------------------------------------------------ textures\n')
fn('A .png or .jpg file', 'render3d_texture_load(path : string) : real')
fn('A picture file in a buffer', 'render3d_texture_load_buffer(BUF buffer : gmval, offset : int32, size : int32) : real')
fn("Pixels: 4 u8 each, R G B A, the top row first, as buffer_get_surface writes them", 'render3d_texture_create(BUF buffer : gmval, offset : int32, width : int32, height : int32) : real')
fn('New pixels of the same size', 'render3d_texture_update(texture : real, BUF buffer : gmval, offset : int32) : int32')
fn('Materials that use it keep it', 'render3d_texture_destroy(texture : real) : int32')
fn('repeats: it goes on beyond its border. smooth: pixels are mixed, false for pixel art', 'render3d_texture_set_sampling(texture : real, repeats : bool, smooth : bool) : int32')
w('// ------------------------------------------------------------------ views: a camera and its picture\n')
fn('', 'render3d_view_create(scene : real, width : int32, height : int32) : real')
fn('', '__render3d_view_destroy(view : real) : int32')
fn('', 'render3d_view_set_size(view : real, width : int32, height : int32) : int32')
fn('', 'render3d_view_get_width(view : real) : int32')
fn('', 'render3d_view_get_height(view : real) : int32')
fn('', 'render3d_view_get_scene(view : real) : real')
fn('', 'render3d_view_set_scene(view : real, scene : real) : int32')
fn('Where it is and the place it looks at', 'render3d_view_set_camera(view : real, x : real, y : real, z : real, to_x : real, to_y : real, to_z : real) : int32')
fn('Which way is up in the picture: 0, 0, 1 at the start', 'render3d_view_set_up(view : real, x : real, y : real, z : real) : int32')
fn('Sees from this node on, along its -y: cameras of a model, bones. 0: render3d_view_set_camera again', 'render3d_view_set_camera_node(view : real, node : real) : int32')
fn('angle: degrees from the top to the bottom of the picture', 'render3d_view_set_lens(view : real, angle : real, near_distance : real, far_distance : real) : int32')
fn('No perspective. height: metres from top to bottom', 'render3d_view_set_ortho(view : real, height : real, near_distance : real, far_distance : real) : int32')
fn('A Render3DView value', 'render3d_view_set(view : real, param : int32, value : real) : int32')
fn('', 'render3d_view_get(view : real, param : int32) : real')
fn('A Render3DViewColor', 'render3d_view_set_color(view : real, param : int32, color : real, alpha : real) : int32')
fn('A Render3DQuality', 'render3d_view_set_quality(view : real, quality : int32) : int32')
fn('Where a place of the scene is in the picture', 'render3d_view_to_screen(view : real, x : real, y : real, z : real) : gmval', 'Render3DPoint?')
fn('The ray through a pixel of the view', 'render3d_view_to_ray(view : real, x : real, y : real) : gmval', 'Render3DRay?')
fn('What is under a pixel of the view. mask: bits, -1 all', 'render3d_view_pick(view : real, x : real, y : real, mask : real) : gmval', 'Render3DHit?')
fn("The view and projection matrices for GameMaker's matrix_set, 16 f32 each: to draw your own things over the picture", 'render3d_view_write_matrices(view : real, BUF buffer : gmval, offset : int32) : int32')
fn('', '__render3d_view_render(view : real) : int32')
fn('', '__render3d_view_blit(view : real) : int32')
w('// ------------------------------------------------------------------ for the light path (scripts/GMRender3D_Light)\n')
fn('', '__render3d_light_frame(view : real, BUF buffer : gmval) : int32')
fn('', '__render3d_light_mesh(part : real, copies : int32, node : real, BUF buffer : gmval) : int32')
fn('', '__render3d_light_material(material : real, BUF buffer : gmval) : int32')
fn('', '__render3d_light_texture(texture : real, BUF buffer : gmval) : int32')
fn('', '__render3d_light_sky(scene : real, BUF buffer : gmval) : int32')

os.makedirs(os.path.join(EXT, 'src/core'), exist_ok=True)
open(os.path.join(EXT, 'spec.gmidl'), 'w', encoding='utf-8', newline='\n').write('\n'.join(o))
open(os.path.join(EXT, 'src/core/r3_params.h'), 'w', encoding='utf-8', newline='\n').write(
    '// Written by tools/make_spec.py: the numbers of the GML enums\n#pragma once\nnamespace r3::P\n{\n' + '\n'.join(hdr) + '\n}  // namespace r3::P\n')
print(sum(1 for x in o if x.startswith('function ')), 'functions')
