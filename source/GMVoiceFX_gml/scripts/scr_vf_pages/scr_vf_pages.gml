// The demo's pages. Each has title, step(seconds), scene(), draw() and clean()

/// All ready voices, played live
function DemoVoicesPage(_still) constructor
{
    title = "22 ready voices";
    still = _still;
    who = 0;  // 0 = a man, 1 = a woman
    line = 0; // which text
    voice = VoicefxVoice.Robot;
    fast = 1;
    speech = demo_speech(who, line);
    player = undefined;
    before = demo_peaks(speech, 150);
    after = [];
    info = undefined;
    late = 0;
    longer = 1;
    done = false;
    job = 0;
    alive = true;

    static start = function()
    {
        if (player != undefined) player.destroy();
        player = new VoicefxPlayer(speech, { voice: voice, speed: fast, loop: true });
        if (!still) player.play();
        look();
    };
    /// The picture below: the whole sound, made in the background
    static look = function()
    {
        if (job > 0) voicefx_job_cancel(job);
        var _page = self;
        late = voicefx_chain_get_delay(player.chain);
        job = voicefx_sound_change_async(speech, player.chain, method({ page: _page }, function(_sound, _message)
        {
            if (_sound == undefined) return;
            if (page.alive)
            {
                page.info = voicefx_sound_measure(_sound);
                page.longer = _sound.seconds / page.speech.seconds;
                page.after = demo_peaks(_sound, 150);
                page.done = true;
                page.job = 0;
            }
            _sound.destroy();
        }), fast);
    };
    static set_voice = function(_voice)
    {
        voice = _voice;
        player.set_voice(_voice); // goes over in the middle of a word, without a click
        look();
    };
    /// Another recording: the voice stays
    static record = function(_who, _line)
    {
        who = _who;
        line = _line;
        var _old = speech;
        speech = demo_speech(who, line);
        start();
        _old.destroy();
        before = demo_peaks(speech, 150);
    };
    static step = function(_seconds) {};
    static scene = function() {};
    static draw = function()
    {
        demo_text(DEMO_W / 2, 56, "Click a voice while the recording plays", DEMO_SOFT, 22, fa_center);
        for (var _i = 0; _i < voicefx_voice_count(); _i++)
        {
            var _x = 24 + (_i mod 6) * 207, _y = 92 + (_i div 6) * 66;
            if (demo_button(_x, _y, 197, 56, demo_nice(voicefx_voice_name(_i)), _i == voice, 26)) set_voice(_i);
        }
        // not voices: what is said, play, and who says it
        var _lines = demo_lines(), _n = array_length(_lines);
        if (demo_button(852, 290, 56, 56, "<", false, 28, #3a3357)) record(who, (line + _n - 1) mod _n);
        demo_text(1054, 288, $"Text {line + 1} of {_n}", DEMO_SOFT, 20, fa_center);
        demo_text(1054, 312, _lines[line][0], DEMO_TEXT, 26, fa_center);
        if (demo_button(1200, 290, 56, 56, ">", false, 28, #3a3357)) record(who, (line + 1) mod _n);
        demo_play_button(640, 374, 170, 52, player);
        demo_text(830, 386, "Recording of", DEMO_SOFT, 22);
        for (var _i = 0; _i < 2; _i++)
        {
            if (!demo_button(980 + _i * 140, 374, 136, 52, _i == 0 ? "a man" : "a woman", _i == who, 22, _i == who ? #7a5cc8 : #3a3357) || _i == who) continue;
            record(_i, line);
        }
        var _f = demo_slider("fast", 40, 372, 560, "Speed, with the same pitch", fast, 0.5, 2);
        if (abs(_f - fast) > 0.005)
        {
            fast = _f;
            player.set_speed(fast);
            look();
        }
        var _s = player.is_playing() ? player.position() / speech.seconds : 0;
        demo_text(24, 440, $"\"{demo_lines()[line][1]}\"  {string_format(speech.seconds, 1, 1)} s", DEMO_SOFT, 20);
        demo_wave(24, 466, 1232, 84, before, #6b7c99);
        demo_round(24 + 1232 * _s, 466, 3, 84, c_white, 2);
        demo_text(24, 558, $"As {demo_nice(voicefx_voice_name(voice))}, {string_format(speech.seconds * longer, 1, 1)} s", DEMO_SOFT, 20);
        demo_wave(24, 584, 1232, 84, after, DEMO_HOT);
        if (info != undefined) demo_text(DEMO_W / 2, 680, $"{string_format(late, 1, 0)} ms late when live.  Loudness {string_format(info.loudness, 1, 1)} LUFS.  Loudest sample {string_format(info.peak, 1, 1)} dB", DEMO_SOFT, 22, fa_center);
    };
    static clean = function()
    {
        alive = false;
        if (job > 0) voicefx_job_cancel(job);
        player.destroy();
        speech.destroy();
    };
    start();
}

/// A chain to build by hand
function DemoChainPage(_still) constructor
{
    title = "Make your own";
    still = _still;
    speech = demo_speech(1);
    player = new VoicefxPlayer(speech, { loop: true });
    chain = player.chain;
    if (!still) player.play();
    open = voicefx_effect_add(chain, VoicefxEffect.Pitch, [VoicefxParam.Pitch, -5, VoicefxParam.Formant, -3]);
    voicefx_effect_add(chain, VoicefxEffect.Distortion, [VoicefxParam.Mix, 0.4]);
    voicefx_effect_add(chain, VoicefxEffect.Reverb);
    if (still) voicefx_sound_change(speech, chain).destroy();
    level = 0;
    note = 0;

    static step = function(_seconds)
    {
        var _s = voicefx_chain_get_state(chain);
        level = max(_s.out_peak, level - _seconds * 60);
        note = voicefx_effect_get_type(chain, open) == VoicefxEffect.Pitch ? voicefx_effect_get_meter(chain, open) : 0;
    };
    static scene = function() {};
    static draw = function()
    {
        demo_text(24, 72, "Add an effect", DEMO_SOFT, 20);
        for (var _i = 1; _i <= voicefx_effect_count(); _i++)
        {
            var _x = 24 + ((_i - 1) mod 8) * 155, _y = 98 + ((_i - 1) div 8) * 52;
            if (demo_button(_x, _y, 147, 44, demo_nice(voicefx_effect_name(_i)), false, 20) && array_length(voicefx_chain_get_effects(chain)) < 7) open = voicefx_effect_add(chain, _i);
        }
        demo_text(24, 214, "The chain. Click an effect for its values", DEMO_SOFT, 20);
        var _all = voicefx_chain_get_effects(chain), _gone = 0;
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _y = 242 + _i * 58, _e = _all[_i], _on = voicefx_effect_is_enabled(chain, _e);
            if (demo_button(24, _y, 210, 50, demo_nice(voicefx_effect_name(voicefx_effect_get_type(chain, _e))), _e == open, 22)) open = _e;
            if (demo_button(240, _y, 70, 50, _on ? "On" : "Off", _on, 20)) voicefx_effect_enable(chain, _e, !_on);
            if (demo_button(316, _y, 50, 50, "X", false, 20)) _gone = _e;
        }
        if (_gone > 0)
        {
            voicefx_effect_remove(chain, _gone);
            if (open == _gone) open = 0;
        }
        demo_round(390, 214, 866, 440, DEMO_PANEL, 18);
        var _type = open > 0 ? voicefx_effect_get_type(chain, open) : 0;
        if (_type > 0)
        {
            demo_text(414, 226, demo_nice(voicefx_effect_name(_type)) + (note > 0 ? $": hears {string_format(note, 1, 0)} Hz" : ""), DEMO_TEXT, 30);
            var _params = voicefx_effect_params(_type);
            for (var _i = 0; _i < array_length(_params); _i++)
            {
                var _p = voicefx_param_info(_type, _params[_i]), _now = voicefx_effect_get(chain, open, _params[_i]);
                var _new = demo_slider($"p{_i}", 414 + (_i mod 2) * 420, 276 + (_i div 2) * 78, 390, demo_nice(_p.name) + (_p.unit != "" ? $" ({_p.unit})" : ""), _now, _p.lowest, _p.highest, _p.highest > 100 ? 0 : 2, _p.logarithmic);
                if (_new != _now) voicefx_effect_set(chain, open, _params[_i], _new);
            }
        }
        demo_play_button(DEMO_W - 192, 8, 180, 50, player);
        demo_text(24, 672, $"{string_format(voicefx_chain_get_delay(chain), 1, 1)} ms late. The limiter at the end keeps it under -1 dB:", DEMO_SOFT, 20);
        demo_round(560, 676, 500, 18, #171d2a, 6);
        var _part = clamp((level + 60) / 60, 0, 1);
        if (_part > 0) demo_round(560, 676, max(6, 500 * _part), 18, DEMO_GOOD, 6);
        demo_text(1076, 672, level > -100 ? $"{string_format(level, 1, 1)} dB" : "", DEMO_TEXT, 20);
    };
    static clean = function()
    {
        player.destroy();
        speech.destroy();
    };
}

/// The processor's work for one second of sound at 48000 Hz, one channel, in blocks of 20 ms
function DemoSpeedPage() constructor
{
    title = "What one second of sound costs";
    rows = [];
    for (var _i = 1; _i <= voicefx_effect_count(); _i++) array_push(rows, { name: demo_nice(voicefx_effect_name(_i)), type: _i, voice: -1, time: -1 });
    for (var _i = 0; _i < voicefx_voice_count(); _i++) array_push(rows, { name: demo_nice(voicefx_voice_name(_i)), type: 0, voice: _i, time: -1 });
    var _s = demo_speech(0);
    sound = voicefx_sound_convert(_s, 48000, 1, VoicefxFormat.S16);
    _s.destroy();
    out = buffer_create(1920, buffer_fixed, 2);
    buffer_set_used_size(out, 1920);
    at = 0;
    done = false;
    log = [];

    static step = function(_seconds)
    {
        if (done) return;
        var _r = rows[at], _chain = voicefx_chain_create(48000, 1);
        if (_r.voice >= 0) voicefx_chain_set_voice(_chain, _r.voice);
        else
        {
            var _e = voicefx_effect_add(_chain, _r.type);
            if (_r.type <= VoicefxEffect.PitchHq) voicefx_effect_set(_chain, _e, VoicefxParam.Pitch, 4);
        }
        // three times one second; the fastest counts: something else may have been in the way
        for (var _k = 0; _k < 3; _k++)
        {
            var _t = get_timer();
            for (var _i = 0; _i < 50; _i++) voicefx_process(_chain, sound.buffer, (_k * 50 + _i) * 1920, 960, VoicefxFormat.S16, out);
            _t = (get_timer() - _t) / 1000;
            _r.time = _r.time < 0 ? _t : min(_r.time, _t);
        }
        voicefx_chain_destroy(_chain);
        array_push(log, $"{_r.voice >= 0 ? "voice" : "effect"} {_r.name}: {string_format(_r.time, 1, 2)} ms for a second of sound");
        at++;
        done = at >= array_length(rows);
    };
    static scene = function() {};
    static draw = function()
    {
        demo_text(DEMO_W / 2, 54, done ? "Milliseconds of the processor for a second of sound. 10 ms = 1 % of one processor core" : "Measuring...", DEMO_SOFT, 20, fa_center);
        var _most = 1;
        for (var _i = 0; _i < array_length(rows); _i++) _most = max(_most, rows[_i].time);
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i], _n = voicefx_effect_count(), _x = _i < _n ? 40 : 670, _y = 116 + (_i < _n ? _i : _i - _n) * 25;
            demo_text(_x, _y, _r.name, DEMO_TEXT, 20);
            demo_round(_x + 160, _y + 5, 320, 14, #171d2a, 6);
            if (_r.time < 0) continue;
            demo_round(_x + 160, _y + 5, max(5, 320 * _r.time / _most), 14, _i < _n ? DEMO_COOL : DEMO_HOT, 6);
            demo_text(_x + 490, _y, string_format(_r.time, 1, 1), c_white, 20);
        }
        demo_text(40, 84, "Effects", DEMO_SOFT, 24);
        demo_text(670, 84, "Ready voices", DEMO_SOFT, 24);
    };
    static clean = function()
    {
        sound.destroy();
        buffer_delete(out);
    };
}

/// The self-test's lines
function DemoTestsPage() constructor
{
    title = "Self-test";
    if (!variable_global_exists("vf_state") || global.vf_state.done) vf_tests_start();
    static step = function(_seconds) { vf_tests_step(); };
    static scene = function() {};
    static draw = function()
    {
        var _t = global.vf_state, _n = array_length(_t.lines), _first = max(0, _n - 25);
        demo_round(24, 72, 1232, 590, DEMO_PANEL, 18);
        draw_set_font(fnt_vf_mono);
        for (var _i = _first; _i < _n; _i++)
        {
            var _bad = string_pos("FAILED", _t.lines[_i]) > 0, _c = _bad ? DEMO_BAD : (string_char_at(_t.lines[_i], 1) == " " ? DEMO_SOFT : DEMO_TEXT);
            draw_text_transformed_color(44, 80 + (_i - _first) * 23, string_copy(_t.lines[_i], 1, 120), 0.7, 0.7, 0, _c, _c, _c, _c, 1);
        }
        demo_text(DEMO_W / 2, 670, _t.done ? (_t.failed == 0 ? $"All {_t.passed} checks passed" : $"{_t.failed} of {_t.passed + _t.failed} checks failed") : $"{_t.part}... {_t.passed} checks passed so far", _t.failed > 0 ? DEMO_BAD : (_t.done ? DEMO_GOOD : DEMO_SOFT), 28, fa_center);
    };
    static clean = function() {};
}
