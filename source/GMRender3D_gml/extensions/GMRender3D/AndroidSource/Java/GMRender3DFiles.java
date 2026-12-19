package com.gamemaker.render3d;

import android.content.Context;
import android.content.res.AssetManager;

// Gives the C++ side the app's included files (source/src/android/r3_files_android.cpp)
public final class GMRender3DFiles {
    private static native void nativeAttach(AssetManager assets);

    public static void attach(Context c) {
        if (c == null) return;
        System.loadLibrary("GMRender3D");
        nativeAttach(c.getApplicationContext().getAssets());
    }
}
