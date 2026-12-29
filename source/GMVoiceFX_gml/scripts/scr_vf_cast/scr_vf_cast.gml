// One line, six voices: the same recording for six characters. voicefx_sound_change makes the five other sounds from it in the
// beginning; the mouths follow the loudness of the sound that is heard. The characters are drawn by the shader shd_vf_cast.

/// The widest picture that this graphics card draws in less than 26 ms
function cast_best_width(_sizes, _draw)
{
    surface_getpixel(_draw(320), 2, 2);             // the first picture also makes the shader ready
    var _t0 = get_timer(), _s = -1;
    repeat (4) _s = _draw(480);
    surface_getpixel(_s, 2, 2);
    var _ms = (get_timer() - _t0) / 4000, _best = _sizes[0];
    for (var _i = 1; _i < array_length(_sizes); _i++) if (_ms * sqr(_sizes[_i] / 480) < 26) _best = _sizes[_i];
    return _best;
}

/// @param {Bool} _film true: writes the pictures and the sounds of a film to the folder show in the save folder, silently
function DemoCastPage(_film = false) constructor
{
    title = "";
    done = false;
    film = _film;
    frame = 0;
    seconds = 0;
    line = 3;
    who = 0;
    clock = -0.7;                   // seconds of the sound that runs. Below 0: before it
    talking = true;
    playing = -1;
    wide = 0;
    canvas = -1;
    before = -1;                    // the last picture of the one who spoke before, sliding away
    slide = 1;
    faces = array_create(6, -1);
    turn_of = 0;
    mouth = 0;
    loud = 0;
    cast = [
        { name: "The recording", voice: undefined, tone: #ffc27a, says: "one voice, recorded once" },
        { name: "Robot", voice: VoicefxVoice.Robot, tone: #5ce1ff, says: "VoicefxVoice.Robot" },
        { name: "Monster", voice: VoicefxVoice.Monster, tone: #c98bff, says: "VoicefxVoice.Monster" },
        { name: "Chipmunk", voice: VoicefxVoice.Chipmunk, tone: #ffd36b, says: "VoicefxVoice.Chipmunk" },
        { name: "Ghost", voice: VoicefxVoice.Ghost, tone: #a9c1ff, says: "VoicefxVoice.Ghost" },
        { name: "Radio", voice: VoicefxVoice.Radio, tone: #ff9a7a, says: "VoicefxVoice.Radio" }];

    static free_sounds = function()
    {
        audio_stop_sound(playing);
        for (var _i = 0; _i < 6; _i++) if (variable_struct_exists(cast[_i], "sound")) cast[_i].sound.destroy();
    };

    /// The same line for everybody
    static prepare = function(_line)
    {
        line = _line;
        var _speech = demo_speech(0, _line);
        for (var _i = 0; _i < 6; _i++)
        {
            var _c = cast[_i], _chain = voicefx_chain_create(_speech.rate, 1);
            if (_c.voice != undefined) voicefx_chain_set_voice(_chain, _c.voice);
            _c.sound = voicefx_sound_change(_speech, _chain, 1, 0.5);
            voicefx_chain_destroy(_chain);
            // how loud it is, 60 times a second
            var _all = demo_peaks(_c.sound, max(1, ceil(_c.sound.seconds * 60))), _top = 0.05;
            for (var _k = 0; _k < array_length(_all); _k++) _top = max(_top, _all[_k]);
            for (var _k = 0; _k < array_length(_all); _k++) _all[_k] /= _top;
            _c.loud = _all;
            _c.waves = demo_peaks(_c.sound, 90);
            if (film) voicefx_wav_save(_c.sound, $"show/{_i}.wav");
        }
        _speech.destroy();
        who = 0;
        clock = -0.7;
        talking = true;
    };

    static speak = function(_who)
    {
        if (!film) audio_stop_sound(playing);
        playing = -1;
        if (surface_exists(canvas))
        {
            if (!surface_exists(before) || surface_get_width(before) != surface_get_width(canvas))
            {
                if (surface_exists(before)) surface_free(before);
                before = surface_create(surface_get_width(canvas), surface_get_height(canvas));
            }
            surface_copy(before, 0, 0, canvas);
            slide = 0;
        }
        who = _who;
        clock = -0.35;
        talking = true;
    };

    static level_at = function(_c, _t)
    {
        var _k = floor(_t * 60);
        return _k < 0 || _k >= array_length(_c.loud) ? 0 : _c.loud[_k];
    };

    static scene = function() {};

    static step = function(_dt)
    {
        seconds += _dt;
        slide = min(1, slide + _dt * 3.2);
        var _c = cast[who], _was = clock;
        clock += _dt;
        if (talking && _was < 0 && clock >= 0)
        {
            clock = 0;
            if (!film) playing = _c.sound.play();
        }
        if (playing >= 0 && audio_is_playing(playing)) clock = audio_sound_get_track_position(playing);     // the mouth follows the sound, not the clock
        else if (talking && !film && clock > 0.3 && playing >= 0) clock = max(clock, _c.sound.seconds);
        var _v = talking ? level_at(_c, clock + 0.02) : 0;
        loud = lerp(loud, _v, 1 - exp(-_dt * 14));
        mouth = lerp(mouth, _v > 0.06 ? 0.15 + 0.85 * power(_v, 0.7) : 0, 1 - exp(-_dt * 26));
        if (talking && clock > _c.sound.seconds + 0.05)
        {
            if (who < 5) speak(who + 1);
            else talking = false;
        }
        done = seconds > 1.6;
        if (film) return;
        for (var _i = 0; _i < 6; _i++) if (keyboard_check_pressed(ord("1") + _i)) speak(_i);
        if (keyboard_check_pressed(vk_space)) speak(talking ? who : 0);
        var _to = keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left);
        if (_to != 0)
        {
            free_sounds();
            prepare((line + _to + array_length(demo_lines())) mod array_length(demo_lines()));
        }
    };

    /// _i: which character, _speaks: with the mouth, _near: 1.9 for the big picture
    static portrait = function(_surface, _i, _speaks, _near)
    {
        var _w = surface_get_width(_surface), _h = surface_get_height(_surface), _t = seconds + _i * 1.7;
        var _blink = frac(_t * 0.31 + 0.13 * sin(_t * 0.7)) > 0.965 ? 1 : 0;
        var _yaw = 0.16 * sin(_t * 0.9) + 0.07 * sin(_t * 2.3), _nod = 0.05 * sin(_t * 1.3), _tilt = 0.05 * sin(_t * 0.7), _hop = 0.02 * sin(_t * 1.6);
        if (_speaks)
        {
            _yaw += 0.10 * sin(_t * 3.1) * loud;
            _nod += 0.10 * loud * sin(_t * 5.3) - 0.03 * loud;
            _tilt += 0.06 * loud * sin(_t * 4.1);
            _hop += 0.04 * loud;
        }
        else _yaw += clamp((who - _i) * 0.16, -0.5, 0.5);      // the others look at the one who speaks
        if (_i == 1) { _yaw = round(_yaw * 14) / 14 * 0.6 + _yaw * 0.4; _nod *= 0.5; }     // a robot moves in steps
        if (_i == 3) _hop += 0.05 * loud * _speaks * abs(sin(_t * 9));
        if (_i == 4) _hop += 0.09 * sin(_t * 1.1);
        surface_set_target(_surface);
        shader_set(shd_vf_cast);
        shader_set_uniform_f(shader_get_uniform(shd_vf_cast, "u_view"), _w / _h, _t, _i, _near);
        shader_set_uniform_f(shader_get_uniform(shd_vf_cast, "u_talk"), _speaks ? mouth : 0, _blink, _speaks ? clamp(loud * 1.3, 0, 1) : 0, _speaks ? loud : 0);
        shader_set_uniform_f(shader_get_uniform(shd_vf_cast, "u_head"), _yaw, _nod, _tilt, _hop);
        gpu_set_blendenable(false);
        draw_primitive_begin_texture(pr_trianglestrip, -1);
        draw_vertex_texture(0, 0, 0, 0);
        draw_vertex_texture(_w, 0, 1, 0);
        draw_vertex_texture(0, _h, 0, 1);
        draw_vertex_texture(_w, _h, 1, 1);
        draw_primitive_end();
        gpu_set_blendenable(true);
        shader_reset();
        surface_reset_target();
        return _surface;
    };
    static big = function(_pixels)
    {
        if (surface_exists(canvas) && surface_get_width(canvas) != _pixels) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_pixels, round(_pixels * DEMO_H / DEMO_W));
        return portrait(canvas, who, true, 2.55);
    };

    static draw = function()
    {
        if (wide == 0) wide = film ? DEMO_W : cast_best_width([360, 480, 640, 800, 960, 1280], method(self, function(_p) { return big(_p); }));
        big(wide);
        // the small pictures: one of them is drawn again in each frame
        for (var _i = 0; _i < 6; _i++)
        {
            var _new = !surface_exists(faces[_i]);
            if (_new) faces[_i] = surface_create(144, 144);
            if (_new || film || turn_of == _i) portrait(faces[_i], _i, _i == who, 2.35);
        }
        turn_of = (turn_of + 1) mod 6;

        gpu_push_state();
        gpu_set_tex_filter(true);
        gpu_set_blendenable(false);
        var _s = 1 - power(1 - slide, 3), _c = cast[who];
        if (_s < 1 && surface_exists(before)) draw_surface_stretched(before, -DEMO_W * _s, 0, DEMO_W, DEMO_H);
        draw_surface_stretched(canvas, DEMO_W * (1 - _s), 0, DEMO_W, DEMO_H);
        gpu_set_blendenable(true);

        if (who == 0 && _s >= 1) demo_text(1090, 76, "ON AIR", c_white, 46, fa_center);
        // who it is, and its sound
        draw_set_alpha(0.55);
        draw_roundrect_color_ext(28, 88, 392, 266, 20, 20, c_black, c_black, false);
        draw_set_alpha(1);
        demo_text(50, 94, _c.name, c_white, 46);
        demo_text(52, 152, _c.says, _c.tone, 21);
        var _n = array_length(_c.waves), _at = clamp(clock / _c.sound.seconds, 0, 1);
        for (var _i = 0; _i < _n; _i++)
        {
            var _r = max(1, _c.waves[_i] * 30), _x = 52 + _i * 3.5, _k = _i / _n < _at ? _c.tone : #6b7488;
            draw_rectangle_color(_x, 222 - _r, _x + 1.5, 222 + _r, _k, _k, _k, _k, false);
        }
        // the cast
        for (var _i = 0; _i < 6; _i++)
        {
            var _on = _i == who, _z = _on ? 116 : 92, _x = DEMO_W / 2 + (_i - 2.5) * 124 - _z / 2, _y = 646 - _z / 2;
            demo_round(_x - 5, _y - 5, _z + 10, _z + 10, _on ? cast[_i].tone : #10131c, 22);
            draw_surface_stretched_ext(faces[_i], _x, _y, _z, _z, _on ? c_white : #a8adb8, 1);
            if (!film && demo_mouse_in(_x, _y, _z, _z) && mouse_check_button_pressed(mb_left) && !obj_vf_app.autotest) speak(_i);
        }
        gpu_pop_state();
        // what they say
        draw_set_alpha(0.55);
        draw_roundrect_color_ext(DEMO_W / 2 - 420, 512, DEMO_W / 2 + 420, 562, 18, 18, c_black, c_black, false);
        draw_set_alpha(1);
        demo_text(DEMO_W / 2, 519, demo_lines()[line][1], c_white, line == 3 ? 25 : 19, fa_center);
        if (!film)
        {
            demo_text(DEMO_W - 30, 20, "1 to 6 or a click: who speaks", #d5def0, 19, fa_right);
            demo_text(DEMO_W - 30, 44, "Left and right: another line", #d5def0, 19, fa_right);
        }
        else
        {
            screen_save("show/" + string_replace_all(string_format(frame, 4, 0), " ", "0") + ".png");
            frame++;
            if (!talking && clock > cast[5].sound.seconds + 1) { show_debug_message("GVF: film done"); game_end(); }
        }
    };

    static clean = function()
    {
        free_sounds();
        if (surface_exists(canvas)) surface_free(canvas);
        if (surface_exists(before)) surface_free(before);
        for (var _i = 0; _i < 6; _i++) if (surface_exists(faces[_i])) surface_free(faces[_i]);
    };

    if (film)
    {
        if (directory_exists("show")) directory_destroy("show");
        directory_create("show");
    }
    prepare(3);
}
