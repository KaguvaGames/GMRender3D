// iPhone only; compiled into GMRender3DCore.framework.
// GameMaker's iOS runner replaces the app's operator new and delete, and the system applies that to every library. Its delete
// reads a header in front of the block. Google libraries may release memory that came from malloc with delete[], which has no
// such header: the game crashed at random (iPhone 13, 2026-12-12). These versions, seen only inside the framework, give
// malloc's blocks back to malloc and everything else to the app's own operator.
#include <cstddef>
#include <cstdlib>
#include <dlfcn.h>
#include <malloc/malloc.h>

namespace
{
    using Release = void (*)(void*);

    void release(void* p, Release app) noexcept
    {
        if (!p) return;
        if (malloc_size(p) != 0 || !app) std::free(p); // the start of a block of malloc's; GameMaker's are inside one (its header comes first)
        else app(p);
    }
    Release find(const char* name) noexcept { return reinterpret_cast<Release>(dlsym(RTLD_DEFAULT, name)); }
    void release_one(void* p) noexcept
    {
        static const Release app = find("_ZdlPv");
        release(p, app);
    }
    void release_array(void* p) noexcept
    {
        static const Release app = find("_ZdaPv");
        release(p, app);
    }
}

void operator delete(void* p) noexcept { release_one(p); }
void operator delete(void* p, std::size_t) noexcept { release_one(p); }
void operator delete[](void* p) noexcept { release_array(p); }
void operator delete[](void* p, std::size_t) noexcept { release_array(p); }
