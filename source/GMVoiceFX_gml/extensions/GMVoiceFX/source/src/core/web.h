// GMVoiceFX on HTML5: what the C++ asks of tools/web/bridge.js. Nothing on the other platforms.
#pragma once

#include <cstddef>
#include <cstdint>

#if defined(__EMSCRIPTEN__)
// The game's buffers live outside WebAssembly's memory: the bridge copies just the bytes named here
extern "C" void gmvf_reading(const void* p, std::uint32_t bytes);
extern "C" void gmvf_written(const void* p, std::uint32_t bytes);
extern "C" std::int32_t gmvf_sound(std::int32_t begin, double first);
inline std::int32_t webSound(bool begin, double first) { return gmvf_sound(begin ? 1 : 0, first); }
inline void webReading(const void* p, std::size_t n)
{
    if (n)
        gmvf_reading(p, static_cast<std::uint32_t>(n));
}
inline void webWritten(const void* p, std::size_t n)
{
    if (n)
        gmvf_written(p, static_cast<std::uint32_t>(n));
}
#else
inline std::int32_t webSound(bool, double) { return 0; }
inline void webReading(const void*, std::size_t) {}
inline void webWritten(const void*, std::size_t) {}
#endif
