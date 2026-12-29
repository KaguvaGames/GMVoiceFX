// The demo's buttons, sliders and texts, and its sounds. The pages are in scr_vf_pages, the autotest in scr_vf_tests.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the Android and iOS scripts turn it on: there are no environment variables
#macro Autotest:DEMO_AUTOTEST true // the configuration Autotest does too
#macro DEMO_BACK #12161f
#macro DEMO_PANEL #1b2230
#macro DEMO_LINE #2d3850
#macro DEMO_TEXT #e8eef8
#macro DEMO_SOFT #8b9ab5
#macro DEMO_HOT #ffb454
#macro DEMO_WARM #ff8c6b
#macro DEMO_COOL #5cc8ff
#macro DEMO_GOOD #7bdc9a
#macro DEMO_BAD #ff7a7a

/// @param {Real} _size height of the letters' line in pixels
function demo_text(_x, _y, _text, _color = DEMO_TEXT, _size = 24, _align = fa_left)
{
    draw_set_font(fnt_vf);
    draw_set_halign(_align);
    var _s = _size / 32;
    draw_text_transformed_color(_x, _y, _text, _s, _s, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_round(_x, _y, _w, _h, _color, _r = 12)
{
    draw_roundrect_color_ext(_x, _y, _x + _w - 1, _y + _h - 1, _r, _r, _color, _color, false);
}
function demo_dot(_x, _y, _r, _color) { draw_circle_color(_x, _y, _r, _color, _color, false); }
function demo_mouse_in(_x, _y, _w, _h)
{
    return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
}
/// A button: true when it was clicked or touched just now. _color: for buttons that do something else than their neighbours
function demo_button(_x, _y, _w, _h, _text, _lit = false, _size = 24, _color = undefined)
{
    var _over = demo_mouse_in(_x, _y, _w, _h);
    if (_color == undefined) _color = _lit ? #2c6e93 : (_over ? #35435f : #27324a);
    else if (_over) _color = merge_color(_color, c_white, 0.15);
    demo_round(_x, _y, _w, _h, _color);
    demo_text(_x + _w / 2, _y + _h / 2 - _size * 0.68, _text, _lit ? c_white : DEMO_TEXT, _size, fa_center);
    return _over && mouse_check_button_pressed(mb_left) && !obj_vf_app.autotest;
}
/// Play or pause: green while it waits, orange while it plays. The same on every page
function demo_play_button(_x, _y, _w, _h, _player)
{
    var _on = _player.is_playing();
    if (!demo_button(_x, _y, _w, _h, _on ? "Pause" : "Play", true, 24, _on ? #a8622a : #2f7d57)) return;
    if (_on) _player.pause();
    else _player.play();
}
/// A slider. Returns the value it has now. _octaves: it moves in octaves, for Hz and ms
function demo_slider(_key, _x, _y, _w, _name, _value, _low, _high, _digits = 2, _octaves = false)
{
    static _held = "";
    if (!mouse_check_button(mb_left)) _held = "";
    if (mouse_check_button_pressed(mb_left) && demo_mouse_in(_x - 10, _y, _w + 20, 56) && !obj_vf_app.autotest) _held = _key;
    if (_held == _key) 
    {
        var _to = clamp((device_mouse_x_to_gui(0) - _x) / _w, 0, 1);
        _value = _octaves ? _low * power(_high / _low, _to) : lerp(_low, _high, _to);
    }
    var _at = _x + _w * clamp(_octaves ? ln(_value / _low) / ln(_high / _low) : (_value - _low) / (_high - _low), 0, 1);
    demo_text(_x, _y, _name, DEMO_SOFT, 20);
    demo_text(_x + _w, _y, string_format(_value, 1, _digits), DEMO_TEXT, 20, fa_right);
    demo_round(_x, _y + 36, _w, 8, DEMO_LINE, 6);
    demo_round(_x, _y + 36, max(8, _at - _x), 8, DEMO_COOL, 6);
    demo_dot(_at, _y + 40, 11, c_white);
    return _value;
}
/// What the recordings say: name, words, the man's file, the woman's file. Made with GMPiper, nobody spoke them
function demo_lines()
{
    static _all = [
        ["Lighthouse", "Hello captain! The old lighthouse needs three new lamps, some paint, and a keeper who never sleeps.", "joe", "kristin_captain"],
        ["Sea shells", "She sells sea shells by the shore. Do you really think the dragon is going to share his treasure with us?", "joe_shells", "kristin"],
        ["Guard", "Stop right there! This area is closed. Show me your hands, and nobody gets hurt.", "joe_guard", "kristin_guard"],
        ["Villain", "You are too late, hero. The castle is mine, and the night will never end.", "joe_villain", "kristin_villain"],
        ["Pilot", "Control, this is Falcon seven. We have a problem with the left engine. Requesting permission to land.", "joe_pilot", "kristin_pilot"],
        ["Shopkeeper", "Welcome, traveller! I have potions, maps, and one very suspicious sword. What would you like?", "joe_shop", "kristin_shop"],
        ["Countdown", "Ten seconds to launch. Five. Four. Three. Two. One. Lift off!", "joe_countdown", "kristin_countdown"]
    ];
    return _all;
}
/// A recording. _who: 0 = a man, 1 = a woman. _line: which text, the first one each of them has when it is left out
/// @returns {Struct.VoicefxSound}
function demo_speech(_who, _line = _who) { return voicefx_wav_load($"voicefx/{demo_lines()[_line][2 + _who]}.wav"); }

/// The loudest sample of each of _n parts of a sound, 0 to 1
function demo_peaks(_sound, _n)
{
    var _s = voicefx_sound_convert(_sound, _sound.rate, 1, VoicefxFormat.F32), _all = array_create(_n, 0);
    for (var _i = 0; _i < _s.frames; _i += 5) // every fifth is enough for a picture
    {
        var _at = min(_n - 1, _i * _n div _s.frames);
        _all[_at] = max(_all[_at], abs(buffer_peek(_s.buffer, _i * 4, buffer_f32)));
    }
    _s.destroy();
    return _all;
}
function demo_wave(_x, _y, _w, _h, _peaks, _color, _part = 1)
{
    demo_round(_x, _y, _w, _h, #171d2a, 12);
    var _n = array_length(_peaks), _step = _w * _part / max(1, _n);
    for (var _i = 0; _i < _n; _i++)
    {
        var _r = max(1, _peaks[_i] * (_h / 2 - 6));
        draw_rectangle_color(_x + _i * _step, _y + _h / 2 - _r, _x + _i * _step + max(1, _step - 1.5), _y + _h / 2 + _r, _color, _color, _color, _color, false);
    }
}
/// "old_radio" > "Old radio"
function demo_nice(_name)
{
    if (_name == "eq") return "EQ";
    if (_name == "pitch_hq") return "Pitch HQ";
    _name = string_replace_all(_name, "_", " ");
    return string_upper(string_char_at(_name, 1)) + string_delete(_name, 1, 1);
}
