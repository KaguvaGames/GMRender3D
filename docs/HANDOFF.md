# Hand-over notes

- **One core, two painters.** `src/core` keeps scenes, models, animation, rays and cameras. `src/filament` draws with Filament; `src/core/r3_light.cpp` prepares the data that `scripts/GMRender3D_Light` draws with GameMaker's shaders.
- **Written by tools, never by hand:** `spec.gmidl` and `r3_params.h` (`tools/make_spec.py`), the glue (`tools/extgen.sh`, which also runs the patches after it), the demo's shaders and project files (`tools/gen_project.py`, from `source/shaders`), the licence file (`tools/make_notices.py`).
- **Sharing Filament's picture** (`r3_share.h`): Windows Vulkan -> Direct3D 11 with a keyed mutex; Apple Metal -> CVPixelBuffer -> OpenGL (ES); Android and Linux a second OpenGL context that shares textures.

## Traps that cost time

- **Mac, Low quality:** every 4th picture was scrambled when Filament did the colours as a part of the first drawing. `noSubpasses()` turns that off on Apple. Filament knows the setting `d.renderer.disable_subpasses` only after the first renderer was made. The test "frames stay the same" finds it.
- **Phones, FocusBlur with Bloom:** most of the picture was white. Filament's blur adds up pixels in half precision (65504 at most), and a shiny highlight went over it. `GView::dim` draws the scene 8 times darker and the colour step makes up for it. The test "a blurred highlight" finds it: without the cure it fails at 3 m, not at 2 or 4 m, so it tries several distances. The fault was first seen by looking at the simulator's pictures: all checks had passed.
- **Filament's camera** limits the sensitivity to 10 and more, so darker pictures need the shutter time.
- **iOS builds:** `r3_ios_framework.sh` builds the part with Filament; `r3_ios_build.sh` only puts the finished one into the app.
- **HTML5:** `buffer_set_surface` reads only from offset 0, and later than it is called: every picture needs a buffer of its own. The test "a picture pixel by pixel" finds it.
- **HTML5:** bytes that an extension wrote do not count as used (`buffer_set_used_size`). Making a surface or sprite between `shader_set` and the drawing loses the shader's values. `shader_get_name` is empty.
- **Apple graphics:** `atan(0, 0)` is not a number: floors were black.
- **OpenGL:** depth packed into 4 bytes needs exact steps (`floor`), or shadows get dark lines.
- **Corners at sharp edges** have several normals. Outlines use the mean one (`evenNormals`), or the line tears.
- **Real phones calculate in half precision** where a shader allows it; simulators, emulators and desktops never do. A colour straight from `texture2D` has low precision, also in the middle of a formula: the light path's shadow depth became "not a number", and on the iPhone there was no shadow, or only shadow. Put the colour into a variable first. Only a real phone finds this.
- **A lamp's shadow offset grows with the distance:** stripes otherwise (`shadow_at` in `light.glsl`). The test "no stripes on the floor" finds it.
- **iOS simulator:** no depth comparison in samplers, no 2x edges, and its OpenGL ES loses triangles that cross the picture's edge with one corner outside.

## Open

- A real Android phone: the list is in the README under "Not tried".
- Speed on other platforms: start the demo with `GMRENDER3D_SPEED=1`, the results are in `gmrender3d_speed_log.txt`; `GMRENDER3D_SPEED=2` measures `render3d_prepare`.
- Reflections take about 35 ms a picture on an iPhone 13 (Filament's setting: 10 m, every 2nd pixel). Longer steps or a shorter way would be faster.
- Linux: Filament's pictures are partly black on VirtualBox's virtual graphics card (SVGA3D, OpenGL 4.1), right when the processor draws. Either that card or `gl/r3_share_gl.cpp`; a real card will tell.
- Light path: models with more than 60 bones can have torn outlines at sharp edges when they have no tangents.
