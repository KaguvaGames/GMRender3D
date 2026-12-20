// Android: included files are inside the app's package, where only Android's own functions can read them
#include <android/asset_manager.h>
#include <android/asset_manager_jni.h>
#include <jni.h>

#include <cstdint>
#include <string>
#include <vector>

namespace r3
{
namespace { AAssetManager* g_assets = nullptr; std::string g_cache; }
const std::string& cacheFolder() { return g_cache; }   // Android may empty it at any time
std::vector<std::uint8_t> readAsset(const std::string& path)
{
    std::vector<std::uint8_t> d;
    AAsset* a = g_assets && !path.empty() && path[0] != '/' ? AAssetManager_open(g_assets, path.c_str(), AASSET_MODE_STREAMING) : nullptr;
    if (!a) return d;
    d.resize(static_cast<std::size_t>(AAsset_getLength64(a)));
    std::size_t done = 0;
    while (done < d.size())
    {
        const int n = AAsset_read(a, d.data() + done, d.size() - done);
        if (n <= 0) break;
        done += static_cast<std::size_t>(n);
    }
    AAsset_close(a);
    if (done != d.size()) d.clear();
    return d;
}
}  // namespace r3

// AndroidSource/Java/GMRender3DFiles.java calls this when the game starts
extern "C" JNIEXPORT void JNICALL Java_com_gamemaker_render3d_GMRender3DFiles_nativeAttach(JNIEnv* env, jclass, jobject assets, jstring cache)
{
    if (const char* s = cache ? env->GetStringUTFChars(cache, nullptr) : nullptr)
    {
        r3::g_cache = s;
        env->ReleaseStringUTFChars(cache, s);
    }
    if (!r3::g_assets) r3::g_assets = AAssetManager_fromJava(env, env->NewGlobalRef(assets));   // the reference keeps it alive
}
