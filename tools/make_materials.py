#!/usr/bin/env python3
"""Compiles src/filament/materials with Filament's matc on this computer, for a build elsewhere (src/CMakeLists.txt takes the
folder as R3_MATERIALS_DIR). Filament's Linux matc needs a newer Ubuntu than the one the library is made on.
   python tools/make_materials.py <matc> <opengl|vulkan|metal> <desktop|mobile> <output folder>"""
import pathlib, re, subprocess, sys
S = pathlib.Path(__file__).resolve().parents[1] / 'source/GMRender3D_gml/extensions/GMRender3D/source/src'
matc, api, shaders, out = sys.argv[1], sys.argv[2], sys.argv[3], pathlib.Path(sys.argv[4]).resolve()
v = dict(re.findall(r'^\s*set\((_ssr|_bend|LOOK_\w+|LOOKS)\s+(.*)\)\s*$', (S / 'CMakeLists.txt').read_text(encoding='utf-8'), re.M))
out.mkdir(parents=True, exist_ok=True)
h, t = '#pragma once\n#include <cstddef>\n#include <cstdint>\nnamespace r3\n{\n', ''
for l in v['LOOKS'].split():
    a = re.sub(r'\$\{(\w+)\}', lambda m: v[m.group(1)], v.get('LOOK_' + l, '')).split()
    subprocess.run([matc, '-a', api, '-p', shaders, '-f', 'header', '-Pname=' + l, *a, '-o', str(out / (l + '.inc')), 'surface.mat'], cwd=S / 'filament/materials', check=True)
    h += f'inline const std::uint8_t kMat_{l}[] = {{\n#include "{l}.inc"\n}};\n'
    t += f'    {{kMat_{l}, sizeof kMat_{l}}},\n'
(out / 'r3_materials.h').write_text(h + 'struct MaterialData { const void* data; std::size_t size; };\ninline const MaterialData kMaterialData[] = {\n' + t + '};\n}  // namespace r3\n', newline='\n')
print('materials:', out)
