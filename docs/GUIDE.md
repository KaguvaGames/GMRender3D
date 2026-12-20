# GMRender3D guide

## Axes, units, colours

- z goes **up**. Lengths are metres, angles are degrees. A rotation is the three angles of `matrix_build`, or a quaternion.
- Models look along **+y**. Lights and cameras shine and look along their own **-y**. `render3d_node_look_at` turns either kind the right way.
- glTF files have y up; the loader turns them.
- Colours are GameMaker's. Lamps are in watts, suns in watts per square metre, as in Blender: 3 is a clear day.
- Scenes, views, models, nodes, materials, meshes and textures are numbers above 0. A function that makes something returns 0 when it fails; one that changes something returns a `Render3DError` (`Ok` is 0). `render3d_last_error()` says why.

## A scene

```gml
// Create
render3d_init();                                         // Filament where it runs, the light path elsewhere
scene = render3d_scene_create();
room_model = render3d_model_load_file("room.glb");
render3d_node_create_model(scene, room_model);
var _sun = render3d_node_create_light(scene, Render3DLight.Sun);
render3d_node_set_position(_sun, -4, 5, 7);
render3d_node_look_at(_sun, 0, 0, 0);
view = render3d_view_create(scene, 1280, 720);
render3d_view_set_quality(view, Render3DQuality.High);
render3d_view_set_camera(view, 0, 6, 3, 0, 0, 1);       // from, to

// Step
render3d_update(delta_time / 1000000);

// Draw
render3d_view_draw(view, 0, 0);

// Clean Up
render3d_end();
```

`render3d_end` ends the whole extension, so call it when the game has finished with 3D, not in every room. In between, `render3d_view_destroy`, `render3d_scene_destroy` and the other `..._destroy` functions free single things.

## Filament or the light path

`render3d_init(Render3DPath.Filament)`, `(Render3DPath.Light)` or `(Render3DPath.Best)`: that is the only difference in a game's code. `render3d_get_path()` says which one draws. To change over while the game runs, end and start again: all handles become invalid.

What differs is in the table in the [README](../README.md#the-two-paths).

## Quality

`render3d_view_set_quality` sets several values at once; set single ones after it with `render3d_view_set`. **Nothing is ever changed by itself.** If you measure a slow device, the decision is yours, and `Render3DView.Scale` (fewer pixels) gains most.

| Level | For | What it has |
|---|---|---|
| Low | weak devices | hard shadows, filtered edges; glass bends nothing |
| Medium | phones | soft shadows, bloom, glass that bends what is behind it |
| High | computers; a new view has this | shadows that get softer with distance, dark corners |
| Ultra | strong graphics cards; on phones turn `Reflections` off | 4x edges, the best dark corners, reflections of the scene |

## Many objects

Never move hundreds of nodes one by one from GML. Three faster ways:

- `render3d_nodes_set_transforms(handles, 0, count, buffer, 0, 0, layout, space)`: all transforms from one buffer.
- `render3d_nodes_set_motions`: each moves and spins by itself in native code; GML does nothing.
- `render3d_node_create_many`: makes them, and writes their handles into a buffer.

## Data from other extensions

Nothing here needs another extension: they meet in buffers.

- **GMJolt:** let it write its matrices into a buffer and give that to `render3d_nodes_set_transforms` with `Render3DLayout.Matrix` and `Render3DSpace.World`.
- **GMOzz:** the poses of bones, with `Render3DSpace.Model`. The handles are those of the bones: `render3d_node_find(node, "bone name")`, put into a buffer by `render3d_handles_buffer`.
- **GMBlender:** `render3d_scene_add_blender(scene, "level.glb")` reads a saved scene with its .json: lights, sky, cameras and properties. `render3d_view_set_blender_camera` sees through one of its cameras.

## Your own drawing with the scene

- **Over it:** between `render3d_view_begin(view)` and `render3d_view_end()`, `vertex_submit` and the rest use the view's camera. They are always in front: GameMaker does not know how far away the scene's things are.
- **In it:** draw sprites or text to a surface and make a texture of it (`render3d_texture_create_from_surface`, `..._update_from_surface`), on a plane in the scene.
- **Labels:** `render3d_view_to_screen` says where a place of the scene is in the picture. `render3d_view_pick` says what is under the mouse.

## Looks

- **Toon:** `render3d_material_create(Render3DMaterial.Toon)`, `ToonSteps`, and `OutlineWidth` for a line round it.
- **A line round everything:** `Render3DView.Outline`, in pixels.
- **Glass:** `Render3DMaterial.Glass`; `Roughness` makes it cloudy, `Thickness` and `Ior` bend more, the colour `Deep` tints its inside.
- **Water:** `Render3DMaterial.Water` on a plane with many parts (`render3d_mesh_create_plane`'s last argument). `WaveHeight`, `WaveLength`, `WaveSpeed`; `Transmission` says how clear it is, the colour `Deep` what you see when you look straight down.
- **Blur:** `Render3DView.Blur`, the whole picture, for menus. `FocusBlur` and `FocusDistance` for a camera's depth of field.

## Full screen and a window that changes its size

```gml
// Create event
window_enable_borderless_fullscreen(true);
display_set_gui_maximise(1, 1, 0, 0);          // the GUI covers the whole window, pixel for pixel

// Step event
if (keyboard_check_pressed(vk_f11)) window_set_fullscreen(!window_get_fullscreen());
var _w = window_get_width(), _h = window_get_height();
if (_w > 0 && _h > 0 && (_w != render3d_view_get_width(view) || _h != render3d_view_get_height(view))) render3d_view_set_size(view, _w, _h);

// Draw GUI event
render3d_view_draw(view, 0, 0, display_get_gui_width(), display_get_gui_height());
```

- **Windows needs the first line.** Without it `window_set_fullscreen(true)` asks for the whole screen for the game alone, and Windows refuses that when the window is not in front. GameMaker (2024.14) does not notice: the window loses its frame, stays small, and shows a squashed picture. It does the same in a game without this extension.
- A view of a new size makes new pictures inside, so change it when the window has its size, not at every step while somebody pulls at its corner.
- A 4K screen has 9 times the pixels of 1280 x 720. Draw a smaller view stretched, or lower `Render3DView.Scale`, if it gets slow.

## The first picture

Filament makes its shaders when they are first used. `render3d_prepare(callback)` does it for everything in the scene while you show a loading picture. Android keeps the finished shaders for the next start, if the phone's graphics driver can give them out.
