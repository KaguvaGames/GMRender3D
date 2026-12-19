#!/bin/bash
# iPhone: builds GMRender3DCore.xcframework (the scenes and Filament, a dynamic framework) into iOSSourceFromMac/GMRender3DCore.zip.
#     FILAMENT_IOS=<unpacked iOS release> FILAMENT_MATC=<bin/matc of the Mac release> bash tools/mac/r3_ios_framework.sh
# Filament is linked here once, so a game needs no linker flags, and nothing of it is visible to other extensions.
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; N=GMRender3DCore
S="$ROOT/source/GMRender3D_gml/extensions/GMRender3D/source"; F="${FILAMENT_IOS:?}"; MATC="${FILAMENT_MATC:?}"
OUT="${TMPDIR:-/tmp}/gmrender3d_ios_framework"; rm -rf "$OUT"; mkdir -p "$OUT/mat"
# the materials, with the same list as src/CMakeLists.txt
perl -e '
  my ($cm, $mat, $out, $matc, $shaders) = @ARGV; open(F, $cm) or die; my $t = join "", <F>;
  my %v; while ($t =~ /^\s*set\((_ssr|_bend|LOOK_\w+|LOOKS)\s+(.*)\)\s*$/mg) { $v{$1} = $2; }
  my ($h, $tab) = ("#pragma once\n#include <cstddef>\n#include <cstdint>\nnamespace r3\n{\n", "");
  for my $l (split " ", $v{LOOKS}) {
    my $a = $v{"LOOK_$l"} // ""; $a =~ s/\$\{(\w+)\}/$v{$1}/g;
    system("cd \"$mat\" && \"$matc\" -a metal -p $shaders -f header -Pname=$l $a -o \"$out/$l.inc\" surface.mat") == 0 or die "matc $l";
    $h .= "inline const std::uint8_t kMat_$l\[] = {\n#include \"$l.inc\"\n};\n"; $tab .= "    {kMat_$l, sizeof kMat_$l},\n"; }
  open(O, ">$out/r3_materials.h"); print O "${h}struct MaterialData { const void* data; std::size_t size; };\ninline const MaterialData kMaterialData[] = {\n$tab};\n}\n";
' "$S/src/CMakeLists.txt" "$S/src/filament/materials" "$OUT/mat" "$MATC" mobile
grep -ohE '__EXT_NATIVE__[A-Za-z0-9_]+\(' "$S/code_gen/native/GMRender3DInternal_exports.h" | tr -d '(' | sort -u | sed 's/^/_/' > "$OUT/exports.txt"
slice() {  # sdk, arch, target, slice of Filament's xcframeworks
  local sdk=$1 arch=$2 target=$3 sl=$4 o="$OUT/o_$1_$2" l=() p=() f a; mkdir -p "$o"
  local cc=(xcrun --sdk "$sdk" clang++ -arch "$arch" -target "$target" -isysroot "$(xcrun --sdk "$sdk" --show-sdk-path)" -O2 -std=c++20 -fobjc-arc
    -ffp-contract=off -ffunction-sections -fdata-sections "-ffile-prefix-map=$S=." "-ffile-prefix-map=$F=filament" "-ffile-prefix-map=$OUT=build" -DNDEBUG -DR3_FILAMENT=1 -DOS_IOS -DEXTGEN_HAS_JNI=0 -DGLES_SILENCE_DEPRECATION
    -I"$S/src" -I"$S/src/core" -I"$S/src/filament" -I"$S/code_gen" -I"$S/code_gen/core" -I"$S/code_gen/native" -I"$S/third_party/cgltf" -I"$S/third_party/stb" -I"$OUT/mat" -isystem "$F/include")
  for f in "$S"/src/core/*.cpp "$S"/src/core/gltf/*.cpp "$S"/src/filament/r3_filament.cpp "$S"/src/filament/apple/* "$S"/code_gen/native/*.cpp "$S"/code_gen/core/*.cpp; do
    "${cc[@]}" -c "$f" -o "$o/$(basename "$f").o" 2> "$o/$(basename "$f").log" &
    p+=($!); [ ${#p[@]} -ge 4 ] && { wait "${p[0]}" || true; p=("${p[@]:1}"); }
  done; wait
  for f in "$o"/*.log; do [ -f "${f%.log}.o" ] || { echo "FAILED ${f##*/}"; grep -E "error" "$f" | head -12; exit 1; }; done
  for a in filament backend filabridge filaflat shaders utils geometry ibl-lite meshoptimizer mikktspace smol-v zstd abseil perfetto; do
    f=$(ls "$F/lib/lib$a.xcframework/$sl/"*.a 2>/dev/null | head -1); [ -n "$f" ] && l+=("$f") || echo "no lib$a"; done
  "${cc[@]}" -dynamiclib "$o"/*.o "${l[@]}" -Wl,-dead_strip -Wl,-exported_symbols_list,"$OUT/exports.txt" -install_name "@rpath/$N.framework/$N" \
    -framework Foundation -framework CoreVideo -framework CoreGraphics -framework Metal -framework MetalKit -framework MetalPerformanceShaders -framework OpenGLES -framework QuartzCore \
    -framework IOSurface -framework UIKit -o "$o/$N" 2> "$o/link.txt" || { grep -v "^ld: warning" "$o/link.txt" | head -30; exit 1; }
  xcrun strip -x "$o/$N"
}
bundle() {  # folder, binary, platform
  local f="$OUT/$1/$N.framework"; mkdir -p "$f"; cp "$2" "$f/$N"; cp "$ROOT/LICENSE-THIRD-PARTY.txt" "$f/"
  cat > "$f/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleExecutable</key><string>$N</string>
<key>CFBundleIdentifier</key><string>com.gamemaker.$N</string>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
<key>CFBundleName</key><string>$N</string>
<key>CFBundlePackageType</key><string>FMWK</string>
<key>CFBundleShortVersionString</key><string>1.0.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleSupportedPlatforms</key><array><string>$3</string></array>
<key>MinimumOSVersion</key><string>15.0</string>
</dict></plist>
P
  plutil -convert binary1 "$f/Info.plist"; codesign -f -s - "$f" 2>/dev/null
}
slice iphoneos arm64 arm64-apple-ios15.0 ios-arm64; bundle device "$OUT/o_iphoneos_arm64/$N" iPhoneOS
for a in arm64 x86_64; do slice iphonesimulator $a $a-apple-ios15.0-simulator ios-arm64_x86_64-simulator; done
lipo -create "$OUT/o_iphonesimulator_arm64/$N" "$OUT/o_iphonesimulator_x86_64/$N" -output "$OUT/sim.bin"; bundle sim "$OUT/sim.bin" iPhoneSimulator
xcodebuild -create-xcframework -framework "$OUT/device/$N.framework" -framework "$OUT/sim/$N.framework" -output "$OUT/$N.xcframework" > /dev/null
Z="$S/../iOSSourceFromMac/$N.zip"; mkdir -p "$(dirname "$Z")"; rm -f "$Z"; (cd "$OUT" && zip -qry "$Z" "$N.xcframework")
n=$(nm -gU "$OUT/device/$N.framework/$N" | grep -c EXT_NATIVE); [ "$n" -gt 50 ] || { echo "ONLY $n FUNCTIONS"; exit 1; }; echo "$n functions"
ls -la "$Z" "$OUT/device/$N.framework/$N" "$OUT/sim/$N.framework/$N"; echo FRAMEWORK OK
