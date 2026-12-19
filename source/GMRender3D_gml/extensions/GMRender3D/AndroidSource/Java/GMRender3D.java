package ${YYAndroidPackageName};
import com.gamemaker.render3d.GMRender3DFiles;

public final class GMRender3D extends GMRender3DInternal {
    public GMRender3D() {
        GMRender3DFiles.attach(RunnerActivity.CurrentActivity);
    }
}
