// iPhone and Mac: Filament's Metal renderer draws into CVPixelBuffers (an IOSurface each). GameMaker draws with OpenGL ES or
// OpenGL; a texture cache shows the same memory there as a texture: nothing is copied.
#include "../r3_share.h"

#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <TargetConditionals.h>
#if TARGET_OS_IPHONE
#import <OpenGLES/EAGL.h>
#import <OpenGLES/ES2/glext.h>
#import <OpenGLES/ES3/gl.h>
#else
#import <AppKit/AppKit.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl3.h>
#endif


#include <backend/CallbackHandler.h>

#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <memory>
#include <mutex>
#include <vector>

namespace fl = filament;

namespace r3
{
namespace
{
#if TARGET_OS_IPHONE
using TextureRef = CVOpenGLESTextureRef;
constexpr GLenum kKind = GL_TEXTURE_2D, kBound = GL_TEXTURE_BINDING_2D;
EAGLContext* context() { return [EAGLContext currentContext]; }
bool modern() { return context().API >= kEAGLRenderingAPIOpenGLES3; }
const char* kVertex = "attribute vec2 p; varying highp vec2 uv; void main() { uv = p * 0.5 + 0.5; gl_Position = vec4(p, 0.0, 1.0); }";
const char* kPixel = "precision mediump float; varying highp vec2 uv; uniform sampler2D t; uniform highp vec2 size; void main() { gl_FragColor = texture2D(t, uv); }";
#else
using TextureRef = CVOpenGLTextureRef;
constexpr GLenum kKind = GL_TEXTURE_RECTANGLE, kBound = GL_TEXTURE_BINDING_RECTANGLE;   // what macOS gives for an IOSurface
CGLContextObj context() { return CGLGetCurrentContext(); }
bool core()
{
    GLint v = 0;
    CGLGetPixelFormat(context()) ? CGLDescribePixelFormat(CGLGetPixelFormat(context()), 0, kCGLPFAOpenGLProfile, &v) : kCGLNoError;
    return v >= kCGLOGLPVersion_3_2_Core;
}
bool modern() { return core(); }
const char* kVertex = "attribute vec2 p; varying vec2 uv; void main() { uv = p * 0.5 + 0.5; gl_Position = vec4(p, 0.0, 1.0); }";
const char* kPixel = "#extension GL_ARB_texture_rectangle : enable\nvarying vec2 uv; uniform sampler2DRect t; uniform vec2 size; void main() { gl_FragColor = texture2DRect(t, uv * size); }";
const char* kVertexCore = "#version 150\nin vec2 p; out vec2 uv; void main() { uv = p * 0.5 + 0.5; gl_Position = vec4(p, 0.0, 1.0); }";
const char* kPixelCore = "#version 150\nin vec2 uv; out vec4 c; uniform sampler2DRect t; uniform vec2 size; void main() { c = texture(t, uv * size); }";
#endif

#if TARGET_OS_IPHONE
void shaders(const char*& v, const char*& p) { v = kVertex; p = kPixel; }
#else
void shaders(const char*& v, const char*& p) { v = core() ? kVertexCore : kVertex; p = core() ? kPixelCore : kPixel; }
#endif
#include "../gl/r3_blit_gl.h"

// Filament's Fence only says that the commands were written down. This one says that the GPU has finished a picture: Metal calls it
// from a thread of its own.
struct Signal
{
    std::mutex m;
    std::condition_variable cv;
    long long done = 0;
};
struct AtOnce : fl::backend::CallbackHandler
{
    void post(void* user, Callback callback) override { callback(user); }
};
AtOnce atOnce;

struct Slot
{
    enum State { Free, Drawing, Submitted, Ready, Shown };
    State state = Free;
    CVPixelBufferRef pixels = nullptr;
    TextureRef texture = nullptr;
    GLuint gl = 0;
    bool copies = false;   // OpenGL can't see the memory (the iPhone simulator): the picture is copied into a texture
    fl::SwapChain* chain = nullptr;
    std::shared_ptr<Signal> signal = std::make_shared<Signal>();
    long long asked = 0;
    long long frame = -1;
};

struct AppleTarget : Target
{
    static constexpr int kSlots = 4;
    fl::Engine& e;
    Blitter& blitter;
    CFTypeRef cache = nullptr;   // one per view: flushed and released with its textures
    Slot slots[kSlots];
    int shown = -1, now = -1, w, h;
    AppleTarget(fl::Engine& engine, Blitter& b, int width, int height) : e(engine), blitter(b), w(width), h(height) {}
    bool make(std::string& error)
    {
        if (!context()) { error = "GameMaker has no OpenGL context here"; return false; }
        if (!blitter.make(error)) return false;
        CVReturn r = 0;
#if TARGET_OS_IPHONE
        CVOpenGLESTextureCacheRef c = nullptr;
        r = CVOpenGLESTextureCacheCreate(kCFAllocatorDefault, nullptr, context(), nullptr, &c);
#else
        CVOpenGLTextureCacheRef c = nullptr;
        r = CVOpenGLTextureCacheCreate(kCFAllocatorDefault, nullptr, context(), CGLGetPixelFormat(context()), nullptr, &c);
#endif
        if (r) { error = "the texture cache of OpenGL failed: " + std::to_string(r); return false; }
        cache = c;
        GLint bound = 0;
        glGetIntegerv(kBound, &bound);
        for (Slot& s : slots)
        {
            NSDictionary* a = @{(id)kCVPixelBufferIOSurfacePropertiesKey : @{}, (id)kCVPixelBufferMetalCompatibilityKey : @YES,
#if TARGET_OS_IPHONE
                                (id)kCVPixelBufferOpenGLESCompatibilityKey : @YES
#else
                                (id)kCVPixelBufferOpenGLCompatibilityKey : @YES
#endif
            };
            r = CVPixelBufferCreate(kCFAllocatorDefault, static_cast<size_t>(w), static_cast<size_t>(h), kCVPixelFormatType_32BGRA, (__bridge CFDictionaryRef)a, &s.pixels);
            if (r) { error = "no memory for the picture: " + std::to_string(r); break; }
#if TARGET_OS_IPHONE
            r = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, c, s.pixels, nullptr, GL_TEXTURE_2D, GL_RGBA, w, h, GL_BGRA_EXT, GL_UNSIGNED_BYTE, 0, &s.texture);
            if (!r) s.gl = CVOpenGLESTextureGetName(s.texture);
#else
            r = CVOpenGLTextureCacheCreateTextureFromImage(kCFAllocatorDefault, c, s.pixels, nullptr, &s.texture);
            if (!r && CVOpenGLTextureGetTarget(s.texture) != kKind) { error = "OpenGL gave an unexpected kind of texture"; break; }
            if (!r) s.gl = CVOpenGLTextureGetName(s.texture);
#endif
            if (r == kCVReturnPixelBufferNotOpenGLCompatible)
            {
                s.copies = true;
                glGenTextures(1, &s.gl);
                r = 0;
            }
            if (r) { error = "OpenGL can't show the picture: " + std::to_string(r); break; }
            glBindTexture(kKind, s.gl);
            for (const GLenum f : {GL_TEXTURE_MIN_FILTER, GL_TEXTURE_MAG_FILTER}) glTexParameteri(kKind, f, GL_LINEAR);
            for (const GLenum f : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T}) glTexParameteri(kKind, f, GL_CLAMP_TO_EDGE);
            s.chain = e.createSwapChain(s.pixels, fl::SwapChain::CONFIG_APPLE_CVPIXELBUFFER | fl::SwapChain::CONFIG_TRANSPARENT);
            if (!s.chain) { error = "Filament can't draw into the picture"; break; }
            s.chain->setFrameCompletedCallback(&atOnce, [signal = s.signal](fl::SwapChain*) {
                std::lock_guard<std::mutex> l(signal->m);
                ++signal->done;
                signal->cv.notify_all();
            });
        }
        glBindTexture(kKind, static_cast<GLuint>(bound));
        return error.empty();
    }
    ~AppleTarget() override
    {
        for (Slot& s : slots)
        {
            if (s.chain) e.destroy(s.chain);
        }
        e.flushAndWait();
        for (Slot& s : slots)
        {
            if (s.copies) glDeleteTextures(1, &s.gl);
            if (s.texture) CFRelease(s.texture);
            if (s.pixels) CVPixelBufferRelease(s.pixels);
        }
        if (cache)
        {
#if TARGET_OS_IPHONE
            CVOpenGLESTextureCacheFlush((CVOpenGLESTextureCacheRef)cache, 0);
#else
            CVOpenGLTextureCacheFlush((CVOpenGLTextureCacheRef)cache, 0);
#endif
            CFRelease(cache);
        }
    }
    bool finished(Slot& s, std::uint64_t ns)
    {
        if (s.state != Slot::Submitted) return s.state == Slot::Ready || s.state == Slot::Shown;
        std::unique_lock<std::mutex> l(s.signal->m);
        if (!s.signal->cv.wait_for(l, std::chrono::nanoseconds(ns), [&] { return s.signal->done >= s.asked; })) return false;
        s.state = Slot::Ready;
        return true;
    }
    fl::SwapChain* begin(long long frame) override
    {
        for (int turn = 0; turn < kSlots + 1; ++turn)
        {
            // a free one first; then a finished one that nobody will show any more
            int best = -1, oldest = -1;
            long long newest = -1;
            for (Slot& s : slots) if (s.state == Slot::Ready) newest = std::max(newest, s.frame);
            for (int i = 0; i < kSlots; ++i)
            {
                Slot& s = slots[i];
                if (s.state == Slot::Free) { best = i; break; }
                if (s.state == Slot::Ready && s.frame < newest && best < 0) best = i;
                if (s.state == Slot::Submitted && (oldest < 0 || s.frame < slots[oldest].frame)) oldest = i;
            }
            if (best < 0 && oldest < 0) for (int i = 0; i < kSlots; ++i) if (slots[i].state == Slot::Ready) best = i;
            if (best >= 0)
            {
                slots[best].state = Slot::Drawing;
                slots[best].frame = frame;
                now = best;
                return slots[best].chain;
            }
            if (oldest < 0 || !finished(slots[oldest], 30000000000ull)) break;
        }
        return nullptr;
    }
    void submitted() override
    {
        if (now < 0) return;
        ++slots[now].asked;
        slots[now].state = Slot::Submitted;
        now = -1;
    }
    void waitDone(long long frame) override
    {
        for (Slot& s : slots) if (s.state == Slot::Submitted && s.frame <= frame) finished(s, 30000000000ull);
    }
    void copy(Slot& s)
    {
        CVPixelBufferLockBaseAddress(s.pixels, kCVPixelBufferLock_ReadOnly);
        const auto* from = static_cast<const std::uint8_t*>(CVPixelBufferGetBaseAddress(s.pixels));
        const std::size_t row = CVPixelBufferGetBytesPerRow(s.pixels), wide = static_cast<std::size_t>(w) * 4;
        std::vector<std::uint8_t> tight(wide * static_cast<std::size_t>(h));
        for (std::size_t y = 0; y < static_cast<std::size_t>(h); ++y)
            for (std::size_t x = 0; x < wide; x += 4)
            {
                const std::uint8_t *a = from + y * row + x;
                std::uint8_t* b = &tight[y * wide + x];
                b[0] = a[2]; b[1] = a[1]; b[2] = a[0]; b[3] = a[3];
            }
        CVPixelBufferUnlockBaseAddress(s.pixels, kCVPixelBufferLock_ReadOnly);
        GLint bound = 0, align = 4;
        glGetIntegerv(kBound, &bound);
        glGetIntegerv(GL_UNPACK_ALIGNMENT, &align);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
        glBindTexture(kKind, s.gl);
        glTexImage2D(kKind, 0, GL_RGBA, w, h, 0, GL_RGBA, GL_UNSIGNED_BYTE, tight.data());
        glBindTexture(kKind, static_cast<GLuint>(bound));
        glPixelStorei(GL_UNPACK_ALIGNMENT, align);
    }
    long long blit(long long waitFor) override
    {
        if (!context()) return -2;
        if (waitFor >= 0) waitDone(waitFor);
        int best = shown;
        for (int i = 0; i < kSlots; ++i)
        {
            if (slots[i].state == Slot::Submitted) finished(slots[i], 0);
            if (slots[i].state == Slot::Ready && (best < 0 || slots[i].frame > slots[best].frame)) best = i;
        }
        if (best < 0) return -1;
        if (best != shown)
        {
            // The old one was last read by GameMaker's commands of an earlier frame. With 4 pictures it is at least one whole
            // frame until Metal draws there again.
            if (shown >= 0) slots[shown].state = Slot::Free;
            slots[best].state = Slot::Shown;
            shown = best;
            if (slots[best].copies) copy(slots[best]);
        }
        return blitter.draw(slots[best].gl, w, h) ? slots[best].frame : -2;
    }
};

struct AppleShare : Share
{
    Blitter blitter;
    std::string name;
    bool compare = true, two = true;
    bool start(std::string& error) override
    {
        id<MTLDevice> d = MTLCreateSystemDefaultDevice();
        if (!d) { error = "there is no Metal on this device"; return false; }
        compare = [d supportsFamily:MTLGPUFamilyApple3] || [d supportsFamily:MTLGPUFamilyMac2];
        two = [d supportsTextureSampleCount:2];
        name = std::string(d.name.UTF8String) + " (Metal)";
        if (!context()) { error = "GameMaker does not draw with OpenGL here"; return false; }
        return true;
    }
    fl::Engine::Backend backend() override { return fl::Engine::Backend::METAL; }
    std::unique_ptr<Target> target(fl::Engine& e, int w, int h, bool, std::string& error) override
    {
        auto t = std::make_unique<AppleTarget>(e, blitter, w, h);
        if (!t->make(error)) return nullptr;
        return t;
    }
    bool noSubpasses() override { return true; }
#if TARGET_OS_IPHONE
    bool halfFloats() override { return true; }
#endif
    bool hardShadows() override { return compare; }
    bool twoSamples() override { return two; }
    std::string card() override { return name; }
};
}  // namespace

std::unique_ptr<Share> makeShare() { return std::make_unique<AppleShare>(); }
bool filamentPossible() { return MTLCreateSystemDefaultDevice() != nil; }
void setGraphics(void*, void*) {}
}  // namespace r3
