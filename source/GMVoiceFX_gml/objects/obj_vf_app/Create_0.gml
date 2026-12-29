/// The demo's controller: the menu, one page at a time, and the autotest
page = undefined;
page_w = 0;
page_h = 0;
draw_set_circle_precision(24);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMVOICEFX_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every
// page, then the log file, and the game ends. GMVOICEFX_SPEED=1 or ?speed=1: only the speed page, with more rounds
var _desktop = os_browser == browser_not_a_browser;
autotest = DEMO_AUTOTEST || (_desktop && environment_get_variable("GMVOICEFX_AUTOTEST") != "");
speed = _desktop && environment_get_variable("GMVOICEFX_SPEED") != "";
for (var _i = 0; _i <= parameter_count(); _i++)
{
    if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
    if (string_pos("speed", parameter_string(_i)) > 0) speed = true;
}
// GMVOICEFX_SHOW=1: writes the film of the cast, 30 pictures a second, and its six sounds to the folder show in the save folder
film = _desktop && environment_get_variable("GMVOICEFX_SHOW") != "";
if (speed) autotest = true;
if (autotest || film) audio_master_gain(0); // nobody hears a test
order = speed ? ["speed"] : ["tests", "cast", "voices", "chain", "menu", "speed"];
turn = -1;
frames = 0;
shot = "";
started = false;

open_page = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "cast": page = new DemoCastPage(film); break;
        case "voices": page = new DemoVoicesPage(autotest); break;
        case "chain": page = new DemoChainPage(autotest); break;
        case "speed": page = new DemoSpeedPage(); break;
        case "tests": page = new DemoTestsPage(); break;
    }
};

if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GVF: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmvoicefx_autotest_log.txt");
        if (variable_global_exists("vf_state")) for (var _i = 0; _i < array_length(global.vf_state.lines); _i++) file_text_write_string(_f, global.vf_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
