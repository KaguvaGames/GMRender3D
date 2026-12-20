package com.gamemaker.render3d;

import android.content.Context;
import android.content.res.AssetManager;

// Gives the C++ side the app's included files, and a folder for what it may keep between starts
// (source/src/android/r3_files_android.cpp)
public final class GMRender3DFiles {
    private static native void nativeAttach(AssetManager assets, String cache);

    public static void attach(Context c) {
        if (c == null) return;
        System.loadLibrary("GMRender3D");
        java.io.File cache = c.getApplicationContext().getCacheDir();
        nativeAttach(c.getApplicationContext().getAssets(), cache == null ? "" : cache.getAbsolutePath());
    }
}
