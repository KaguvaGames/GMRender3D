// Android and Linux: Filament draws with OpenGL (ES) on its own thread, in a context of its own that shares its textures with
// GameMaker's. Each view has a few textures; Filament draws into one while GameMaker shows another: nothing is copied.
#include "../r3_share.h"

#if defined(__ANDROID__)
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES3/gl3.h>
#include "r3_kept_shaders.h"
#include <backend/platforms/PlatformEGL.h>
#else
#define GL_GLEXT_PROTOTYPES 1
#include <GL/gl.h>
#include <GL/glext.h>
#include <GL/glx.h>
#include <backend/platforms/OpenGLPlatform.h>
namespace bluegl { int bind(); void unbind(); }   // Filament's loader of OpenGL's functions
#endif

#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <cstdlib>
#include <mutex>

#if !defined(__ANDROID__)
#if !__GLIBC_PREREQ(2, 38)
// Filament's Linux libraries are made on a newer system than the oldest one this library is for. These are the C functions of
// glibc 2.38 that they ask for; they only differ from the old ones in reading binary numbers (0b101).
#include <cstdarg>
#include <cstdio>
#define R3_OLD extern "C" __attribute__((visibility("hidden")))
R3_OLD long __isoc23_strtol(const char* s, char** e, int b) { return std::strtol(s, e, b); }
R3_OLD long long __isoc23_strtoll(const char* s, char** e, int b) { return std::strtoll(s, e, b); }
R3_OLD unsigned long __isoc23_strtoul(const char* s, char** e, int b) { return std::strtoul(s, e, b); }
R3_OLD unsigned long long __isoc23_strtoull(const char* s, char** e, int b) { return std::strtoull(s, e, b); }
R3_OLD int __isoc23_sscanf(const char* s, const char* f, ...)
{
    va_list a;
    va_start(a, f);
    const int n = std::vsscanf(s, f, a);
    va_end(a);
    return n;
}
#endif
#endif

#if defined(__ANDROID__) && _LIBCPP_VERSION < 210000
// Filament's Android libraries are made with a newer NDK, whose C++ library has this function; the same sum as in the older one
#include <functional>
namespace std { inline namespace __ndk1 {
__attribute__((visibility("hidden"))) size_t __hash_memory(const void* p, size_t n) noexcept { return __murmur2_or_cityhash<size_t>()(p, n); }
} }
#endif

namespace fl = filament;
namespace fb = filament::backend;

namespace r3
{
namespace
{
constexpr auto kPatience = std::chrono::seconds(30);   // the first picture waits for the driver to compile the shaders
constexpr GLenum kKind = GL_TEXTURE_2D, kBound = GL_TEXTURE_BINDING_2D;
int major()
{
    const char* s = reinterpret_cast<const char*>(glGetString(GL_VERSION));
    if (!s) return 0;
    while (*s && (*s < '0' || *s > '9')) ++s;
    return std::atoi(s);
}
bool modern() { static const bool is = major() >= 3; return is; }
// OpenGL's pictures start at the bottom, GameMaker's surfaces at the top
void shaders(const char*& v, const char*& p)
{
#if defined(__ANDROID__)
    v = "attribute vec2 p; varying highp vec2 uv; void main() { uv = vec2(p.x * 0.5 + 0.5, 0.5 - p.y * 0.5); gl_Position = vec4(p, 0.0, 1.0); }";
    p = "precision mediump float; varying highp vec2 uv; uniform sampler2D t; void main() { gl_FragColor = texture2D(t, uv); }";
#else
    v = "attribute vec2 p; varying vec2 uv; void main() { uv = vec2(p.x * 0.5 + 0.5, 0.5 - p.y * 0.5); gl_Position = vec4(p, 0.0, 1.0); }";
    p = "varying vec2 uv; uniform sampler2D t; void main() { gl_FragColor = texture2D(t, uv); }";
#endif
}
#include "r3_blit_gl.h"

struct Slot
{
    enum State { Free, Drawing, Submitted, Shown };
    State state = Free;
    GLuint texture = 0;
    GLsync drawn = nullptr, read = nullptr;   // Filament finished drawing; GameMaker finished showing
    long long frame = -1;
};
// What Filament takes for a window
struct Chain : fb::Platform::SwapChain
{
    static constexpr int kSlots = 4;
    std::mutex m;
    std::condition_variable cv;
    Slot slots[kSlots];
    int now = -1, shown = -1;
    long long ids[64] = {};
    unsigned head = 0, tail = 0;
};

#if defined(__ANDROID__)
struct Base : fb::PlatformEGL
{
    SwapChain* smallWindow() { return new SwapChainEGL(*this, 16u, 16u, 0); }
    void endWindow(SwapChain* s)
    {
        auto* w = static_cast<SwapChainEGL*>(s);
        w->terminate(*this);
        delete w;
    }
};
#else
// Filament's own PlatformGLX only shares with contexts that have a GLXFBConfig; GameMaker makes its context the older way
struct Base : fb::OpenGLPlatform
{
    Display* dpy = nullptr;   // a connection of its own: GameMaker's may not be used from two threads
    GLXContext ctx = nullptr;
    GLXPbuffer tiny = 0;
    VisualID visual = 0;      // of GameMaker's window
    static int quiet(Display*, XErrorEvent*) { return 0; }
    int getOSVersion() const noexcept override { return 0; }
    fb::Driver* createDriver(void* shared, const DriverConfig& config) override
    {
        dpy = XOpenDisplay(nullptr);
        if (!dpy) return nullptr;
        const auto make = reinterpret_cast<PFNGLXCREATECONTEXTATTRIBSARBPROC>(glXGetProcAddressARB(reinterpret_cast<const GLubyte*>("glXCreateContextAttribsARB")));
        int n = 0;
        GLXFBConfig* all = glXGetFBConfigs(dpy, DefaultScreen(dpy), &n), best = nullptr;
        int bestScore = -1;
        for (int i = 0; i < n; ++i)
        {
            int id = 0, draw = 0, render = 0, samples = 0;
            glXGetFBConfigAttrib(dpy, all[i], GLX_VISUAL_ID, &id);
            glXGetFBConfigAttrib(dpy, all[i], GLX_DRAWABLE_TYPE, &draw);
            glXGetFBConfigAttrib(dpy, all[i], GLX_RENDER_TYPE, &render);
            glXGetFBConfigAttrib(dpy, all[i], GLX_SAMPLES, &samples);
            if (!(draw & GLX_PBUFFER_BIT) || !(render & GLX_RGBA_BIT)) continue;
            const int score = (visual && static_cast<VisualID>(id) == visual ? 2 : 0) + (samples == 0 ? 1 : 0);
            if (score > bestScore) { bestScore = score; best = all[i]; }
        }
        if (all) XFree(all);
        if (best && make)
        {
            const auto was = XSetErrorHandler(quiet);   // a version that the driver does not have is an X error, which would end the game
            for (int minor = 6; minor >= 1 && !ctx; --minor)
            {
                const int a[] = {GLX_CONTEXT_MAJOR_VERSION_ARB, 4, GLX_CONTEXT_MINOR_VERSION_ARB, minor, GLX_CONTEXT_PROFILE_MASK_ARB, GLX_CONTEXT_CORE_PROFILE_BIT_ARB, 0};
                ctx = make(dpy, best, static_cast<GLXContext>(shared), True, a);
                XSync(dpy, False);
            }
            const int size[] = {GLX_PBUFFER_WIDTH, 1, GLX_PBUFFER_HEIGHT, 1, 0};
            if (ctx) tiny = glXCreatePbuffer(dpy, best, size);
            XSync(dpy, False);
            XSetErrorHandler(was);
        }
        if (!ctx || !glXMakeContextCurrent(dpy, tiny, tiny, ctx) || bluegl::bind()) { close(); return nullptr; }
        return createDefaultDriver(this, shared, config);
    }
    void close()
    {
        if (!dpy) return;
        glXMakeContextCurrent(dpy, 0, 0, nullptr);
        if (tiny) glXDestroyPbuffer(dpy, tiny);
        if (ctx) glXDestroyContext(dpy, ctx);
        XCloseDisplay(dpy);
        dpy = nullptr; ctx = nullptr; tiny = 0;
    }
    void terminate() noexcept override { close(); bluegl::unbind(); }
    bool isExtraContextSupported() const noexcept override { return false; }
    static SwapChain* smallWindow() { return nullptr; }
    static void endWindow(SwapChain*) {}
    bool makeCurrent(ContextType, SwapChain*, SwapChain*) override { return glXMakeContextCurrent(dpy, tiny, tiny, ctx); }
};
#endif
struct Platform : Base
{
    using SwapChain = fb::Platform::SwapChain;
    SwapChain* dummy = nullptr;   // a window of one pixel: some drivers need one to make a context current
    // Filament asks for it once and keeps it: the same one for all views, only the picture in it changes
    GLuint fbo = 0;
    std::uint32_t getDefaultFramebufferObject() noexcept override
    {
        if (!fbo) glGenFramebuffers(1, &fbo);
        return fbo;
    }
    void show(GLuint texture)
    {
        GLint was = 0;
        glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &was);
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, getDefaultFramebufferObject());
        glFramebufferTexture2D(GL_DRAW_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, texture, 0);
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, static_cast<GLuint>(was));
    }
    // Some drivers (VMware's) only write a drawn picture back to where other contexts see it when something else is drawn to:
    // clears a picture of one pixel
    GLuint park = 0, parked = 0;
    void handOver()
    {
        GLint draw = 0, tex = 0;
        glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &draw);
        if (!park)
        {
            glGetIntegerv(GL_TEXTURE_BINDING_2D, &tex);
            glGenTextures(1, &parked);
            glBindTexture(GL_TEXTURE_2D, parked);
            glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 1, 1, 0, GL_RGBA, GL_UNSIGNED_BYTE, nullptr);
            glBindTexture(GL_TEXTURE_2D, static_cast<GLuint>(tex));
            glGenFramebuffers(1, &park);
            glBindFramebuffer(GL_DRAW_FRAMEBUFFER, park);
            glFramebufferTexture2D(GL_DRAW_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, parked, 0);
        }
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, park);
        glClear(GL_COLOR_BUFFER_BIT);
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, static_cast<GLuint>(draw));
    }
    SwapChain* createSwapChain(void* window, std::uint64_t) noexcept override { return static_cast<Chain*>(window); }
    SwapChain* createSwapChain(std::uint32_t, std::uint32_t, std::uint64_t) noexcept override { return nullptr; }   // not used
    void destroySwapChain(SwapChain* s) noexcept override
    {
        auto* c = static_cast<Chain*>(s);
        show(0);
        for (Slot& t : c->slots)
        {
            if (t.drawn) glDeleteSync(t.drawn);
            if (t.read) glDeleteSync(t.read);
            t.drawn = t.read = nullptr;
        }
        glFinish();
    }
    void terminate() noexcept override
    {
        if (dummy) Base::endWindow(dummy);
        dummy = nullptr;
        if (fbo) glDeleteFramebuffers(1, &fbo);
        if (park) { glDeleteFramebuffers(1, &park); glDeleteTextures(1, &parked); }
        fbo = park = parked = 0;
        Base::terminate();
    }
    bool makeCurrent(ContextType type, SwapChain* draw, SwapChain*) override
    {
        if (!dummy) dummy = Base::smallWindow();
        Base::makeCurrent(type, dummy, dummy);
        auto* c = static_cast<Chain*>(draw);
        if (!c) return true;
        if (c->now >= 0) { show(c->slots[c->now].texture); return true; }
        // the next picture to draw into
        GLsync read = nullptr;
        {
            std::unique_lock<std::mutex> l(c->m);
            int best = -1;
            const auto find = [&] {
                long long newest = -1;
                for (const Slot& s : c->slots) if (s.state == Slot::Submitted) newest = std::max(newest, s.frame);
                best = -1;
                for (int i = 0; i < Chain::kSlots; ++i)
                {
                    if (c->slots[i].state == Slot::Free) { best = i; return true; }
                    // a finished one that a newer one has overtaken
                    if (c->slots[i].state == Slot::Submitted && c->slots[i].frame < newest && (best < 0 || c->slots[i].frame < c->slots[best].frame)) best = i;
                }
                return best >= 0;
            };
            if (!c->cv.wait_for(l, kPatience, find)) return true;
            Slot& s = c->slots[best];
            s.state = Slot::Drawing;
            if (s.drawn) glDeleteSync(s.drawn);
            s.drawn = nullptr;
            read = s.read;
            s.read = nullptr;
            c->now = best;
        }
        if (read) { glWaitSync(read, 0, GL_TIMEOUT_IGNORED); glDeleteSync(read); }
        show(c->slots[c->now].texture);
        return true;
    }
    void makeCurrent(SwapChain* draw, SwapChain* read, utils::Invocable<void()>, utils::Invocable<void(std::size_t)>) override { makeCurrent(ContextType::UNPROTECTED, draw, read); }
    bool isSwapChainProtected(SwapChain*) noexcept override { return false; }
    bool isProtectedContextSupported() const noexcept override { return false; }
    bool isSRGBSwapChainSupported() const noexcept override { return false; }
    bool isMSAASwapChainSupported(std::uint32_t) const noexcept override { return false; }
    void commit(SwapChain* s) noexcept override
    {
        auto* c = static_cast<Chain*>(s);
        handOver();
        const GLsync drawn = glFenceSync(GL_SYNC_GPU_COMMANDS_COMPLETE, 0);
        glFlush();
        {
            std::lock_guard<std::mutex> l(c->m);
            const long long id = c->tail != c->head ? c->ids[c->tail++ % 64] : -1;
            if (c->now >= 0)
            {
                Slot& t = c->slots[c->now];
                t.state = Slot::Submitted;
                t.frame = id;
                t.drawn = drawn;
                c->now = -1;
            }
            else glDeleteSync(drawn);
        }
        c->cv.notify_all();
    }
};

struct GlTarget : Target
{
    fl::Engine& e;
    Blitter& blitter;
    Chain c;
    fl::SwapChain* chain = nullptr;
    int w, h;
    GlTarget(fl::Engine& engine, Blitter& b, int width, int height) : e(engine), blitter(b), w(width), h(height) {}
    bool make(std::string& error)
    {
        if (!blitter.make(error)) return false;
        while (glGetError() != GL_NO_ERROR) {}
        GLint bound = 0;
        glGetIntegerv(kBound, &bound);
        for (Slot& s : c.slots)
        {
            glGenTextures(1, &s.texture);
            glBindTexture(kKind, s.texture);
            glTexImage2D(kKind, 0, GL_RGBA8, w, h, 0, GL_RGBA, GL_UNSIGNED_BYTE, nullptr);
            for (const GLenum f : {GL_TEXTURE_MIN_FILTER, GL_TEXTURE_MAG_FILTER}) glTexParameteri(kKind, f, GL_LINEAR);
            for (const GLenum f : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T}) glTexParameteri(kKind, f, GL_CLAMP_TO_EDGE);
        }
        glBindTexture(kKind, static_cast<GLuint>(bound));
        const GLenum err = glGetError();
        glFinish();   // Filament's context must find them
        if (err != GL_NO_ERROR) { error = "OpenGL has no memory for the picture: " + std::to_string(err); return false; }
        chain = e.createSwapChain(&c, fl::SwapChain::CONFIG_TRANSPARENT);
        return chain != nullptr;
    }
    ~GlTarget() override
    {
        if (chain) e.destroy(chain);
        e.flushAndWait();
        for (Slot& s : c.slots) if (s.texture) glDeleteTextures(1, &s.texture);
    }
    fl::SwapChain* begin(long long frame) override
    {
        std::lock_guard<std::mutex> l(c.m);
        c.ids[c.head++ % 64] = frame;
        return chain;
    }
    void submitted() override {}
    static bool finished(GLsync s, std::uint64_t ns)
    {
        const GLenum r = s ? glClientWaitSync(s, 0, ns) : static_cast<GLenum>(GL_ALREADY_SIGNALED);
        return r == GL_ALREADY_SIGNALED || r == GL_CONDITION_SATISFIED;
    }
    void waitDone(long long id) override
    {
        std::unique_lock<std::mutex> l(c.m);
        if (id < 0 || (c.shown >= 0 && c.slots[c.shown].frame >= id)) return;
        int s = -1;
        c.cv.wait_for(l, kPatience, [&] {
            for (int i = 0; i < Chain::kSlots; ++i) if (c.slots[i].state == Slot::Submitted && c.slots[i].frame >= id) s = i;
            return s >= 0;
        });
        if (s >= 0) finished(c.slots[s].drawn, static_cast<std::uint64_t>(std::chrono::nanoseconds(kPatience).count()));   // the lock is kept: Filament must not take it back now
    }
    long long blit(long long waitFor) override
    {
        if (waitFor >= 0) waitDone(waitFor);
        {
            std::lock_guard<std::mutex> l(c.m);
            int best = -1;
            for (int i = 0; i < Chain::kSlots; ++i)
            {
                Slot& s = c.slots[i];
                if (s.state == Slot::Submitted && (best < 0 || s.frame > c.slots[best].frame) && finished(s.drawn, 0)) best = i;
            }
            if (best >= 0)
            {
                if (c.shown >= 0)
                {
                    Slot& old = c.slots[c.shown];
                    old.read = glFenceSync(GL_SYNC_GPU_COMMANDS_COMPLETE, 0);
                    glFlush();
                    old.state = Slot::Free;
                }
                c.slots[best].state = Slot::Shown;
                c.shown = best;
            }
        }
        c.cv.notify_all();
        if (c.shown < 0) return -1;
        return blitter.draw(c.slots[c.shown].texture, w, h) ? c.slots[c.shown].frame : -2;
    }
};

struct GlShare : Share
{
#if defined(__ANDROID__)
    KeptShaders kept;   // before gl, whose functions use it
#endif
    Platform gl;
    Blitter blitter;
    void* shared = nullptr;
    std::string name;
    // Colours as a part of the first drawing: on Android (Mali-G715, Pixel 9) every 4th picture of Low quality came out empty then
    bool noSubpasses() override { return true; }
    bool start(std::string& error) override
    {
#if defined(__ANDROID__)
        shared = eglGetCurrentContext();
#else
        shared = glXGetCurrentContext();
        XWindowAttributes a{};
        if (shared && glXGetCurrentDrawable() && XGetWindowAttributes(glXGetCurrentDisplay(), glXGetCurrentDrawable(), &a) && a.visual) gl.visual = XVisualIDFromVisual(a.visual);
#endif
        if (!shared) { error = "GameMaker has no OpenGL context here"; return false; }
        const char* r = reinterpret_cast<const char*>(glGetString(GL_RENDERER));
        name = std::string(r ? r : "?") + " (OpenGL)";
        const char* v = reinterpret_cast<const char*>(glGetString(GL_VERSION));
#if defined(__ANDROID__)
        if (major() < 3) { error = std::string("this device has no OpenGL ES 3: ") + (v ? v : "?"); return false; }
        GLint formats = 0;
        glGetIntegerv(GL_NUM_PROGRAM_BINARY_FORMATS, &formats);
        const char* maker = reinterpret_cast<const char*>(glGetString(GL_VENDOR));
        kept.open(std::string(maker ? maker : "") + "|" + name + "|" + (v ? v : ""), formats);
        if (kept.on())
            gl.setBlobFunc([this](const void* k, std::size_t ks, const void* d, std::size_t n) { kept.put(k, ks, d, n); },
                           [this](const void* k, std::size_t ks, void* d, std::size_t n) -> std::size_t { return kept.get(k, ks, d, n); });
#else
        if (major() < 4) { error = std::string("this computer has no OpenGL 4.1: ") + (v ? v : "?"); return false; }
#endif
        return true;
    }
    fl::Engine::Backend backend() override { return fl::Engine::Backend::OPENGL; }
    fb::Platform* platform() override { return &gl; }
    void* sharedContext() override { return shared; }
    std::unique_ptr<Target> target(fl::Engine& e, int w, int h, bool, std::string& error) override
    {
        auto t = std::make_unique<GlTarget>(e, blitter, w, h);
        if (!t->make(error)) return nullptr;
        return t;
    }
#if defined(__ANDROID__)
    bool halfFloats() override { return true; }
#endif
    std::string card() override { return name; }
};
}  // namespace

std::unique_ptr<Share> makeShare() { return std::make_unique<GlShare>(); }
bool filamentPossible() { return true; }
void setGraphics(void*, void*) {}
}  // namespace r3
