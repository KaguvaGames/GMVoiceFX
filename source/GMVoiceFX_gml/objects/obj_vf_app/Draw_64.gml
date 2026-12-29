/// @desc Texts and buttons
if (page != undefined)
{
    page.draw();
    if (page != undefined && !film)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 40, "GMVoiceFX", c_white, 72, fa_center);
demo_text(DEMO_W / 2, 146, "Changes voices and other sounds, live and beforehand", DEMO_SOFT, 28, fa_center);
var _cards = [
    ["cast", "One line, six voices", "The same recording as a robot, a monster, a ghost..."],
    ["voices", "22 ready voices", "Robot, monster, radio, cave...\nand speed without pitch"],
    ["chain", "Make your own", "Effects one after the other,\nmoved while the sound plays"],
    ["speed", "Speed", "What each effect costs\non this computer"],
    ["tests", "Self-test", "Measures every effect,\nwrong input, damaged files"]];
var _go = "";
for (var _i = 0; _i < 5; _i++)
{
    var _x = _i == 0 ? 70 : 70 + ((_i - 1) mod 2) * 580, _y = _i == 0 ? 214 : 338 + ((_i - 1) div 2) * 160, _w = _i == 0 ? 1140 : 560, _h = _i == 0 ? 108 : 144;
    var _over = demo_mouse_in(_x, _y, _w, _h);
    demo_round(_x, _y, _w, _h, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 16, 8, _h - 32, [DEMO_WARM, DEMO_COOL, DEMO_HOT, DEMO_GOOD, DEMO_BAD][_i], 6);
    demo_text(_x + 32, _y + 8, _cards[_i][1], c_white, 36);
    demo_text(_x + 32, _y + 56, _cards[_i][2], DEMO_SOFT, 24);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
var _ready = voicefx_is_ready();
demo_text(DEMO_W / 2, 668, _ready ? $"{voicefx_get_version()}. The voices were made with GMPiper: nobody's real voice" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
