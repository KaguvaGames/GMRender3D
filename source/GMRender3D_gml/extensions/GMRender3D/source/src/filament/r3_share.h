// How Filament's pictures get into GameMaker without leaving the graphics card. One implementation per platform:
//   r3_share_win.cpp    Vulkan draws into Direct3D 11 textures of GameMaker's device
//   r3_share_apple.mm   Metal draws into IOSurfaces that OpenGL (ES) shows as textures
//   gl/r3_share_gl.cpp  Android and Linux: OpenGL (ES) in a context of its own that shares its textures with GameMaker's
#pragma once
#include <filament/Engine.h>
#include <filament/SwapChain.h>

#include <memory>
#include <string>

namespace r3
{
// The pictures of one view
struct Target
{
    virtual ~Target() = default;                                  // after engine.flushAndWait()
    virtual filament::SwapChain* begin(long long frame) = 0;      // what to draw this frame into; may wait for a free picture
    virtual void submitted() = 0;                                 // after endFrame() and flush()
    virtual void waitDone(long long frame) = 0;                   // until that frame's picture is finished
    // Draws the newest finished picture over GameMaker's render target; waitFor >= 0: waits for that frame.
    // Returns the frame that was drawn, -1: there is none yet, -2: failed
    virtual long long blit(long long waitFor) = 0;
};
struct Share
{
    virtual ~Share() = default;
    virtual bool start(std::string& error) = 0;                   // before the engine
    virtual filament::Engine::Backend backend() = 0;
    virtual filament::backend::Platform* platform() { return nullptr; }
    virtual void* sharedContext() { return nullptr; }                   // OpenGL: GameMaker's, whose textures Filament's can use
    virtual std::unique_ptr<Target> target(filament::Engine& e, int w, int h, bool transparent, std::string& error) = 0;
    // What some devices lack (the iPhone simulator lacks both): Filament would draw black shadows, or stop the game
    virtual bool hardShadows() { return true; }
    virtual bool twoSamples() { return true; }
    virtual bool noSubpasses() { return false; }
    virtual bool halfFloats() { return false; }                         // phones: shaders' numbers end at 65504
    virtual std::string card() = 0;
};
std::unique_ptr<Share> makeShare();
}  // namespace r3
