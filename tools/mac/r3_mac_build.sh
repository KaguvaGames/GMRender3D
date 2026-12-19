#!/bin/bash
# Mac: builds libGMRender3D.dylib: for Apple's processors with Filament, for Intel ones with the light path only
# (Google's release has no Intel libraries).      FILAMENT_DIR=<unpacked Mac release> bash tools/mac/r3_mac_build.sh
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; E="$ROOT/source/GMRender3D_gml/extensions/GMRender3D"; F="${FILAMENT_DIR:?}"
export PATH="$HOME/tools/bin:$PATH"; O="${TMPDIR:-/tmp}/gmrender3d_mac"; rm -rf "${O:?}"; mkdir -p "$O"
for a in arm64 x86_64; do
  if [ $a = arm64 ]; then export FILAMENT_DIR="$F"; else unset FILAMENT_DIR; fi
  (cd "$E/source" && cmake --preset macos-release -B "$O/$a" -DCMAKE_OSX_ARCHITECTURES=$a > "$O/$a.log" 2>&1 && cmake --build "$O/$a" >> "$O/$a.log" 2>&1) \
    || { echo "BUILD FAILED ($a)"; grep -E "error|Undefined|referenced" "$O/$a.log" | head -20; tail -5 "$O/$a.log"; exit 1; }
  f=$(find "$O/$a" -name libGMRender3D.dylib | head -1); [ -n "$f" ] || f="$E/libGMRender3D.dylib"; cp "$f" "$O/$a.dylib"
done
lipo -create "$O/arm64.dylib" "$O/x86_64.dylib" -output "$E/libGMRender3D.dylib"; codesign -f -s - "$E/libGMRender3D.dylib" 2>/dev/null
lipo -info "$E/libGMRender3D.dylib"; ls -l "$E/libGMRender3D.dylib"; vtool -show-build "$O/arm64.dylib" | grep -E "minos"
echo "functions: $(nm -gU "$O/arm64.dylib" | grep -c EXT_NATIVE) $(nm -gU "$O/x86_64.dylib" | grep -c EXT_NATIVE), other: $(nm -gU "$O/arm64.dylib" | grep -vc EXT_NATIVE || true)"
echo "paths: $(strings -a "$E/libGMRender3D.dylib" | grep -c "$HOME" || true)"
