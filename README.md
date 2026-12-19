# GMRender3D

3D scenes for GameMaker, drawn by [Google Filament](https://github.com/google/filament) 1.81.2 or by GameMaker's own shaders. One set of functions, `render3d_...`, and one switch between the two.

![The demo's room, drawn by Filament](docs/pictures/windows_filament_room.jpg)

- **Scenes:** .glb and .gltf models with their pictures, copies of them, parents and children, real-world (PBR) materials, skeletons, shape keys, clips that fade into each other, rays and picking.
- **Light:** sun, lamps and spots with shadows, and a sky from a picture or three colours. Every new scene has a small sky of its own.
- **Camera:** place, target, angle; from the scene to the screen and back.
- **Effects:** smooth edges, bloom, tone curves, fog, dark corners, depth of field, reflections, blur, toon, outlines, glass, water. Four quality levels that **you** choose: nothing ever changes by itself.
- **Many objects** are moved by native code, from one buffer or by themselves.
- **Works with** scenes saved by GMBlender, and poses and bodies of GMOzz and GMJolt. None of them is needed.

```gml
// Create
render3d_init();                                         // or render3d_init(Render3DPath.Light)
scene = render3d_scene_create();
fox = render3d_node_create_model(scene, render3d_model_load("fox.glb"));
render3d_anim_play(fox, 0, true, 1, 0);
view = render3d_view_create(scene, 1280, 720);
render3d_view_set_camera(view, 2, 4, 2, 0, 0, 0.5);      // from, to. z goes up, lengths are metres

// Step
render3d_update(delta_time / 1000000);

// Draw
render3d_view_draw(view, 0, 0);
```

The [guide](docs/GUIDE.md) explains the rest. [docs/TRIAL.md](docs/TRIAL.md) is the comparison that led to Filament.

## The two paths

| | Filament | Light |
|---|---|---|
| Runs on | Windows, Apple Silicon Macs, Linux, Android, iOS | everywhere, also HTML5 and Intel Macs |
| Delay | 1 frame, or 0 with `Render3DView.Delay` (slower) | none |
| Suns | several | one |
| Lamps that reach one thing | many | the 8 strongest |
| Shadows | every light; 1 to 4 pictures for a sun | one picture: the sun, or without a sun the strongest spot |
| Reflections of the scene, real edges (2x, 4x), smoothing over frames | yes | no |
| Bones | 256 each | 60 in the shader; more are moved by the processor, slower |

Both have all the other effects. In the test room their pictures differ by 3 of 255 on average. Cloudy glass is a little darker on Filament.

## What it can't do

- **Filament's picture is one frame late.** `render3d_view_set(view, Render3DView.Delay, 0)` takes that away, but the game then waits for the graphics card in every frame.
- **Sprites can't stand inside the 3D scene.** What GameMaker draws is before or behind the whole picture. Make a texture from a surface and put it on a plane instead.
- **The first picture takes longer:** Filament prepares its shaders then. `render3d_prepare` does it behind a loading picture.
- Glass and see-through things cast full shadows.
- **iPhone and Android, Filament, with `FocusBlur` on:** only light brighter than 8 times white glows (`Bloom`); without `FocusBlur` it is everything brighter than white.
- Low quality on the light path: glass shows only the sky.

## Status

2026-12-19. The self-test runs on both paths: numbers, files, handles, and pictures checked by their pixels.

| | Passed, failed | How it ran | Not tried |
|---|---|---|---|
| Windows x64 | 752, 0 | Intel HD 630, Direct3D 11 and Vulkan | AMD cards. NVIDIA only in the trial |
| macOS | 752, 0 | Apple M1 | Intel Macs: light path only, built, never run |
| Linux x64 | 752, 0 | Ubuntu 24.04 virtual machine, drawn by the processor; see below | a real graphics card |
| Android | 752, 0 | Android 15 emulator, arm64 | a real phone; the 32-bit and x86_64 libraries are only built |
| iOS 15 and later | 752, 0 | the simulator (745 in one run, the last 7 checks in a second one) | this version on a real iPhone; the trial's ran on an iPhone 13 |
| HTML5 (light path) | 323, 0 | Edge, drawn by the processor | Firefox, Safari, phones |

All in GameMaker's VM, runtime 2024.14.4.268; YYC was not tried.

**Speed** of this version was not measured yet, as the computers were busy. In the [trial](docs/TRIAL.md) Filament drew the room at 60 fps on an iPhone 13, GameMaker's shaders at 34.

**Linux in VirtualBox, with its virtual graphics card:** Filament's pictures are partly black there (63 of the checks fail), and the cause is not known. The light path is right, and Filament is too with `LIBGL_ALWAYS_SOFTWARE=1`. Try a real Linux graphics card before a game relies on Filament there; `render3d_init(Render3DPath.Light)` is the safe choice until then.

**iOS simulator, light path:** large triangles that go over the edge of the picture can be missing there. It is the simulator's own software drawing: Windows, macOS, Linux, Android and the browser show them, and so did the trial's shaders on a real iPhone.

**Size:** the library adds 4 to 6 MB for each platform and processor, on HTML5 188 KB (gzipped).

## Files to copy

The extensions `GMRender3D` and `ExtensionCore`, the scripts `GMRender3D_API`, `GMRender3D_Tools`, `GMRender3D_Light`, `ExtensionCore_api` and `ExtensionCore_exports`, and the shaders `shd_render3d_...`. The shaders are needed on Filament too: they show its picture.

## Demo and tests

[source/GMRender3D_gml/GMRender3D.yyp](source/GMRender3D_gml/GMRender3D.yyp): a room with a fox that walks, light and quality settings, all materials, a night scene, and many moving objects. One button changes the path.

`GMRENDER3D_AUTOTEST=1`, the argument `-autotest`, or `?autotest=1` in a browser runs the self-test on both paths, writes a log and pictures to the save folder, and quits. The log ends with `RESULT=PASS` or `RESULT=FAIL`. The picture checks (black, upside down, mirrored, wrong colours) are also run on deliberately broken pictures, and must fail there.

## Building the libraries

Only for changes: the compiled libraries are in the repository. Unpack [Filament's releases](https://github.com/google/filament/releases/tag/v1.81.2) and set `FILAMENT_DIR` to one; the scripts are in [tools](tools).
Functions are described in `tools/make_spec.py`, then `tools/extgen.sh` writes the glue.

## Licence

Free, also in games you sell: show "Uses GMRender3D by Kaguva Games" in the credits ([LICENSE](LICENSE)). Filament is Apache 2.0; [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) has its text and those of the libraries in it. Give both files with your game.
