// What GMSpout's vs_d3d11.cpp needs from its core header
#pragma once
#include <cstdint>
#include <memory>
#include <string>
namespace vs
{
enum class Err : std::int32_t { Ok = 0, NoGraphics = -4, GraphicsFailed = -7 };
struct Result
{
    std::int32_t code = 0;
    std::string message;
    Result() = default;
    Result(std::int32_t c) : code(c) {}
    Result(Err e) : code(static_cast<std::int32_t>(e)) {}
    Result(Err e, std::string m) : code(static_cast<std::int32_t>(e)), message(std::move(m)) {}
    bool failed() const { return code < 0; }
};
}  // namespace vs
