// Android: keeps the shaders that the graphics driver has compiled, so that the next start of the game need not compile them again.
// One file for each, in the app's cache folder: the key, the driver's program, and a sum that finds a damaged file.
// A new driver gets a folder of its own, and the old one is thrown away.
#pragma once
#include <android/log.h>
#include <dirent.h>
#include <sys/stat.h>
#include <unistd.h>

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <mutex>
#include <string>
#include <vector>

namespace r3
{
const std::string& cacheFolder();   // r3_files_android.cpp
class KeptShaders
{
public:
    static constexpr std::size_t kMost = 96u << 20;   // bytes of all files; nothing more is kept after that
    // driver: what the graphics driver says of itself
    void open(const std::string& driver, int formats)
    {
        if (cacheFolder().empty() || formats <= 0)
        {
            __android_log_print(ANDROID_LOG_INFO, "GMRender3D", "compiled shaders are not kept: %s", formats <= 0 ? "the graphics driver cannot give them out" : "no cache folder");
            return;
        }
        const std::string base = cacheFolder() + "/gmrender3d_shaders", mine = hex(sum(driver.data(), driver.size()));
        mkdir(base.c_str(), 0700);
        for (const std::string& n : names(base))
            if (n != mine)
            {
                for (const std::string& f : names(base + "/" + n)) unlink((base + "/" + n + "/" + f).c_str());
                rmdir((base + "/" + n).c_str());
            }
        const std::string d = base + "/" + mine;
        mkdir(d.c_str(), 0700);
        int files = 0;
        for (const std::string& f : names(d))
        {
            struct stat s{};
            if (f.find(".new") != std::string::npos) unlink((d + "/" + f).c_str());   // the game ended while it was written
            else if (!stat((d + "/" + f).c_str(), &s)) { bytes_ += static_cast<std::size_t>(s.st_size); ++files; }
        }
        folder_ = d;
        __android_log_print(ANDROID_LOG_INFO, "GMRender3D", "%d compiled shaders kept from earlier starts, %zu KB", files, bytes_ >> 10);
    }
    bool on() const { return !folder_.empty(); }
    // Filament's thread
    void put(const void* key, std::size_t ks, const void* value, std::size_t vs)
    {
        const std::lock_guard<std::mutex> l(m_);
        if (!vs || ks > 4096 || bytes_ + vs > kMost) return;
        const std::string name = file(key, ks), tmp = name + ".new";
        std::FILE* f = std::fopen(tmp.c_str(), "wb");
        if (!f) return;
        const Head h{kMagic, static_cast<std::uint32_t>(ks), static_cast<std::uint64_t>(vs), sum(value, vs)};
        bool good = std::fwrite(&h, sizeof h, 1, f) == 1 && std::fwrite(key, 1, ks, f) == ks && std::fwrite(value, 1, vs, f) == vs;
        good = !std::fclose(f) && good;
        if (good && !std::rename(tmp.c_str(), name.c_str())) bytes_ += vs + ks + sizeof h;   // one that was there is counted twice: it only ends sooner
        else unlink(tmp.c_str());
    }
    // the size of the value; it is only copied if it fits
    std::size_t get(const void* key, std::size_t ks, void* value, std::size_t room)
    {
        const std::lock_guard<std::mutex> l(m_);
        const std::string name = file(key, ks);
        std::FILE* f = std::fopen(name.c_str(), "rb");
        if (!f) return 0;
        Head h{};
        std::vector<char> k(ks), v;
        bool good = std::fread(&h, sizeof h, 1, f) == 1 && h.magic == kMagic && h.key == ks && h.value > 0 && h.value <= kMost && std::fread(k.data(), 1, ks, f) == ks && !std::memcmp(k.data(), key, ks);
        if (good && h.value <= room)
        {
            v.resize(static_cast<std::size_t>(h.value));
            good = std::fread(v.data(), 1, v.size(), f) == v.size() && sum(v.data(), v.size()) == h.sum;
            if (good) std::memcpy(value, v.data(), v.size());
        }
        std::fclose(f);
        if (!good) { unlink(name.c_str()); return 0; }
        return static_cast<std::size_t>(h.value);
    }

private:
    struct Head { std::uint32_t magic, key; std::uint64_t value, sum; };
    static constexpr std::uint32_t kMagic = 0x31533352u;   // R3S1
    std::mutex m_;
    std::string folder_;
    std::size_t bytes_ = 0;
    static std::uint64_t sum(const void* p, std::size_t n)
    {
        std::uint64_t h = 1469598103934665603ull;
        const auto* b = static_cast<const unsigned char*>(p);
        for (; n >= 8; n -= 8, b += 8) { std::uint64_t w; std::memcpy(&w, b, 8); h = (h ^ w) * 1099511628211ull; h ^= h >> 29; }
        for (; n; --n, ++b) h = (h ^ *b) * 1099511628211ull;
        return h;
    }
    static std::string hex(std::uint64_t v) { char s[20]; std::snprintf(s, sizeof s, "%016llx", static_cast<unsigned long long>(v)); return s; }
    std::string file(const void* key, std::size_t ks) const { return folder_ + "/" + hex(sum(key, ks)); }
    static std::vector<std::string> names(const std::string& folder)
    {
        std::vector<std::string> all;
        if (DIR* d = opendir(folder.c_str()))
        {
            while (const dirent* e = readdir(d)) if (e->d_name[0] != '.') all.emplace_back(e->d_name);
            closedir(d);
        }
        return all;
    }
};
}  // namespace r3
