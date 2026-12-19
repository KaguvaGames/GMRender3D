// HTML5: what the C++ asks of tools/web/bridge.js. Nothing on the other platforms.
#pragma once

#include <cstddef>
#include <cstdint>

#if defined(__EMSCRIPTEN__)
// The game's buffers live outside WebAssembly's memory: the bridge copies just the bytes named here
extern "C" void r3_reading(const void* p, std::uint32_t bytes);
extern "C" void r3_written(const void* p, std::uint32_t bytes);
namespace r3
{
inline void webReading(const void* p, std::size_t n) { if (p && n) r3_reading(p, static_cast<std::uint32_t>(n)); }
inline void webWritten(const void* p, std::size_t n) { if (p && n) r3_written(p, static_cast<std::uint32_t>(n)); }
}
#else
namespace r3
{
inline void webReading(const void*, std::size_t) {}
inline void webWritten(const void*, std::size_t) {}
}
#endif
