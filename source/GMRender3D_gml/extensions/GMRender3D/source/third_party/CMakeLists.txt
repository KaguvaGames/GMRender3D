# =============================================================================
# third_party
#  - cgltf 1.15 (MIT): compiled in src/core/gltf/gltfx_import_gltf.cpp
#  - stb_image (public domain / MIT): compiled in src/core/r3_model.cpp
#  - vulkan_headers: Filament's own Vulkan headers (bluevk) and Khronos' (Apache 2.0), for src/filament/win
#  - Google Filament v1.81.2 (Apache 2.0) is NOT in this repository: unpack the release of
#    https://github.com/google/filament/releases for this platform and give its folder as FILAMENT_DIR (CMake or environment).
#    Without it the library has the light path only.
# =============================================================================
add_library(ext_third_party INTERFACE)
set(TP_DIR "${CMAKE_CURRENT_LIST_DIR}")
target_include_directories(ext_third_party INTERFACE "${TP_DIR}/cgltf" "${TP_DIR}/stb")

include("${TP_DIR}/filament.cmake")
if(FILAMENT_DIR)
  target_include_directories(ext_third_party SYSTEM INTERFACE "${FILAMENT_DIR}/include")
  if(WIN32)
    target_include_directories(ext_third_party SYSTEM INTERFACE "${TP_DIR}/vulkan_headers")
    target_compile_definitions(ext_third_party INTERFACE NOMINMAX WIN32_LEAN_AND_MEAN _USE_MATH_DEFINES)
    target_link_directories(ext_third_party INTERFACE "${FILAMENT_DIR}/lib/x86_64/md")
    target_link_libraries(ext_third_party INTERFACE filament backend bluegl bluevk filabridge filaflat utils geometry smol-v ibl-lite zstd meshoptimizer mikktspace
      shaders abseil perfetto d3d11 dxgi gdi32 user32 opengl32 shlwapi advapi32)
  elseif(APPLE)
    # (the iPhone's are linked by tools/mac/r3_ios_framework.sh)
    target_link_directories(ext_third_party INTERFACE "${FILAMENT_DIR}/lib/arm64")
    target_link_libraries(ext_third_party INTERFACE filament backend bluegl bluevk filabridge filaflat shaders utils geometry ibl-lite meshoptimizer mikktspace smol-v zstd abseil perfetto
      "-framework Foundation" "-framework AppKit" "-framework CoreVideo" "-framework IOSurface" "-framework Metal" "-framework MetalKit" "-framework MetalPerformanceShaders"
      "-framework QuartzCore" "-framework OpenGL" "-framework Cocoa")
  elseif(ANDROID)
    target_link_directories(ext_third_party INTERFACE "${FILAMENT_DIR}/lib/${ANDROID_ABI}")
    target_link_libraries(ext_third_party INTERFACE filament backend bluevk filabridge filaflat shaders utils geometry ibl-lite meshoptimizer mikktspace smol-v zstd abseil perfetto
      GLESv3 EGL android log)
  else()
    # Filament's Linux libraries are made with libc++, so this one is too; it goes inside and shows nothing outside
    target_compile_options(ext_third_party INTERFACE -stdlib=libc++)
    target_link_options(ext_third_party INTERFACE -stdlib=libc++ -nostdlib++)
    target_link_directories(ext_third_party INTERFACE "${FILAMENT_DIR}/lib/x86_64")
    target_link_libraries(ext_third_party INTERFACE filament backend bluegl bluevk filabridge filaflat shaders utils geometry ibl-lite meshoptimizer mikktspace smol-v zstd abseil perfetto
      -l:libc++.a -l:libc++abi.a GL X11 pthread dl)
  endif()
endif()
