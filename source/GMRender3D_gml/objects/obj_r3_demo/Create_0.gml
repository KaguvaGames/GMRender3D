/// The demo's controller: a menu, one page at a time, and the autotest
display_set_gui_size(R3_W, R3_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(R3_W, R3_H);
surface_resize(application_surface, R3_W, R3_H);
application_surface_draw_enable(true);

page = undefined;       // undefined: the menu
message = "";
path = Render3DPath.Best;

start = function(_path)
{
    if (page != undefined) { page.clean(); page = undefined; }
    render3d_end();
    var _r = render3d_init(_path);
    message = _r == Render3DError.Ok ? "" : render3d_last_error();
    if (_r == Render3DError.Ok) path = render3d_get_path();
    return _r == Render3DError.Ok;
};
open = function(_make)
{
    if (page != undefined) page.clean();
    page = _make != undefined ? _make() : undefined;
};

// Unattended run: GMRENDER3D_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser
autotest = R3_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMRENDER3D_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
run = undefined;
shot = "";
if (autotest)
{
    run = new R3Autotest(id);
    exception_unhandled_handler(function(_e)
    {
        show_debug_message($"R3: exception {_e.message} {_e.longMessage} {_e.stacktrace}");
        if (variable_global_exists("r3_run")) global.r3_run.write($"{_e.message}\nRESULT=FAIL\n");
        return 1;
    });
}
else if (os_browser == browser_not_a_browser && environment_get_variable("GMRENDER3D_SPEED") != "") run = new R3Speed(id);
// Films one show of the villa: tools/mac/r3_film.sh
else if (os_browser == browser_not_a_browser && environment_get_variable("GMRENDER3D_FILM") != "") run = new R3Film(id, environment_get_variable("GMRENDER3D_FILM"));
else if (!start(Render3DPath.Best)) start(Render3DPath.Light);
