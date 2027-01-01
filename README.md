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

## When to use it

**A good choice for:**

- 3D games that need real-looking materials, shadows, glass, fog and glow without writing the shaders yourself.
- Scenes with many moving things: 4,000 moving objects ran at 45 to 60 fps on an iPhone 13 at medium quality.
- Showing .glb models with their animations, lights and camera from one set of functions.

**Better with something else:**

- A few simple 3D shapes or a flat retro look: vertex_submit with a small shader of your own is lighter (this adds 4 to 6 MB).
- 2D sprites that stand inside a 3D world: they can only be drawn before or behind the picture, so use GameMaker's own 3D drawing.
- Web games that need the best picture: browsers only get the simpler drawing path, with one sun and no scene reflections.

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
- **Full screen on Windows:** call `window_enable_borderless_fullscreen(true)` first, or GameMaker can show a small window with a squashed picture. It does that in any game: see [the guide](docs/GUIDE.md).
- **The first picture takes longer:** Filament prepares its shaders then. `render3d_prepare` does it behind a loading picture.
- Glass and see-through things cast full shadows.
- **iPhone and Android, Filament, with `FocusBlur` on:** only light brighter than 8 times white glows (`Bloom`); without `FocusBlur` it is everything brighter than white.
- Low quality on the light path: glass shows only the sky.

## Status

2026-12-22. The self-test runs on both paths: numbers, files, handles, and pictures checked by their pixels. Windows, macOS and Linux have more checks than phones: they also go to full screen and back.

| | Passed, failed | How it ran | Not tried |
|---|---|---|---|
| Windows x64 | 1098, 0 | Intel HD 630, Direct3D 11 and Vulkan; again on 2026-12-31 with the villa pages | AMD cards. NVIDIA only in the trial |
| macOS | 1098, 0 | Apple M1; again on 2026-12-31 with the villa pages | Intel Macs: light path only, built, never run |
| Linux x64 | 1098, 0 | Ubuntu 24.04 virtual machine, drawn by the processor; see below | a real graphics card |
| Android | 1008, 0 | a real Pixel 9 (Mali-G715, OpenGL ES, Android 17) and the Android 15 emulator, arm64 | other phones; the 32-bit and x86_64 libraries are only built |
| iOS 15 and later | 1008, 0 | a real iPhone 13, Metal | other iPhones, iPads |
| HTML5 (light path) | 450, 0 | Edge, drawn by the processor | Firefox, Safari, phones |

All in GameMaker's VM, runtime 2024.14.4.268; YYC was not tried.

**Speed on a real iPhone 13**, the demo's room, pictures of 1280 x 720, at most 60 fps. The milliseconds are for one picture, found by making it several times in each frame; two runs of two rounds each.

| Quality | Filament | Light path |
|---|---|---|
| Low | 60 fps, 3 ms | 60 fps, 6 ms |
| Medium | 60 fps, 6 ms | 60 fps, 8 ms |
| High | 60 fps, 8 ms | 60 fps, 12 ms |
| Ultra | **12 to 15 fps**, 68 to 83 ms | 60 fps, 14 ms |
| 1000 moving objects, Medium | 60 fps | 60 fps; 14 fps in one of three runs, not explained |
| 4000 moving objects, Medium | 60, 60 and 45 fps | 23 to 29 fps |

- **Ultra on phones: turn `Reflections` off.** They alone take Filament from 60 to 23 fps. High with 4 samples, with the best dark corners, or with focus blur stays at 60 (13 to 22, 17 and 12 ms), each alone; Ultra without reflections, which is the first two together, was not measured. The light path has no reflections.
- **First picture** on the iPhone after installing, Filament: about 2 seconds; 20 to 50 ms once the phone has the shaders. `render3d_prepare` took 4 seconds, as it makes more kinds of them, and then the first picture did not wait. It moves the wait behind a loading picture, it does not shorten it. Light path: 0.4 seconds.
- The phone gets warm: later rounds were up to 20% slower. How warm was not measured.

**First picture on Android, Filament:** since 2026-12-20 the extension keeps the compiled shaders in the app's cache folder, so that later starts need not compile them again. Before that it kept nothing itself.

- **On a Pixel 9 it works:** the first start kept 0, the second used 64 compiled shaders (1.4 MB) from the first. How much time that saves was not measured.
- **The emulator cannot keep them:** its graphics driver does not give compiled shaders out. A large level took 21 to 25 seconds to its first picture there, at every start, and still will.
- The device's log (tag `GMRender3D`) says at each start how many are kept, or why none are.

The other platforms were not measured, as the computers were busy.

**Linux in VirtualBox, with its virtual graphics card:** Filament's pictures are partly black there (63 of the checks fail), and the cause is not known. The light path is right, and Filament is too with `LIBGL_ALWAYS_SOFTWARE=1`. Try a real Linux graphics card before a game relies on Filament there; `render3d_init(Render3DPath.Light)` is the safe choice until then.

**iOS simulator, light path:** large triangles that go over the edge of the picture can be missing there. It is the simulator's own software drawing: Windows, macOS, Linux, Android and the browser show them, and so does a real iPhone.

**Size:** the library adds 4 to 6 MB for each platform and processor, on HTML5 188 KB (gzipped).

## Files to copy

The extensions `GMRender3D` and `ExtensionCore`, the scripts `GMRender3D_API`, `GMRender3D_Tools`, `GMRender3D_Light`, `ExtensionCore_api` and `ExtensionCore_exports`, and the shaders `shd_render3d_...`. The shaders are needed on Filament too: they show its picture.

## Demo and tests

[source/GMRender3D_gml/GMRender3D.yyp](source/GMRender3D_gml/GMRender3D.yyp): a room with a fox that walks, light and quality settings, all materials, a night scene, and many moving objects. One button changes the path.

Its first page is a villa in the hills with eight shows: a flight over it, day and night, one statue in six materials, 40 coloured lamps, moving shadows, a mirror floor, a crowd of dancing robots, and 3,000 lanterns in the sky. Keys 1 to 8 or the buttons change the show; drag or press an arrow key to look around yourself. The villa's files (`datafiles/villa`, 39 MB, [credits](source/GMRender3D_gml/datafiles/villa/credits.txt)) belong to the demo: your game does not need them.

![The villa: the courtyard, 40 lamps, the mirror floor and the dancing robots](docs/pictures/villa.jpg)

`bash tools/mac/r3_film.sh` films a show on a Mac, picture by picture, 1/60 s each. A film is therefore smooth, also where the demo itself is not: it says nothing about speed.

`GMRENDER3D_AUTOTEST=1`, the argument `-autotest`, or `?autotest=1` in a browser runs the self-test on both paths, writes a log and pictures to the save folder, and quits. The log ends with `RESULT=PASS` or `RESULT=FAIL`. The picture checks (black, upside down, mirrored, wrong colours) are also run on deliberately broken pictures, and must fail there.

## Building the libraries

Only for changes: the compiled libraries are in the repository. Unpack [Filament's releases](https://github.com/google/filament/releases/tag/v1.81.2) and set `FILAMENT_DIR` to one; the scripts are in [tools](tools).
Functions are described in `tools/make_spec.py`, then `tools/extgen.sh` writes the glue.

## Support

GMRender3D is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

Free, also in games you sell: show "Uses GMRender3D by Kaguva" in the credits ([LICENSE](LICENSE)). Filament is Apache 2.0; [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) has its text and those of the libraries in it. Give both files with your game.
