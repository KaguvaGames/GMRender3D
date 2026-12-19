#!/bin/bash
# Compiles src/core (the light path, no Filament) to WebAssembly on the Mac (emsdk 4.0.15) and makes GMRender3D.js here.
# From the laptop, Git Bash.
set -e -o pipefail
cd "$(dirname "$0")/../.."
tar -C source/GMRender3D_gml/extensions/GMRender3D/source -cf - src/core code_gen third_party/cgltf third_party/stb \
  | ssh macmini 'rm -rf /tmp/gmrender3d_wasm && mkdir -p /tmp/gmrender3d_wasm/s /tmp/gmrender3d_wasm/o && tar -C /tmp/gmrender3d_wasm/s -xf -'
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=/tmp/gmrender3d_wasm/s; cd /tmp/gmrender3d_wasm/o
INC="-I$S/third_party/cgltf -I$S/third_party/stb -I$S -I$S/src -I$S/src/core -I$S/code_gen -I$S/code_gen/core -I$S/code_gen/native"
F="-O2 -DNDEBUG -msimd128 -ffp-contract=off -fno-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections -ffile-prefix-map=$S=."
export INC F
printf '%s\n' $S/src/core/*.cpp $S/src/core/gltf/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++20 $F -Wall -Wextra -Wno-missing-field-initializers -Wno-unused-parameter $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMRender3DInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMRender3D.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=16MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMRender3D.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmrender3d_wasm/o/GMRender3D.wasm _work/web/
python tools/web/make_web.py _work/web/GMRender3D.wasm
python tools/web/make_web.py --yy
