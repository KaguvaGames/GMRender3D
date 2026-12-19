#!/bin/bash
# Builds libGMRender3D.so on Ubuntu, inside the 22.04 area (jammy), so it loads on 22.04 and newer.
# FILAMENT_DIR: the unpacked Linux release. Needs clang 15, libc++-15-dev, libc++abi-15-dev, libgl-dev, libx11-dev there.
cd ~/Github/GMRender3D/source/GMRender3D_gml/extensions/GMRender3D/source || exit 1
export FILAMENT_DIR="${FILAMENT_DIR:-$HOME/filament/filament}"
export R3_MATERIALS_DIR="${R3_MATERIALS_DIR:-$HOME/filament/materials}"   # tools/make_materials.py <matc> opengl desktop <folder>
rm -rf out
jammy cmake --preset linux-clang-x64-release -DCMAKE_C_COMPILER=clang-15 -DCMAKE_CXX_COMPILER=clang++-15 2>&1 | tail -5
jammy cmake --build --preset linux-clang-x64-release -j 3 > ~/gmrender3d_build.log 2>&1; echo "build exit $?"
grep -E "warning|error|undefined" ~/gmrender3d_build.log | sort | uniq -c | head -30
tail -2 ~/gmrender3d_build.log
ls -l ../*.so && ldd ../*.so
objdump -T ../*.so | grep -oE "(GLIBC|GLIBCXX|CXXABI)_[0-9.]+" | sort -Vu | tail -4
objdump -T ../*.so | grep -c "__EXT_NATIVE__"
objdump -T ../*.so | grep -v "UND\|__EXT_NATIVE__" | head
