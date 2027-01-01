/// @desc
if (run != undefined) { if (page != undefined && run.buttons) { page.gui(); r3_button(16, 16, 190, 60, "< Back to menu"); } run.draw(); }
else if (page != undefined)
{
    page.gui();
    if (page != undefined && (r3_button(16, 16, 190, 60, "< Back to menu") || keyboard_check_pressed(vk_escape))) open(undefined);
}
else
{
    r3_text(R3_W / 2, 60, "GMRender3D", c_white, 2.4, fa_center);
    r3_text(R3_W / 2, 112, "Tap or click a page. The same scenes work on both paths.", #9fb0c0, 1.2, fa_center);
    var _pages = [["The villa: eight shows", R3Villa], ["A room and a fox that walks", R3Room], ["Materials", R3Materials], ["Many moving objects", R3Many]];
    if (render3d_is_ready()) for (var _i = 0; _i < array_length(_pages); _i++)
    {
        global.r3_page = _pages[_i][1];
        if (r3_button(R3_W / 2 - 260, 140 + _i * 78, 520, 66, _pages[_i][0]) || keyboard_check_pressed(ord("1") + _i)) { open(function() { return new global.r3_page(); }); exit; }
    }
    r3_text(R3_W / 2, 470, "Who draws", c_white, 1.3, fa_center);
    if (r3_button(R3_W / 2 - 260, 500, 250, 64, "Filament", path == Render3DPath.Filament, render3d_supports(Render3DPath.Filament))) start(Render3DPath.Filament);
    if (r3_button(R3_W / 2 + 10, 500, 250, 64, "GameMaker's shaders", path == Render3DPath.Light)) start(Render3DPath.Light);
    r3_text(R3_W / 2, 590, render3d_is_ready() ? $"{render3d_get_version()}   {render3d_get_card()}" : message, #9fb0c0, 1, fa_center);
    if (message != "" && render3d_is_ready()) r3_text(R3_W / 2, 620, message, #e07a5f, 1, fa_center);
}
