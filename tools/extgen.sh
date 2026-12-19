#!/bin/bash
# Regenerates the glue code after a change of the API: tools/make_spec.py -> extgen (on a Mac) -> back here.
# Usage: extgen.sh <ssh name of the Mac with ~/tools/extgen>
set -e
cd "$(dirname "$0")/.."
python tools/make_spec.py
python tools/gen_project.py
M=${1:?ssh name of the Mac}
E=source/GMRender3D_gml/extensions/GMRender3D
tar cf - --exclude=out --exclude=third_party --exclude=src --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' --exclude='*.a' $E source/GMRender3D_gml/scripts source/GMRender3D_gml/extensions/ExtensionCore \
  | ssh "$M" 'mkdir -p ~/gmx/gmrender3d_gen/docs && cd ~/gmx/gmrender3d_gen && rm -rf source && tar xf - && cd '$E'/source && mkdir -p src third_party && ~/tools/extgen/extgen --config config.json 2>&1 | tail -15 >&2 && cd ~/gmx/gmrender3d_gen && tar cf - --exclude=src/CMakeLists.txt --exclude=third_party --exclude=src source' | tar xf -
# our changes to what extgen writes
python tools/patch_after_extgen.py
