// Windows: Filament's Vulkan renderer draws, GameMaker shows with Direct3D 11, on the same graphics card.
// Filament asks its "platform" for a swap chain; ours is made of images that are copied into shared D3D11 textures.
#include "../r3_share.h"
#include "vs_d3d11.h"

#include <backend/platforms/VulkanPlatformWindows.h>

#include <dxgi1_2.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstring>
#include <memory>
#include <mutex>
#include <vector>

// Newer than the header in third_party/vulkan, or left out of vulkan_core.h (they need windows.h)
#ifndef VK_STRUCTURE_TYPE_IMPORT_MEMORY_WIN32_HANDLE_INFO_KHR
#define VK_STRUCTURE_TYPE_IMPORT_MEMORY_WIN32_HANDLE_INFO_KHR ((VkStructureType)1000073000)
#endif
struct KeyedMutexInfo { VkStructureType sType; const void* pNext; uint32_t acquireCount; const VkDeviceMemory* acquire; const uint64_t* acquireKeys; const uint32_t* timeouts; uint32_t releaseCount; const VkDeviceMemory* release; const uint64_t* releaseKeys; };
struct ImportWin32 { VkStructureType sType; const void* pNext; VkExternalMemoryHandleTypeFlagBits handleType; HANDLE handle; LPCWSTR name; };

using Microsoft::WRL::ComPtr;
using filament::backend::VulkanPlatform;

namespace r3
{
namespace
{
PFN_vkGetInstanceProcAddr gipa()
{
    static auto p = []() -> PFN_vkGetInstanceProcAddr {
        const HMODULE m = LoadLibraryA("vulkan-1.dll");
        return m ? reinterpret_cast<PFN_vkGetInstanceProcAddr>(GetProcAddress(m, "vkGetInstanceProcAddr")) : nullptr;
    }();
    return p;
}
PFN_vkGetDeviceProcAddr g_gdpa = nullptr;
struct Slot
{
    enum State { Free, Drawing, Submitted, Shown, Retiring };
    State state = Free;
    ComPtr<ID3D11Texture2D> tex;
    ComPtr<IDXGIKeyedMutex> lock;       // taken by whoever uses the shared texture
    ComPtr<ID3D11Query> query;          // when GameMaker's last copy from it is done
    VkImage image = VK_NULL_HANDLE;     // the shared texture
    VkImage own = VK_NULL_HANDLE;       // what Filament draws into; copied over in present()
    VkDeviceMemory memory = VK_NULL_HANDLE, own_memory = VK_NULL_HANDLE;
    VkCommandBuffer copy = VK_NULL_HANDLE;
    VkFence fence = VK_NULL_HANDLE;
    bool fenced = false;
    long long frame = -1;
};
class Platform;
struct Pictures   // of one swap chain
{
    static constexpr int kSlots = 5;
    Slot slots[kSlots];
    int w = 0, h = 0, shown = -1, next = 0;
    std::mutex m;
    std::condition_variable cv;
    long long ids[64] = {};
    unsigned head = 0, tail = 0;
    VkCommandPool pool = VK_NULL_HANDLE;
    VkImage depth = VK_NULL_HANDLE;
    VkDeviceMemory depth_memory = VK_NULL_HANDLE;
    bool made = false;
    std::atomic<bool> gone{false};   // Filament has let go of them
    std::string error;
};
#define VKI(inst, name) auto name = reinterpret_cast<PFN_##name>(gipa()(inst, #name))
#define VKD(name) auto name = reinterpret_cast<PFN_##name>(g_gdpa(getDevice(), #name))

class Platform : public filament::backend::VulkanPlatformWindows
{
public:
    std::string error;
    // Filament frees a swap chain some pictures after engine.destroy: until then its Pictures have to exist. Game's thread only
    std::vector<std::shared_ptr<Pictures>> alive;
    void sweep() { alive.erase(std::remove_if(alive.begin(), alive.end(), [](const auto& p) { return p->gone.load(); }), alive.end()); }
    bool waitFence(VkFence f, uint64_t ns) { VKD(vkWaitForFences); return vkWaitForFences(getDevice(), 1, &f, VK_TRUE, ns) == VK_SUCCESS; }

protected:
    VkPhysicalDevice selectVkPhysicalDevice(VkInstance instance) noexcept override
    {
        // the card GameMaker runs on: shared textures only work on the same one
        LUID luid{};
        ComPtr<IDXGIDevice> dx;
        ComPtr<IDXGIAdapter> ad;
        DXGI_ADAPTER_DESC d{};
        if (SUCCEEDED(vs::d3d::gfx().dev()->QueryInterface(IID_PPV_ARGS(&dx))) && SUCCEEDED(dx->GetAdapter(&ad)) && SUCCEEDED(ad->GetDesc(&d))) luid = d.AdapterLuid;
        VKI(instance, vkEnumeratePhysicalDevices);
        VKI(instance, vkGetPhysicalDeviceProperties2);
        VKI(instance, vkGetDeviceProcAddr);
        g_gdpa = vkGetDeviceProcAddr;
        uint32_t n = 0;
        vkEnumeratePhysicalDevices(instance, &n, nullptr);
        std::vector<VkPhysicalDevice> v(n);
        vkEnumeratePhysicalDevices(instance, &n, v.data());
        for (auto p : v)
        {
            VkPhysicalDeviceIDProperties id{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ID_PROPERTIES};
            VkPhysicalDeviceProperties2 q{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2, &id};
            vkGetPhysicalDeviceProperties2(p, &q);
            if (id.deviceLUIDValid && !std::memcmp(id.deviceLUID, &luid, sizeof luid)) return p;
        }
        error = "no Vulkan driver for GameMaker's graphics card";
        return v.empty() ? VK_NULL_HANDLE : v[0];
    }
    VkDevice createVkDevice(VkDeviceCreateInfo const& info) noexcept override
    {
        std::vector<const char*> ext(info.ppEnabledExtensionNames, info.ppEnabledExtensionNames + info.enabledExtensionCount);
        for (const char* e : {"VK_KHR_external_memory_win32", "VK_KHR_win32_keyed_mutex"})
        {
            bool have = false;
            for (auto x : ext) have |= !std::strcmp(x, e);
            if (!have) ext.push_back(e);
        }
        VkDeviceCreateInfo i = info;
        i.enabledExtensionCount = static_cast<uint32_t>(ext.size());
        i.ppEnabledExtensionNames = ext.data();
        VKI(getInstance(), vkCreateDevice);
        VkDevice d = VK_NULL_HANDLE;
        const VkResult r = vkCreateDevice(getPhysicalDevice(), &i, nullptr, &d);
        if (r != VK_SUCCESS) error = "vkCreateDevice failed " + std::to_string(r);
        return d;
    }

public:
    SwapChainPtr createSwapChain(void* native, uint64_t, VkExtent2D) override
    {
        auto* p = static_cast<Pictures*>(native);
        p->made = make(*p);
        return reinterpret_cast<SwapChainPtr>(p);
    }
    SwapChainBundle getSwapChainBundle(SwapChainPtr h) override
    {
        auto* p = reinterpret_cast<Pictures*>(h);
        SwapChainBundle b;
        b.colors = utils::FixedCapacityVector<VkImage>(Pictures::kSlots);
        for (int i = 0; i < Pictures::kSlots; ++i) b.colors[i] = p->slots[i].own;
        b.depth = p->depth;
        b.colorFormat = VK_FORMAT_R8G8B8A8_UNORM;
        b.depthFormat = VK_FORMAT_D32_SFLOAT;
        b.extent = {static_cast<uint32_t>(p->w), static_cast<uint32_t>(p->h)};
        return b;
    }
    // ---- Filament's driver thread
    VkResult acquire(SwapChainPtr h, ImageSyncData* out) override
    {
        auto& p = *reinterpret_cast<Pictures*>(h);
        std::unique_lock<std::mutex> l(p.m);
        int got = -1;
        const auto find = [&] {
            for (int i = 0; i < Pictures::kSlots; ++i)
                if (p.slots[(p.next + i) % Pictures::kSlots].state == Slot::Free) { got = (p.next + i) % Pictures::kSlots; return true; }
            return false;
        };
        if (!p.cv.wait_for(l, std::chrono::milliseconds(100), find))
        {
            // the game stopped showing frames: take the oldest one that is not on screen
            for (int i = 0; i < Pictures::kSlots; ++i) if (p.slots[i].state == Slot::Submitted && (got < 0 || p.slots[i].frame < p.slots[got].frame)) got = i;
            if (got < 0) got = (p.shown + 1) % Pictures::kSlots;
        }
        Slot& s = p.slots[got];
        if (s.fenced) waitFence(s.fence, 1000000000ull);
        s.state = Slot::Drawing;
        p.next = (got + 1) % Pictures::kSlots;
        out->imageIndex = static_cast<uint32_t>(got);
        out->imageReadySemaphore = VK_NULL_HANDLE;
        return VK_SUCCESS;
    }
    VkResult present(SwapChainPtr h, uint32_t index, VkSemaphore finished) override
    {
        VKD(vkQueueSubmit); VKD(vkResetFences);
        auto& p = *reinterpret_cast<Pictures*>(h);
        Slot& s = p.slots[index];
        vkResetFences(getDevice(), 1, &s.fence);
        const VkPipelineStageFlags stage = VK_PIPELINE_STAGE_ALL_COMMANDS_BIT;
        VkSubmitInfo si{VK_STRUCTURE_TYPE_SUBMIT_INFO};
        si.waitSemaphoreCount = finished ? 1 : 0;
        si.pWaitSemaphores = &finished;
        si.pWaitDstStageMask = &stage;
        const uint64_t key = 0;
        const uint32_t timeout = 1000;
        const KeyedMutexInfo km{static_cast<VkStructureType>(1000075000), nullptr, 1, &s.memory, &key, &timeout, 1, &s.memory, &key};
        si.pNext = &km;
        si.commandBufferCount = 1;
        si.pCommandBuffers = &s.copy;
        const VkResult r = vkQueueSubmit(getGraphicsQueue(), 1, &si, s.fence);
        {
            std::lock_guard<std::mutex> l(p.m);
            s.frame = p.tail != p.head ? p.ids[p.tail++ % 64] : -1;
            s.state = Slot::Submitted;
            s.fenced = r == VK_SUCCESS;
        }
        p.cv.notify_all();
        return r;
    }
    bool hasResized(SwapChainPtr) override { return false; }
    bool isProtected(SwapChainPtr) override { return false; }
    VkResult recreate(SwapChainPtr) override { return VK_SUCCESS; }
    void destroy(SwapChainPtr h) override
    {
        VKD(vkDestroyImage); VKD(vkFreeMemory); VKD(vkDestroyFence); VKD(vkDeviceWaitIdle); VKD(vkDestroyCommandPool);
        auto& p = *reinterpret_cast<Pictures*>(h);
        vkDeviceWaitIdle(getDevice());
        for (Slot& s : p.slots)
        {
            vkDestroyImage(getDevice(), s.image, nullptr);
            vkDestroyImage(getDevice(), s.own, nullptr);
            vkFreeMemory(getDevice(), s.own_memory, nullptr);
            vkFreeMemory(getDevice(), s.memory, nullptr);
            vkDestroyFence(getDevice(), s.fence, nullptr);
        }
        vkDestroyCommandPool(getDevice(), p.pool, nullptr);
        vkDestroyImage(getDevice(), p.depth, nullptr);
        vkFreeMemory(getDevice(), p.depth_memory, nullptr);
        p.gone = true;
    }

private:
    uint32_t memoryType(uint32_t bits, bool local)
    {
        VKI(getInstance(), vkGetPhysicalDeviceMemoryProperties);
        VkPhysicalDeviceMemoryProperties mp{};
        vkGetPhysicalDeviceMemoryProperties(getPhysicalDevice(), &mp);
        for (uint32_t i = 0; i < mp.memoryTypeCount; ++i)
            if ((bits >> i & 1) && (!local || (mp.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT))) return i;
        return local ? memoryType(bits, false) : 0;
    }
    bool make(Pictures& p)
    {
        VKD(vkCreateImage); VKD(vkGetImageMemoryRequirements); VKD(vkAllocateMemory); VKD(vkBindImageMemory); VKD(vkCreateFence);
        const auto fail = [&](const char* what, long r) { p.error = std::string(what) + " failed " + std::to_string(r); return false; };
        VkImageCreateInfo ci{VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
        ci.imageType = VK_IMAGE_TYPE_2D;
        ci.extent = {static_cast<uint32_t>(p.w), static_cast<uint32_t>(p.h), 1};
        ci.mipLevels = ci.arrayLayers = 1;
        ci.samples = VK_SAMPLE_COUNT_1_BIT;
        ci.tiling = VK_IMAGE_TILING_OPTIMAL;
        const auto own = [&](VkFormat f, VkImageUsageFlags use, VkImage& img, VkDeviceMemory& mem) {
            ci.pNext = nullptr; ci.format = f; ci.usage = use;
            if (const VkResult r = vkCreateImage(getDevice(), &ci, nullptr, &img)) return fail("vkCreateImage", r);
            VkMemoryRequirements mr{};
            vkGetImageMemoryRequirements(getDevice(), img, &mr);
            const VkMemoryAllocateInfo ai{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, nullptr, mr.size, memoryType(mr.memoryTypeBits, true)};
            if (const VkResult r = vkAllocateMemory(getDevice(), &ai, nullptr, &mem)) return fail("vkAllocateMemory", r);
            vkBindImageMemory(getDevice(), img, mem, 0);
            return true;
        };
        for (Slot& s : p.slots)
        {
            Microsoft::WRL::ComPtr<IDXGIResource1> res;
            HANDLE h = nullptr;
            HRESULT hr = s.tex.As(&res);
            if (FAILED(hr) || FAILED(hr = res->CreateSharedHandle(nullptr, DXGI_SHARED_RESOURCE_READ | DXGI_SHARED_RESOURCE_WRITE, nullptr, &h))) return fail("CreateSharedHandle", hr);
            const VkExternalMemoryImageCreateInfo ex{VK_STRUCTURE_TYPE_EXTERNAL_MEMORY_IMAGE_CREATE_INFO, nullptr, VK_EXTERNAL_MEMORY_HANDLE_TYPE_D3D11_TEXTURE_BIT};
            ci.pNext = &ex;
            ci.format = VK_FORMAT_R8G8B8A8_UNORM;
            ci.usage = VK_IMAGE_USAGE_TRANSFER_DST_BIT | VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT;
            VkResult r = vkCreateImage(getDevice(), &ci, nullptr, &s.image);
            if (r) { CloseHandle(h); return fail("vkCreateImage (shared)", r); }
            VkMemoryRequirements mr{};
            vkGetImageMemoryRequirements(getDevice(), s.image, &mr);
            const VkMemoryDedicatedAllocateInfo de{VK_STRUCTURE_TYPE_MEMORY_DEDICATED_ALLOCATE_INFO, nullptr, s.image, VK_NULL_HANDLE};
            const ImportWin32 im{VK_STRUCTURE_TYPE_IMPORT_MEMORY_WIN32_HANDLE_INFO_KHR, &de, VK_EXTERNAL_MEMORY_HANDLE_TYPE_D3D11_TEXTURE_BIT, h, nullptr};
            const VkMemoryAllocateInfo ai{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, &im, mr.size, memoryType(mr.memoryTypeBits, true)};
            r = vkAllocateMemory(getDevice(), &ai, nullptr, &s.memory);
            CloseHandle(h);
            if (r) return fail("importing the Direct3D texture", r);
            if ((r = vkBindImageMemory(getDevice(), s.image, s.memory, 0))) return fail("vkBindImageMemory", r);
            if (!own(VK_FORMAT_R8G8B8A8_UNORM, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT | VK_IMAGE_USAGE_TRANSFER_DST_BIT, s.own, s.own_memory)) return false;
            if (!record(p, s)) return fail("the copy commands", 0);
            const VkFenceCreateInfo fi{VK_STRUCTURE_TYPE_FENCE_CREATE_INFO};
            vkCreateFence(getDevice(), &fi, nullptr, &s.fence);
        }
        return own(VK_FORMAT_D32_SFLOAT, VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT, p.depth, p.depth_memory);
    }
    // Filament's picture -> the shared texture, then handed over to "another program" (Direct3D): without that, Intel's
    // driver may leave it in a form only Vulkan can read
    bool record(Pictures& p, Slot& s)
    {
        VKD(vkCreateCommandPool); VKD(vkAllocateCommandBuffers); VKD(vkBeginCommandBuffer); VKD(vkEndCommandBuffer); VKD(vkCmdPipelineBarrier); VKD(vkCmdCopyImage);
        const uint32_t family = getGraphicsQueueFamilyIndex();
        if (!p.pool)
        {
            const VkCommandPoolCreateInfo pi{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO, nullptr, 0, family};
            if (vkCreateCommandPool(getDevice(), &pi, nullptr, &p.pool)) return false;
        }
        const VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO, nullptr, p.pool, VK_COMMAND_BUFFER_LEVEL_PRIMARY, 1};
        if (vkAllocateCommandBuffers(getDevice(), &ai, &s.copy)) return false;
        const VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO, nullptr, VK_COMMAND_BUFFER_USAGE_SIMULTANEOUS_USE_BIT};
        vkBeginCommandBuffer(s.copy, &bi);
        const auto barrier = [&](VkImage i, VkAccessFlags a0, VkAccessFlags a1, VkImageLayout l0, VkImageLayout l1, uint32_t q0, uint32_t q1) {
            const VkImageMemoryBarrier b{VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER, nullptr, a0, a1, l0, l1, q0, q1, i, {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1}};
            vkCmdPipelineBarrier(s.copy, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, 0, 0, nullptr, 0, nullptr, 1, &b);
        };
        const uint32_t ig = VK_QUEUE_FAMILY_IGNORED;
        barrier(s.own, VK_ACCESS_MEMORY_WRITE_BIT, VK_ACCESS_TRANSFER_READ_BIT, VK_IMAGE_LAYOUT_PRESENT_SRC_KHR, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, ig, ig);
        barrier(s.image, 0, VK_ACCESS_TRANSFER_WRITE_BIT, VK_IMAGE_LAYOUT_UNDEFINED, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, ig, ig);
        VkImageCopy c{};
        c.srcSubresource = c.dstSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1};
        c.extent = {static_cast<uint32_t>(p.w), static_cast<uint32_t>(p.h), 1};
        vkCmdCopyImage(s.copy, s.own, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, s.image, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, 1, &c);
        barrier(s.own, VK_ACCESS_TRANSFER_READ_BIT, VK_ACCESS_MEMORY_READ_BIT, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, VK_IMAGE_LAYOUT_PRESENT_SRC_KHR, ig, ig);
        barrier(s.image, VK_ACCESS_TRANSFER_WRITE_BIT, 0, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, VK_IMAGE_LAYOUT_GENERAL, family, VK_QUEUE_FAMILY_EXTERNAL);
        return vkEndCommandBuffer(s.copy) == VK_SUCCESS;
    }
};

struct WinTarget : Target
{
    Platform& vk;
    filament::Engine& engine;
    std::shared_ptr<Pictures> own = std::make_shared<Pictures>();
    Pictures& p = *own;
    filament::SwapChain* chain = nullptr;
    WinTarget(Platform& v, filament::Engine& e) : vk(v), engine(e) {}
    ~WinTarget() override
    {
        if (chain) { engine.destroy(chain); engine.flushAndWait(); }
    }
    bool make(int w, int h, bool transparent, std::string& error)
    {
        p.w = w; p.h = h;
        auto* dev = vs::d3d::gfx().dev();
        for (Slot& s : p.slots)
        {
            D3D11_TEXTURE2D_DESC d{};
            d.Width = static_cast<UINT>(w); d.Height = static_cast<UINT>(h); d.MipLevels = d.ArraySize = 1;
            d.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
            d.SampleDesc.Count = 1;
            d.BindFlags = D3D11_BIND_RENDER_TARGET | D3D11_BIND_SHADER_RESOURCE;
            d.MiscFlags = D3D11_RESOURCE_MISC_SHARED_NTHANDLE | D3D11_RESOURCE_MISC_SHARED_KEYEDMUTEX;
            const D3D11_QUERY_DESC q{D3D11_QUERY_EVENT, 0};
            HRESULT hr = dev->CreateTexture2D(&d, nullptr, &s.tex);
            if (SUCCEEDED(hr)) hr = s.tex.As(&s.lock);
            if (SUCCEEDED(hr)) hr = dev->CreateQuery(&q, &s.query);
            if (FAILED(hr)) { error = vs::d3d::hr_fail("making a shared texture", hr).message; return false; }
        }
        vk.sweep();
        vk.alive.push_back(own);
        chain = engine.createSwapChain(&p, transparent ? filament::SwapChain::CONFIG_TRANSPARENT : 0);
        engine.flushAndWait();
        if (!p.made) { error = p.error; return false; }
        return true;
    }
    // ---- the game's thread
    filament::SwapChain* begin(long long frame) override
    {
        poll();
        std::lock_guard<std::mutex> l(p.m);
        p.ids[p.head++ % 64] = frame;
        return chain;
    }
    void submitted() override {}
    void poll()
    {
        auto* c = vs::d3d::gfx().ctx();
        bool any = false;
        {
            std::lock_guard<std::mutex> l(p.m);
            for (Slot& s : p.slots) if (s.state == Slot::Retiring && c->GetData(s.query.Get(), nullptr, 0, 0) == S_OK) { s.state = Slot::Free; any = true; }
        }
        if (any) p.cv.notify_all();
    }
    void waitDone(long long id) override
    {
        std::unique_lock<std::mutex> l(p.m);
        if (id < 0 || (p.shown >= 0 && p.slots[p.shown].frame >= id)) return;
        int s = -1;
        p.cv.wait_for(l, std::chrono::seconds(30), [&] {   // the first picture waits for the shaders
            for (int i = 0; i < Pictures::kSlots; ++i) if (p.slots[i].state == Slot::Submitted && p.slots[i].frame >= id && (s < 0 || p.slots[i].frame < p.slots[s].frame)) s = i;
            return s >= 0;
        });
        if (s < 0) return;
        const VkFence f = p.slots[s].fence;
        l.unlock();
        vk.waitFence(f, 30000000000ull);
    }
    long long blit(long long waitFor) override
    {
        auto& gfx = vs::d3d::gfx();
        if (waitFor >= 0) waitDone(waitFor);
        int best = -1;
        {
            std::lock_guard<std::mutex> l(p.m);
            for (int i = 0; i < Pictures::kSlots; ++i)
            {
                Slot& s = p.slots[i];
                if (s.state == Slot::Submitted && (best < 0 || s.frame > p.slots[best].frame) && vk.waitFence(s.fence, 0)) best = i;
            }
            if (best >= 0)
            {
                // older finished ones are never shown
                for (Slot& s : p.slots) if (s.state == Slot::Submitted && s.frame < p.slots[best].frame) s.state = Slot::Free;
                if (p.shown >= 0) { p.slots[p.shown].state = Slot::Retiring; gfx.ctx()->End(p.slots[p.shown].query.Get()); }
                p.slots[best].state = Slot::Shown;
                p.shown = best;
            }
        }
        p.cv.notify_all();
        if (p.shown < 0) return -1;
        Slot& s = p.slots[p.shown];
        const bool locked = s.lock->AcquireSync(0, 1000) == S_OK;
        const bool good = !gfx.blit(s.tex.Get(), nullptr, 0, 0, 0).failed();
        if (locked) s.lock->ReleaseSync(0);
        return good && locked ? s.frame : -2;
    }
};

struct WinShare : Share
{
    Platform vk;
    bool start(std::string& error) override
    {
        if (!vs::d3d::gfx().ready()) { error = "GameMaker's Direct3D 11 device is not known"; return false; }
        if (!gipa()) { error = "this PC has no Vulkan driver"; return false; }
        // a card without any: creating an instance would end the program inside Filament
        VKI(nullptr, vkCreateInstance);
        const VkApplicationInfo ai{VK_STRUCTURE_TYPE_APPLICATION_INFO, nullptr, nullptr, 0, nullptr, 0, VK_API_VERSION_1_1};
        const VkInstanceCreateInfo ci{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO, nullptr, 0, &ai};
        VkInstance inst = VK_NULL_HANDLE;
        if (!vkCreateInstance || vkCreateInstance(&ci, nullptr, &inst) != VK_SUCCESS) { error = "this PC has no Vulkan 1.1 driver"; return false; }
        VKI(inst, vkEnumeratePhysicalDevices); VKI(inst, vkGetPhysicalDeviceProperties2); VKI(inst, vkDestroyInstance);
        LUID luid{};
        ComPtr<IDXGIDevice> dx;
        ComPtr<IDXGIAdapter> ad;
        DXGI_ADAPTER_DESC d{};
        if (SUCCEEDED(vs::d3d::gfx().dev()->QueryInterface(IID_PPV_ARGS(&dx))) && SUCCEEDED(dx->GetAdapter(&ad)) && SUCCEEDED(ad->GetDesc(&d))) luid = d.AdapterLuid;
        uint32_t n = 0;
        vkEnumeratePhysicalDevices(inst, &n, nullptr);
        std::vector<VkPhysicalDevice> v(n);
        vkEnumeratePhysicalDevices(inst, &n, v.data());
        bool found = false;
        for (auto p : v)
        {
            VkPhysicalDeviceIDProperties id{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ID_PROPERTIES};
            VkPhysicalDeviceProperties2 q{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2, &id};
            vkGetPhysicalDeviceProperties2(p, &q);
            found |= id.deviceLUIDValid && !std::memcmp(id.deviceLUID, &luid, sizeof luid) && q.properties.apiVersion >= VK_API_VERSION_1_1;
        }
        vkDestroyInstance(inst, nullptr);
        if (!found) error = "the graphics card GameMaker uses has no Vulkan 1.1 driver";
        return found;
    }
    filament::Engine::Backend backend() override { return filament::Engine::Backend::VULKAN; }
    filament::backend::Platform* platform() override { return &vk; }
    std::unique_ptr<Target> target(filament::Engine& e, int w, int h, bool transparent, std::string& error) override
    {
        auto t = std::make_unique<WinTarget>(vk, e);
        if (!t->make(w, h, transparent, error)) return nullptr;
        return t;
    }
    std::string card() override { return vs::d3d::gfx().card() + " (Vulkan)"; }
};
}  // namespace

std::unique_ptr<Share> makeShare() { return std::make_unique<WinShare>(); }
bool filamentPossible() { return true; }
void setGraphics(void* device, void* context) { vs::d3d::gfx().set(static_cast<ID3D11Device*>(device), static_cast<ID3D11DeviceContext*>(context)); }
}  // namespace r3
