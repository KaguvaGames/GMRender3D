# Hand-over notes

- **One core, two painters.** `src/core` keeps scenes, models, animation, rays and cameras. `src/filament` draws with Filament; `src/core/r3_light.cpp` prepares the data that `scripts/GMRender3D_Light` draws with GameMaker's shaders.
- **Written by tools, never by hand:** `spec.gmidl` and `r3_params.h` (`tools/make_spec.py`), the glue (`tools/extgen.sh`, which also runs the patches after it), the demo's shaders and project files (`tools/gen_project.py`, from `source/shaders`), the licence file (`tools/make_notices.py`).
- **Sharing Filament's picture** (`r3_share.h`): Windows Vulkan -> Direct3D 11 with a keyed mutex; Apple Metal -> CVPixelBuffer -> OpenGL (ES); Android and Linux a second OpenGL context that shares textures.

## Traps that cost time

- **Mac and Android, Low quality:** every 4th picture was scrambled (Mac) or empty (Mali-G715 on a Pixel 9, found 2026-12-22 by logging each slot) when Filament did the colours as a part of the first drawing. `noSubpasses()` turns that off on Apple and on the OpenGL path (Android, Linux). Filament knows the setting `d.renderer.disable_subpasses` only after the first renderer was made. The test "frames stay the same" finds it.
- **Phones, FocusBlur with Bloom:** most of the picture was white. Filament's blur adds up pixels in half precision (65504 at most), and a shiny highlight went over it. `GView::dim` draws the scene 8 times darker and the colour step makes up for it. The test "a blurred highlight" finds it: without the cure it fails at 3 m, not at 2 or 4 m, so it tries several distances. The fault was first seen by looking at the simulator's pictures: all checks had passed.
- **Filament's camera** limits the sensitivity to 10 and more, so darker pictures need the shutter time.
- **iOS builds:** `r3_ios_framework.sh` builds the part with Filament; `r3_ios_build.sh` only puts the finished one into the app.
- **HTML5:** `buffer_set_surface` reads only from offset 0, and later than it is called: every picture needs a buffer of its own. The test "a picture pixel by pixel" finds it.
- **HTML5:** bytes that an extension wrote do not count as used (`buffer_set_used_size`). Making a surface or sprite between `shader_set` and the drawing loses the shader's values. `shader_get_name` is empty.
- **Apple graphics:** `atan(0, 0)` is not a number: floors were black.
- **OpenGL:** depth packed into 4 bytes needs exact steps (`floor`), or shadows get dark lines.
- **Corners at sharp edges** have several normals. Outlines use the mean one (`evenNormals`), or the line tears.
- **Real phones calculate in half precision** where a shader allows it; simulators, emulators and desktops never do. A colour straight from `texture2D` has low precision, also in the middle of a formula: the light path's shadow depth became "not a number", and on the iPhone there was no shadow, or only shadow. Put the colour into a variable first. Only a real phone finds this.
- **A view's new pictures (2026-12-19):** a new size, a new `Scale` or a background that becomes see-through makes a new `Target`. Its frames start later than the view's, so waiting for an earlier one froze the game for 30 s at each change (Windows, Linux, Android; never on Apple). `GView::first` and `last` say which frames can arrive. The test "a view changes size" finds it. An older test had shown it for a day: "every setting" took 62 to 72 s with Filament and 1 to 7 s on the light path, and all its checks passed. **Look at the times in the log too.**
- **A plain background is part of the scene in Filament** (a skybox): it has to be made again when the view's colour changes (`GScene::back`). Before 2026-12-19 a new colour after the first picture did nothing.
- **Full screen on Windows (2026-12-20):** the small window with a squashed picture is GameMaker's fault. Measured with 8 runs (window in front or not, borderless or not, without render3d, light path, Filament): only "not in front, not borderless" fails, also without any `render3d_*` call. The way round it is in the guide. The test "full screen and back" measures a ball in the window. A game started by a script is never in front, so it fails there without the borderless line.
- **Compiled shaders on Android (2026-12-20):** Filament keeps nothing by itself; it asks `Platform::setBlobFunc`. `gl/r3_kept_shaders.h` puts them into the app's cache folder. The log (tag `GMRender3D`) says at each start how many there are, or why none are kept. The emulator's driver has no format for them (`GL_NUM_PROGRAM_BINARY_FORMATS` is 0), so this can only be seen on a real phone: on a Pixel 9 (2026-12-22) the second start used 64 kept shaders, 1445 KB. Tried on 2026-12-20 with a trial build for Linux (Mesa, not shipped): 61 files after the first start, used 105 times in the second, 1098/0 both times.
- **A lamp's shadow offset grows with the distance:** stripes otherwise (`shadow_at` in `light.glsl`). The test "no stripes on the floor" finds it.
- **iOS simulator:** no depth comparison in samplers, no 2x edges, and its OpenGL ES loses triangles that cross the picture's edge with one corner outside.

## Prove a test

Windows: `r3_task.ps1 -Only a_view_changes_size -Dll <another GMRender3D.dll>` runs the last build again with another library, one without the fix for example. Mac: `ONLY="a view changes size" bash tools/mac/r3_mac_run.sh`.

## Open

- Linux virtual machine, light path, software drawing: one call in "a view changes size" took 2.3 s in one run of 2026-12-20, 0.5 s in the next. Not explained; the PC was busy. The test logs its slowest call.
- A real Android phone: the list is in the README under "Not tried".
- Speed on other platforms: start the demo with `GMRENDER3D_SPEED=1`, the results are in `gmrender3d_speed_log.txt`; `GMRENDER3D_SPEED=2` measures `render3d_prepare`.
- Reflections take about 35 ms a picture on an iPhone 13 (Filament's setting: 10 m, every 2nd pixel). Longer steps or a shorter way would be faster.
- Linux: Filament's pictures are partly black on VirtualBox's virtual graphics card (SVGA3D, OpenGL 4.1), right when the processor draws. Either that card or `gl/r3_share_gl.cpp`; a real card will tell.
- Light path: models with more than 60 bones can have torn outlines at sharp edges when they have no tangents.
