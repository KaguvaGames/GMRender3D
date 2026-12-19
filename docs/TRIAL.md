# GMRender3D trial: how should GameMaker draw 3D?

2026-12-13, GameMaker 2024.14.4.268 (VM builds), Filament 1.81.2.

The same room, models, lights and camera were drawn in two ways:

- **A: GameMaker's own shaders.** GML and surfaces; models come from GMglTF.
- **B: Google Filament.** A native library draws the scene into its own picture, and GameMaker shows that picture.

## Recommendation: B (Filament) as the main path

- The two **look almost the same** here. Looks alone do not decide it.
- **On the iPhone, Filament is about twice as fast**, and 2.7 to 3.5 times as fast with many objects. It holds 60 fps in the room; A gets 34.
- On the Windows PC it is about 1.5 times as fast in the room, and about the same with 2000 objects.
- The risky part, sharing the picture, **works on Windows (NVIDIA and Intel) and on a real iPhone**, with no copy through the processor.
- Filament already has lamp shadows, mirror-like reflections, better edges and large material support. In A each one is new work.
- Keep A as the light version: no library to add, no delay, and normal GameMaker shaders.

Choose A instead if these matter most: the smallest download, HTML5, GameMaker's own drawing mixed inside the 3D scene, or users who write their own shaders in GameMaker.

## Pictures (A left, B right, each 1920 x 1080)

| | Windows PC | iPhone 13 |
|---|---|---|
| View 1 | [pc_1.jpg](pictures/pc_1.jpg) | [iphone_1.jpg](pictures/iphone_1.jpg) |
| View 2 | [pc_2.jpg](pictures/pc_2.jpg) | [iphone_2.jpg](pictures/iphone_2.jpg) |
| View 3 | [pc_3.jpg](pictures/pc_3.jpg) | [iphone_3.jpg](pictures/iphone_3.jpg) |
| 2000 copies | [pc_2000_copies.jpg](pictures/pc_2000_copies.jpg) | [iphone_2000_copies.jpg](pictures/iphone_2000_copies.jpg) |

Filament with every tested effect on: [pc_filament_all_effects.jpg](pictures/pc_filament_all_effects.jpg).

Differences you can see:
- **Glass ball.** A shows a true upside-down view, but its shader is written for balls only. Filament's glass works for any shape and looks blurrier.
- A's lamp bulbs are paler; A's glass ball has no shadow.
- The sky picture is turned a little differently, so the clouds in the gold ball are not in the same place.

## Speed

### Windows PC, GeForce GTX 1050, 1920 x 1080

| Test | A | B |
|---|---|---|
| Room | 70 to 74 fps (about 14 ms) | 106 to 117 fps (about 9 ms) |
| 500 copies, standing still | 47 fps (21.2 ms) | 57 fps (17.4 ms) |
| 2000 copies, standing still | 30 fps (33.1 ms) | 33 fps (30.5 ms) |
| 2000 copies, one draw call each | 17.5 fps (57.2 ms) | not needed: Filament groups them |
| 2000 copies moved by GML every frame | 20 fps (50.4 ms) | 17 fps (60.2 ms) |

In the last row most of the time is GML working out 2000 positions, in both paths. A real extension should move objects in native code.

The room was measured again with the final sharing code (106 fps). The rows with copies and the extra effects were measured before that last change, which costs about 0.5 ms a frame.

"Copies" are avocados. A draws them in groups of 64.

Cost of Filament's extra effects in the room on this card: 4x edges 15 ms a frame, lamp shadows 39 ms, mirror-like reflections 39 ms, everything together 82 ms. They must be settings.

### Windows, Intel HD Graphics 630 (weak built-in chip)

B 7.6 to 7.9 fps, A 4.6 to 8.8 fps (A's runs differ a lot; other programs were open on that PC). Both are too slow at 1080p with these effects. It would need a smaller picture or fewer effects, set by the developer.

### iPhone 13, 1920 x 1080

| Test | A | B |
|---|---|---|
| Room | 34 fps (29 ms) | 56 to 60 fps (the screen's limit is 60) |
| Room drawn twice in each frame | 17.3 fps (58 ms) | 34 to 37 fps (27 to 30 ms) |
| So one picture costs | about 29 ms | about 14 ms |
| 500 copies, standing still | 20 fps (49 ms) | 55 fps (18 ms) |
| 2000 copies, standing still | 10.7 fps (94 ms) | 37 fps (27 ms) |

How to read these numbers:
- **Same pixels.** Both paths draw 1920 x 1080 and GameMaker then scales it to the screen. (The phone's own screen has 2532 x 1170 pixels, about 43% more.)
- **Same kinds of effects:** sun shadow with soft edges, 3 lamps, sky light and reflections, soft corner shadows, glow, tone curve, smooth edges. The code behind them is not the same.
- **Not the same work.** GameMaker's iPhone app uses OpenGL ES 2.0, where a shader can write only one picture at a time. So A draws the scene twice. This is a limit of GameMaker, not a mistake in the test.
- **Little room to spare in B.** At 60 fps Filament's GPU time was 14.5 to 15 ms of the 16.7 ms in a frame. The "drawn twice" test confirms it: about 14 ms a picture. A bigger scene with the same effects would fall below 60 fps.
- Cheaper settings help B: hard-edged shadows 10.9 ms a picture, and also no corner shadows and no glow 9.2 ms.
- **Heat.** iOS reported "normal" heat in the runs where it was recorded (under 90 s each). In an earlier run of about 2 minutes heat was not recorded; at its end A had slowed from 58 to 74 ms and B from 30 to 43 ms, most likely because the phone was getting warm. Long play was not tested.

## Delay, start-up and size

| | A | B |
|---|---|---|
| Delay | none | 1 frame. "No delay" works too: 74 instead of 91 fps on the PC, 45 instead of 60 on the iPhone |
| Showing the picture in GameMaker | - | under 1 ms |
| First picture, PC, after the first run | 0.55 to 0.6 s | 0.55 to 0.6 s |
| First picture, PC, very first run | 0.7 s | 3.5 s (shaders are prepared) |
| First picture, iPhone, each time the test app was started | 0.4 s | 2.8 to 4.3 s |
| Library, Windows | none of its own (GMglTF: 0.7 MB) | 5.8 MB (2.4 MB zipped) |
| Library, iPhone | none of its own (GMglTF's code) | 2.5 MB (1.2 MB zipped) |
| Sky files | 0.5 MB | 3.7 MB, not optimised |
| Own code | about 400 lines of GML, 750 of shaders | about 750 lines of C++, 100 of GML |

B loads glTF models by itself, so it does not need GMglTF for drawing.

If a graphics card cannot share pictures, a plain copy through the processor works. It costs about 2.6 ms on the GTX 1050 PC and 5.5 ms on the Intel chip, and gives 2 frames of delay.

## What was hard

- **Windows:** Filament had to think our shared pictures are a window. The old kind of shared handle gave a black picture on Intel. The newer kind with a lock fixed it, and the result is the same as the plain copy, pixel for pixel.
- **iPhone:** easier than expected, working on the first try. Metal and OpenGL ES read the same memory.
- **A on the iPhone:** no `#extension` lines, one picture per shader, no exact number pictures for depth, and the picture is upside down. Each needed its own code.

## Limits of B to know before choosing

- GameMaker can draw **over** the 3D picture (menus, text), but sprites or GameMaker shaders cannot stand **inside** the 3D scene unless they are given to Filament.
- Own materials need Filament's material tool, not GameMaker's shader editor.
- Windows players need a Vulkan driver. Only Windows 10/11 on two cards and one iPhone were tested. **AMD was not tested.**
- We depend on Filament's updates. Its licence (Apache 2.0) allows commercial use; its text must ship with the extension.

## Work left (estimates, not tested)

| Platform | A | B |
|---|---|---|
| Windows | 1 to 2 weeks to a real extension | 3 to 4 weeks to a real extension |
| iPhone | 2 to 4 days | 3 to 5 days |
| Mac | 2 to 4 days | 3 to 5 days: Metal to OpenGL, the same idea as the iPhone |
| Android | 3 to 5 days | 1 to 2 weeks: many different phones |
| Linux | 1 to 2 days | 1 week: Vulkan to OpenGL |
| HTML5 | 1 week; old WebGL has the iPhone's limits | 2 weeks or more; a second canvas and several MB. Perhaps leave HTML5 to A |

B on Mac, Android, Linux and HTML5 needs more Filament downloads, which must be approved first.

## GMRT, YoYo's new runtime

Public pages (read on 2026-12-13, nothing installed) say it is rebuilt on Google Dawn, and that desktop came first with mobile later. They plan glTF import and a scene tree, but do not confirm shadows, physical materials, compute or native extensions. So there is nothing to build on yet, but a later YoYo 3D system could overlap with this extension. Sources: [GMRT-Beta](https://github.com/YoYoGames/GMRT-Beta), [80.lv](https://80.lv/articles/see-what-s-next-for-gamemaker-in-spring-2026-update).
