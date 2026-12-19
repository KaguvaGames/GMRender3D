"""Writes LICENSE-THIRD-PARTY.txt: the licences of everything inside the extension's libraries.
Usage: make_notices.py <folder of Filament's release> <folder with the licence files of Filament v1.81.2's third_party>"""
import pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parents[1]
F, L = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
TP = ROOT / 'source/GMRender3D_gml/extensions/GMRender3D/source/third_party'
def text(p): return p.read_text(encoding='utf-8', errors='replace').replace('\r', '').strip()
def between(p, a, b):
    t = text(p)
    i = t.index(a)
    return '\n'.join(x.lstrip('/ ').rstrip() if x.startswith('//') else x for x in t[i:t.index(b, i) + len(b)].split('\n'))
tone = between(L / 'ToneMapper.cpp', '// MIT License', 'SOFTWARE.')
stb = text(next(TP.rglob('stb_image.h')))
cg = text(next(TP.rglob('cgltf.h')))
fx = text(L / 'fxaa.fs')
fxaa = '\n'.join(x.strip() for x in (fx[fx.index('G3D version of FXAA'):fx.index('*/')] + '\n' + fx[fx.index('COPYRIGHT (C) 2010'):fx.index('DAMAGES.\n') + 8]).split('\n'))
APACHE = 'Licensed under the Apache License, Version 2.0. Its text is the one given for Google Filament above.'
parts = [
    ('Google Filament v1.81.2', 'https://github.com/google/filament', 'Copyright (C) The Android Open Source Project\n\n' + text(F / 'LICENSE')),
    ('Abseil (inside Filament)', 'https://github.com/abseil/abseil-cpp', 'Copyright The Abseil Authors\n' + APACHE),
    ('Perfetto (inside Filament)', 'https://github.com/google/perfetto', 'Copyright (c) The Android Open Source Project\n' + APACHE),
    ('Vulkan headers', 'https://github.com/KhronosGroup/Vulkan-Headers', 'Copyright The Khronos Group Inc.\n' + APACHE),
    ('robin-map (inside Filament)', 'https://github.com/Tessil/robin-map', text(L / 'robin-map_LICENSE')),
    ('smol-v (inside Filament)', 'https://github.com/aras-p/smol-v', text(L / 'smol-v_LICENSE')),
    ('SPIR-V headers (inside Filament)', 'https://github.com/KhronosGroup/SPIRV-Headers', text(L / 'spirv-headers_LICENSE')),
    ('Vulkan Memory Allocator (inside Filament)', 'https://github.com/GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator', text(L / 'vkmemalloc_LICENSE.txt')),
    ('Zstandard (inside Filament)', 'https://github.com/facebook/zstd', text(L / 'zstd_LICENSE')),
    ('meshoptimizer (inside Filament)', 'https://github.com/zeux/meshoptimizer', text(L / 'meshoptimizer_LICENSE')),
    ('MikkTSpace (inside Filament)', 'http://www.mikktspace.com', '\n'.join(x.strip(' *') for x in between(L / 'mikk.c', 'Copyright (C) 2011', 'source distribution.').split('\n'))),
    ('FidelityFX Super Resolution 1 (inside Filament)', 'https://github.com/GPUOpen-Effects/FidelityFX-FSR', text(L / 'fsr.txt')),
    ('Snapdragon Game Super Resolution (inside Filament)', 'https://github.com/SnapdragonStudios/snapdragon-gsr', text(L / 'sgsr.txt')),
    ('FXAA (inside Filament)', 'https://github.com/NVIDIAGameWorks/GraphicsSamples', fxaa),
    ('GT7 tone mapping (inside Filament)', 'https://blog.selfshadow.com/publications/s2025-shading-course/', tone),
    ('cgltf 1.15', 'https://github.com/jkuhlmann/cgltf', cg[cg.rindex('Copyright (c)'):].rstrip('*/ \n')),
    ('stb_image', 'https://github.com/nothings/stb', stb[stb.rindex('ALTERNATIVE A'):].rstrip('*/ \n')),
]
out = 'What is inside GMRender3D, and its licences\n==========================================\n'
for n, u, t in parts:
    out += f'\n\n==== {n}\n{u}\n\n{t}\n'
(ROOT / 'LICENSE-THIRD-PARTY.txt').write_text(out, encoding='utf-8', newline='\n')
print(len(out), 'bytes')
