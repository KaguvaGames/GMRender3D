/// @desc
if (run != undefined) run.step();
if (render3d_is_ready() && (run == undefined || run[$ "own_time"] == undefined)) render3d_update(min(delta_time / 1000000, 0.1));
if (page != undefined) page.step();
