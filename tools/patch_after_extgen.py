"""Changes to extgen's output that have to be made again after every run (tools/extgen.sh calls this).
1. iOS: a minimum version (extgen sets none, so the library would say the SDK's newest).
2. Filament needs C++20 and its own warning level in its headers."""
import pathlib, re
E = pathlib.Path(__file__).resolve().parents[1] / 'source/GMRender3D_gml/extensions/GMRender3D/source'


def sub(path, old, new, count=0):
    p = E / path
    if not p.exists(): return print('missing', path)
    t = p.read_text(encoding='utf-8')
    if new in t: return
    t2, n = re.subn(old, lambda m: new if '\\1' not in new else m.expand(new), t, count=count)
    if not n: raise SystemExit(f'extgen changed {path}: look for {old}')
    p.write_text(t2, encoding='utf-8', newline='\n')
    print('patched', path, n)


p = E / 'cmake/apple_mobile/extgen_xcframework_package.cmake'
if p.exists() and 'CMAKE_OSX_DEPLOYMENT_TARGET=15.0' not in p.read_text(encoding='utf-8'):
    t = p.read_text(encoding='utf-8')
    t, n = re.subn(r'(-DCMAKE_OSX_SYSROOT=\S+)', r'\1 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0', t)
    print('iOS minimum version:', n, 'places')
    if not n: raise SystemExit('extgen changed the iOS packaging')
    p.write_text(t, encoding='utf-8', newline='\n')
# 3. HTML5: callbacks
import subprocess, sys
R = E.parents[4]
if not (R / 'tools/patch_callbacks_web.py').exists(): raise SystemExit(f'wrong folder: {R}')
subprocess.run(['perl', str(R / 'tools/patch_extcore_web.pl'), str(R / 'source/GMRender3D_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml')], check=True)
subprocess.run([sys.executable, str(R / 'tools/patch_callbacks_web.py')], check=True)
# 4. HTML5: the library's file is not in extgen's output
subprocess.run([sys.executable, str(R / 'tools/web/make_web.py'), '--yy'], check=True)
