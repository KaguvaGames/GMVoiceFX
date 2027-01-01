// The self-test: every function, measured sound, wrong input, damaged files, work in the background and the player. The checksums are
// the same on every platform. vf_tests_step does a little of it in each frame. Nothing is audible: the demo's volume is 0.

#macro VF_CHECKS 364 // all checks of the self-test

function vf_tests_start()
{
    global.vf_state = {
        lines: [], passed: 0, failed: 0, bad: 0, done: false, part: "", index: -1, at: 0, steps: [], wait: undefined, since: 0, seed: 1, shared: {}, began: current_time,
        parts: [
            ["Basics", vf_basics], ["What there is", vf_facts], ["Chains and effects", vf_chains], ["Saved chains", vf_saved], ["Pitch, formants, speed", vf_pitch],
            ["Same sound everywhere", vf_everywhere], ["Live blocks", vf_live], ["Delay", vf_delay], ["Clicks", vf_clicks], ["The limiter", vf_limiter], ["WAV files", vf_wavs],
            ["Formats and rates", vf_formats], ["Wrong input", vf_wrong], ["In the background", vf_background], ["The player", vf_player], ["Nothing left over", vf_left]]
    };
}
function vf_tests_step()
{
    var _t = global.vf_state;
    if (_t.done) return;
    if (_t.wait != undefined)
    {
        var _ready = _t.wait();
        if (!_ready && current_time - _t.since < 120000) return;
        vf_ok(_ready, "waited 2 minutes in vain");
        _t.wait = undefined;
    }
    var _began = current_time;
    while (_t.wait == undefined && current_time - _began < 12)
    {
        if (_t.at < array_length(_t.steps))
        {
            var _step = _t.steps[_t.at];
            _t.at++;
            _step();
            continue;
        }
        if (_t.index >= 0) vf_log($"{_t.part}: {_t.failed == _t.bad ? "ok" : "FAILED"}");
        _t.index++;
        if (_t.index >= array_length(_t.parts))
        {
            _t.done = true;
            vf_log($"{_t.passed} passed, {_t.failed} failed, {(current_time - _t.began) div 1000} seconds");
            return;
        }
        _t.part = _t.parts[_t.index][0];
        _t.bad = _t.failed;
        _t.at = 0;
        _t.steps = [_t.parts[_t.index][1]];
    }
}
function vf_log(_line)
{
    array_push(global.vf_state.lines, _line);
    show_debug_message("GVF: " + _line);
}
function vf_ok(_good, _what)
{
    if (_good)
    {
        global.vf_state.passed++;
        return true;
    }
    global.vf_state.failed++;
    if (global.vf_state.failed - global.vf_state.bad <= 20) vf_log($"  FAILED {global.vf_state.part}: {_what}   [{voicefx_last_error()}]");
    return false;
}
function vf_same(_value, _expected, _what) { return vf_ok(is_array(_expected) ? is_array(_value) && array_equals(_value, _expected) : _value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function vf_near(_value, _expected, _what, _far = 0.0001) { return vf_ok(abs(_value - _expected) <= _far, $"{_what}: {string_format(_value, 1, 7)}, expected {string_format(_expected, 1, 7)}"); }
/// _value is this VoicefxError, and the extension says so in words too
function vf_error(_value, _expected, _what)
{
    var _code = voicefx_last_error_code();
    return vf_ok(!is_struct(_value) && !is_undefined(_value) && _value == _expected && _code == _expected && voicefx_last_error() != "", $"{_what}: {_value}, code {_code}, expected {_expected}");
}
/// undefined, and the same
function vf_nothing(_value, _expected, _what)
{
    var _code = voicefx_last_error_code();
    return vf_ok(is_undefined(_value) && _code == _expected && voicefx_last_error() != "", $"{_what}: {_value}, code {_code}, expected {_expected}");
}
/// Another step of this part, in a later frame perhaps
function vf_then(_step) { array_push(global.vf_state.steps, _step); }
/// The next step waits until this returns true
function vf_until(_test)
{
    global.vf_state.wait = _test;
    global.vf_state.since = current_time;
}
/// A sine tone, 16 bits. _soft: frames until it is as loud as it should be
function vf_tone(_hz, _seconds, _loud = 0.5, _rate = 48000, _channels = 1, _soft = 0)
{
    var _n = round(_seconds * _rate), _b = buffer_create(_n * _channels * 2, buffer_fixed, 2), _turn = 2 * pi * _hz / _rate;
    for (var _i = 0; _i < _n; _i++) repeat (_channels) buffer_write(_b, buffer_s16, round(sin(_turn * _i) * _loud * 32767));
    for (var _i = 0; _i < _soft; _i++) buffer_poke(_b, _i * 2, buffer_s16, round(buffer_peek(_b, _i * 2, buffer_s16) * (0.5 - 0.5 * cos(pi * _i / _soft))));
    return new VoicefxSound(_b, _rate, _channels);
}
/// The first 8 letters of the md5 of a sound's samples
function vf_sum(_sound) { return string_copy(buffer_md5(_sound.buffer, 0, buffer_get_size(_sound.buffer)), 1, 8); }
/// The largest jump out of line between neighbours, of samples of 16 bits: a click stands far above a tone
function vf_bend(_b, _from, _to)
{
    var _most = 0, _x = buffer_peek(_b, _from * 2, buffer_s16), _y = buffer_peek(_b, _from * 2 + 2, buffer_s16);
    for (var _i = _from + 2; _i < _to; _i++)
    {
        var _z = buffer_peek(_b, _i * 2, buffer_s16);
        _most = max(_most, abs(_x - 2 * _y + _z));
        _x = _y;
        _y = _z;
    }
    return _most;
}

// -------------------------------------------------------------------------------------------------------------------- parts

function vf_basics()
{
    vf_same(voicefx_get_version(), "GMVoiceFX 1.0.0", "version");
    vf_ok(voicefx_is_ready(), "ready");
    vf_same(voicefx_get_chain_count(), 0, "no chain yet");
    vf_ok(!voicefx_chain_exists(1), "chain 1 does not exist");
    vf_error(voicefx_chain_destroy(1), VoicefxError.InvalidHandle, "destroy nothing");
    var _c = voicefx_chain_create(48000, 1);
    vf_ok(_c > 0, "a chain");
    vf_same($"{voicefx_last_error_code()} {voicefx_last_error()}", "0 ", "no error after a call that worked");
    vf_ok(voicefx_chain_exists(_c), "it exists");
    vf_same(voicefx_get_chain_count(), 1, "one chain");
    vf_same(voicefx_chain_destroy(_c), 0, "destroy");
    vf_ok(!voicefx_chain_exists(_c), "it is gone");
    voicefx_chain_create(8000, 1);
    voicefx_chain_create(96000, 2);
    voicefx_shutdown();
    vf_same(voicefx_get_chain_count(), 0, "shutdown destroys all");
    var _d = voicefx_chain_create(48000, 2);
    vf_ok(_d > _c, "works again after shutdown, and numbers are not used twice");
    voicefx_chain_destroy(_d);
}

function vf_facts()
{
    vf_same(voicefx_voice_count(), 22, "voices");
    vf_same(voicefx_effect_count(), 16, "effects");
    vf_same(voicefx_voice_name(VoicefxVoice.Dream), "dream", "the last voice");
    vf_same(voicefx_voice_name(VoicefxVoice.OldRadio), "old_radio", "old radio");
    vf_same(voicefx_effect_name(VoicefxEffect.Gain), "gain", "the last effect");
    var _names = {};
    for (var _i = 0; _i < 22; _i++) _names[$ "v_" + voicefx_voice_name(_i)] = 1;
    vf_same(variable_struct_names_count(_names), 22, "each voice has its name");
    // every value of every effect
    var _values = 0;
    for (var _e = 1; _e <= 16; _e++)
    {
        var _params = voicefx_effect_params(_e), _good = array_length(_params) > 0;
        for (var _i = 0; _i < array_length(_params); _i++)
        {
            var _p = voicefx_param_info(_e, _params[_i]);
            _values++;
            _good = _good && _p != undefined && _p.param == _params[_i] && _p.name != "" && _p.lowest < _p.highest && _p.normal >= _p.lowest && _p.normal <= _p.highest && (!_p.logarithmic || _p.lowest > 0);
        }
        vf_ok(_good, $"values of {voicefx_effect_name(_e)}");
    }
    vf_ok(_values > 60, $"{_values} values");
    var _pitch = voicefx_param_info(VoicefxEffect.Pitch, VoicefxParam.Pitch);
    vf_same($"{_pitch.name} {_pitch.unit} {_pitch.lowest} {_pitch.highest} {_pitch.normal}", "pitch semitones -24 24 0", "pitch");
    vf_same(voicefx_effect_name(0), "", "no effect 0");
    vf_same(voicefx_last_error_code(), VoicefxError.InvalidArgument, "and says so");
    vf_same(voicefx_effect_name(17), "", "no effect 17");
    vf_same(voicefx_voice_name(22), "", "no voice 22");
    vf_same(voicefx_voice_name(-1), "", "no voice -1");
    vf_same(array_length(voicefx_effect_params(99)), 0, "no values of effect 99");
    vf_nothing(voicefx_param_info(VoicefxEffect.Gain, VoicefxParam.Pitch), VoicefxError.InvalidArgument, "gain has no pitch");
}

function vf_chains()
{
    var _c = voicefx_chain_create(48000, 1);
    var _pitch = voicefx_effect_add(_c, VoicefxEffect.Pitch, [VoicefxParam.Pitch, -4, VoicefxParam.Formant, -2]);
    var _reverb = voicefx_effect_add(_c, VoicefxEffect.Reverb), _gate = voicefx_effect_add(_c, VoicefxEffect.Gate, [], 0);
    vf_ok(_pitch > 0 && _reverb > 0 && _gate > 0, "three effects");
    vf_same(voicefx_chain_get_effects(_c), [_gate, _pitch, _reverb], "in the right order");
    vf_same(voicefx_effect_get_type(_c, _gate), VoicefxEffect.Gate, "type");
    vf_same(voicefx_effect_get(_c, _pitch, VoicefxParam.Pitch), -4, "a value");
    vf_same(voicefx_effect_get(_c, _pitch, VoicefxParam.Melody), 1, "one that was not set");
    vf_same(voicefx_effect_set(_c, _pitch, VoicefxParam.Pitch, 100), 0, "too high");
    vf_same(voicefx_effect_get(_c, _pitch, VoicefxParam.Pitch), 24, "is moved into the range");
    vf_same(voicefx_effect_set(_c, _pitch, VoicefxParam.Mix, 0.5, 200), 0, "mix, slowly");
    vf_same(voicefx_effect_get(_c, _pitch, VoicefxParam.Mix), 0.5, "the value is told at once");
    vf_same(voicefx_chain_find(_c, VoicefxEffect.Reverb), _reverb, "find");
    vf_same(voicefx_chain_find(_c, VoicefxEffect.Echo), 0, "find nothing");
    vf_ok(voicefx_effect_is_enabled(_c, _reverb), "on");
    var _late = voicefx_chain_get_delay(_c), _tail = voicefx_chain_get_tail(_c);
    vf_ok(_tail > 0.5, $"echoes for {_tail} s");
    vf_same(voicefx_effect_enable(_c, _reverb, false), 0, "turn it off");
    vf_ok(!voicefx_effect_is_enabled(_c, _reverb), "off");
    vf_same(voicefx_effect_enable(_c, _pitch, false), 0, "and the pitch");
    vf_same(voicefx_chain_get_delay(_c), _late, "off is as late as on");
    vf_same(voicefx_effect_remove(_c, _pitch), 0, "remove");
    vf_ok(voicefx_chain_get_delay(_c) < _late - 20, "sooner without the pitch");
    vf_error(voicefx_effect_remove(_c, _pitch), VoicefxError.InvalidHandle, "remove it again");
    vf_same(voicefx_effect_get_delay(_c, _gate), 0, "the gate takes no time");

    vf_same(voicefx_chain_get_setting(_c, VoicefxSetting.Ceiling), -1, "ceiling");
    vf_same(voicefx_chain_set_setting(_c, VoicefxSetting.Ceiling, -6), 0, "set it");
    vf_same(voicefx_chain_get_setting(_c, VoicefxSetting.Ceiling), -6, "a setting");
    vf_same(voicefx_chain_get_setting(_c, VoicefxSetting.Ramp), 20, "ramp");
    var _d = voicefx_chain_copy(_c);
    vf_ok(_d > 0 && _d != _c, "a copy");
    vf_same(voicefx_chain_save(_d), voicefx_chain_save(_c), "with the same effects");
    vf_same(voicefx_chain_clear(_c), 0, "clear");
    vf_same(array_length(voicefx_chain_get_effects(_c)), 0, "no effects");
    vf_same(array_length(voicefx_chain_get_effects(_d)), 2, "the copy keeps its own");
    vf_same(voicefx_chain_get_setting(_c, VoicefxSetting.Ceiling), -6, "settings stay");
    for (var _i = 0; _i < 22; _i++) vf_same(voicefx_chain_set_voice(_c, _i), 0, $"voice {_i}");
    vf_ok(array_length(voicefx_chain_get_effects(_c)) >= 4, "a voice is made of effects");
    voicefx_chain_clear(_c);
    for (var _i = 0; _i < 32; _i++) voicefx_effect_add(_c, VoicefxEffect.Gain);
    vf_same(array_length(voicefx_chain_get_effects(_c)), 32, "32 effects");
    vf_error(voicefx_effect_add(_c, VoicefxEffect.Gain), VoicefxError.InvalidArgument, "but not 33");
    voicefx_chain_destroy(_c);
    voicefx_chain_destroy(_d);
}

function vf_saved()
{
    var _c = voicefx_chain_create(48000, 1), _d = voicefx_chain_create(48000, 1), _good = true;
    for (var _i = 0; _i < 22; _i++)
    {
        voicefx_chain_set_voice(_c, _i);
        var _text = voicefx_chain_save(_c);
        _good = _good && voicefx_chain_load(_d, _text) && voicefx_chain_save(_d) == _text;
    }
    vf_ok(_good, "every voice comes back from text");
    voicefx_chain_clear(_c);
    voicefx_effect_enable(_c, voicefx_effect_add(_c, VoicefxEffect.Echo, [VoicefxParam.Delay, 333]), false);
    voicefx_chain_set_setting(_c, VoicefxSetting.InputGain, 3);
    vf_ok(voicefx_chain_load(_d, voicefx_chain_save(_c)), "load");
    var _e = voicefx_chain_get_effects(_d);
    vf_ok(array_length(_e) == 1 && !voicefx_effect_is_enabled(_d, _e[0]), "an effect that is off stays off");
    vf_same(voicefx_effect_get(_d, _e[0], VoicefxParam.Delay), 333, "its value");
    vf_same(voicefx_chain_get_setting(_d, VoicefxSetting.InputGain), 3, "its setting");
    vf_same(voicefx_chain_save(0), "", "no chain");
    vf_ok(!voicefx_chain_load(0, voicefx_chain_save(_c)), "load into nothing");
    var _bad = ["", "{", "[]", "5", "\"GMVoiceFX\"", "[1,2,3,4]", "[\"GMVoiceFX\",1,5,[]]", "[\"GMVoiceFX\",1,[],[5]]", "[\"GMVoiceFX\",1,[],[[1]]]", "[\"GMVoiceFX\",1,[],[[99,1,[]]]]",
        "[\"GMVoiceFX\",1,[\"a\"],[]]", "[\"GMVoiceFX\",1,[],[[1,1,[\"a\",2]]]]", "[\"GMVoiceFX\",1,[],[[1,1,[34,2]]]]"];
    for (var _i = 0; _i < array_length(_bad); _i++) vf_ok(!voicefx_chain_load(_d, _bad[_i]), $"not a chain: {_bad[_i]}");
    voicefx_chain_destroy(_c);
    voicefx_chain_destroy(_d);
}

/// A made-up voice on one note: pulses through three resonances, like a mouth that says "ah"
function vf_vowel(_hz, _seconds, _rate = 22050)
{
    static _mouth = [[700, 80], [1220, 100], [2600, 140]];
    var _n = round(_seconds * _rate), _b = buffer_create(_n * 2, buffer_fixed, 2), _k = array_create(9, 0), _y = array_create(6, 0), _phase = 0;
    for (var _i = 0; _i < 3; _i++)
    {
        var _r = exp(-pi * _mouth[_i][1] / _rate);
        _k[_i * 3] = 2 * _r * cos(2 * pi * _mouth[_i][0] / _rate);
        _k[_i * 3 + 1] = -_r * _r;
        _k[_i * 3 + 2] = 1 - _k[_i * 3] + _r * _r;
    }
    for (var _i = 0; _i < _n; _i++)
    {
        _phase += _hz / _rate;
        var _x = 0;
        if (_phase >= 1)
        {
            _phase -= 1;
            _x = 1;
        }
        for (var _j = 0; _j < 3; _j++)
        {
            var _new = _k[_j * 3 + 2] * _x + _k[_j * 3] * _y[_j * 2] + _k[_j * 3 + 1] * _y[_j * 2 + 1];
            _y[_j * 2 + 1] = _y[_j * 2];
            _y[_j * 2] = _new;
            _x = _new;
        }
        buffer_write(_b, buffer_s16, clamp(round(_x * 120000), -32768, 32767));
    }
    return new VoicefxSound(_b, _rate);
}

/// Notes and lengths, before and after
function vf_pitch()
{
    var _t = global.vf_state.shared;
    _t.speech = demo_speech(0);
    if (!vf_ok(_t.speech != undefined, "speech")) return;
    _t.note = voicefx_sound_measure(_t.speech).note;
    vf_ok(_t.note > 70 && _t.note < 180, $"the speaker's note: {_t.note} Hz");
    _t.vowel = vf_vowel(150, 1.5);
    vf_near(voicefx_sound_measure(_t.vowel).note, 150, "a made-up voice: its note", 0.5);
    static _types = [VoicefxEffect.Pitch, VoicefxEffect.PitchHq];
    static _ups = [-5, 4, 12];
    for (var _k = 0; _k < 6; _k++) vf_then(method({ type: _types[_k div 3], up: _ups[_k mod 3] }, function()
    {
        var _t = global.vf_state.shared, _c = voicefx_chain_create(48000, 1);
        voicefx_effect_add(_c, type, [VoicefxParam.Pitch, up]);
        var _new = voicefx_sound_change(_t.vowel, _c, 1, 0), _m = voicefx_sound_measure(_new);
        vf_near(12 * log2(_m.note / 150), up, $"{voicefx_effect_name(type)} by {up}, in semitones", 0.2);
        vf_same(_new.frames, _t.vowel.frames, "the same length");
        _new.destroy();
        voicefx_chain_destroy(_c);
    }));
    vf_then(function()
    {
        // Only the formants: the note stays
        var _t = global.vf_state.shared, _c = voicefx_chain_create(48000, 1);
        voicefx_effect_add(_c, VoicefxEffect.Pitch, [VoicefxParam.Formant, 4]);
        var _new = voicefx_sound_change(_t.speech, _c), _m = voicefx_sound_measure(_new);
        vf_near(12 * log2(_m.note / _t.note), 0, "formants up by 4: the note, in semitones", 0.4);
        vf_ok(vf_sum(_new) != vf_sum(_t.speech), "but the sound is another one");
        _new.destroy();
        // A robot on one note
        voicefx_chain_clear(_c);
        voicefx_effect_add(_c, VoicefxEffect.Pitch, [VoicefxParam.Melody, 0, VoicefxParam.Note, 150]);
        _new = voicefx_sound_change(_t.speech, _c);
        vf_near(voicefx_sound_measure(_new).note, 150, "always the same note", 1);
        _new.destroy();
        voicefx_chain_destroy(_c);
    });
    static _speeds = [0.5, 0.8, 1.5, 3];
    for (var _i = 0; _i < 4; _i++) vf_then(method({ fast: _speeds[_i] }, function()
    {
        var _t = global.vf_state.shared, _new = voicefx_sound_change(_t.speech, 0, fast), _m = voicefx_sound_measure(_new);
        vf_near(_new.seconds, _t.speech.seconds / fast, $"speed {fast}: seconds", 0.001);
        vf_near(12 * log2(_m.note / _t.note), 0, $"speed {fast}: the note, in semitones", 0.7);
        _new.destroy();
    }));
    vf_then(function()
    {
        global.vf_state.shared.speech.destroy();
        global.vf_state.shared.vowel.destroy();
    });
}

/// The same samples to the last bit on every platform
function vf_known()
{
    static _all = {
        converted: "278766 297db46c", voice_none: "120000 57c71a8e", voice_clean: "120000 fbb4d30f", voice_deep: "120000 7881c244",
        voice_high: "120000 f9161c02", voice_giant: "120000 1f8f6fdc", voice_monster: "120000 6c98b3c8", voice_demon: "120000 6b7cac6f",
        voice_chipmunk: "120000 e071284a", voice_robot: "120000 003f19b1", voice_cyborg: "120000 5efbc630", voice_alien: "120000 acff87de",
        voice_ghost: "120000 f3dd3cea", voice_whisper: "120000 3e4f50ae", voice_radio: "120000 ffe9d324", voice_telephone: "120000 16f8bc7c",
        voice_megaphone: "120000 8d32681a", voice_old_radio: "120000 73376c2b", voice_helmet: "120000 4fe054a6", voice_underwater: "120000 3cac38fc",
        voice_cave: "120000 a03ff722", voice_hall: "120000 03871633", voice_dream: "120000 7d6a6379", effect_pitch: "120000 36965c80",
        effect_pitch_hq: "120000 1940db8f", effect_gate: "120000 fd034190", effect_denoise: "120000 ef7b0090", effect_eq: "120000 57c71a8e",
        effect_compressor: "120000 2d9f0474", effect_leveller: "120000 9f15f3dc", effect_distortion: "120000 1d3fdaa8",
        effect_crusher: "120000 52563f33", effect_ring: "120000 3d5df425", effect_vocoder: "120000 73ad6002", effect_chorus: "120000 db002883",
        effect_tremolo: "120000 dd9a76bf", effect_echo: "120000 14709b83", effect_reverb: "120000 3678a61b", effect_gain: "120000 456742ba",
        speed_1_3: "73846 2cfb5f13"
    };
    return _all;
}
function vf_check_sum(_name, _sound)
{
    if (_sound == undefined) return vf_ok(false, _name);
    var _sum = $"{_sound.frames} {vf_sum(_sound)}", _expected = vf_known()[$ _name] ?? "nothing";
    if (_sum != _expected) vf_log($"  sum \"{_name}\": \"{_sum}\",");
    return vf_same(_sum, _expected, _name);
}
function vf_everywhere()
{
    global.vf_state.shared.piece = undefined;
    vf_then(function()
    {
        // two seconds are enough, at 48000 Hz and stereo
        var _s = demo_speech(1), _wide = voicefx_sound_convert(_s, 48000, 2), _b = buffer_create(96000 * 4, buffer_fixed, 2);
        buffer_copy(_wide.buffer, 0, 96000 * 4, _b, 0);
        buffer_set_used_size(_b, 96000 * 4);
        vf_check_sum("converted", _wide);
        global.vf_state.shared.piece = new VoicefxSound(_b, 48000, 2);
        _s.destroy();
        _wide.destroy();
    });
    for (var _i = 0; _i < 22; _i++) vf_then(method({ voice: _i }, function()
    {
        var _c = voicefx_chain_create(48000, 2);
        voicefx_chain_set_voice(_c, voice);
        var _new = voicefx_sound_change(global.vf_state.shared.piece, _c, 1, 0.5);
        vf_check_sum("voice_" + voicefx_voice_name(voice), _new);
        if (_new != undefined) _new.destroy();
        voicefx_chain_destroy(_c);
    }));
    for (var _i = 1; _i <= 16; _i++) vf_then(method({ type: _i }, function()
    {
        var _c = voicefx_chain_create(48000, 2), _e = voicefx_effect_add(_c, type);
        if (type <= VoicefxEffect.PitchHq) voicefx_effect_set(_c, _e, VoicefxParam.Pitch, 3);
        if (type == VoicefxEffect.Gain) voicefx_effect_set(_c, _e, VoicefxParam.Gain, 3);
        var _new = voicefx_sound_change(global.vf_state.shared.piece, _c, 1, 0.5);
        vf_check_sum("effect_" + voicefx_effect_name(type), _new);
        if (_new != undefined) _new.destroy();
        voicefx_chain_destroy(_c);
    }));
    vf_then(function()
    {
        var _new = voicefx_sound_change(global.vf_state.shared.piece, 0, 1.3, 0);
        vf_check_sum("speed_1_3", _new);
        if (_new != undefined) _new.destroy();
    });
}

/// In blocks of different sizes the same comes out as in one piece
function vf_live()
{
    static _list = [VoicefxVoice.Monster, VoicefxVoice.Radio, VoicefxVoice.Whisper, VoicefxVoice.Clean];
    for (var _k = 0; _k < 4; _k++) vf_then(method({ voice: _list[_k] }, function()
    {
        var _s = demo_speech(1), _n = 40000, _a = voicefx_chain_create(_s.rate, 1), _b = voicefx_chain_create(_s.rate, 1);
        voicefx_chain_set_voice(_a, voice);
        voicefx_chain_set_voice(_b, voice);
        voicefx_chain_reset(_a); // a new voice comes in softly: from here on it is all there
        voicefx_chain_reset(_b);
        var _x = buffer_create(_n * 2, buffer_fixed, 2), _y = buffer_create(_n * 2, buffer_fixed, 2);
        buffer_set_used_size(_x, _n * 2);
        buffer_set_used_size(_y, _n * 2);
        vf_same(voicefx_process(_a, _s.buffer, 0, _n, VoicefxFormat.S16, _x), _n, "in one piece");
        var _at = 0, _size = 1;
        while (_at < _n)
        {
            var _go = min(_size, _n - _at);
            voicefx_process(_b, _s.buffer, _at * 2, _go, VoicefxFormat.S16, _y, _at * 2);
            _at += _go;
            _size = (_size * 7 + 3) mod 1500 + 1;
        }
        vf_same(buffer_md5(_y, 0, _n * 2), buffer_md5(_x, 0, _n * 2), $"{voicefx_voice_name(voice)} in pieces");
        var _state = voicefx_chain_get_state(_a);
        vf_ok(_state != undefined && _state.in_peak < 0 && _state.in_peak > -20 && _state.out_peak <= -0.99 && _state.out_level < _state.out_peak && _state.in_level < _state.in_peak && _state.reduction <= 0, $"its levels {_state}");
        vf_near(_state.delay, voicefx_chain_get_delay(_a), "its delay");
        // in place, and again after a reset
        voicefx_chain_reset(_a);
        buffer_copy(_s.buffer, 0, _n * 2, _y, 0);
        vf_same(voicefx_process(_a, _y, 0, _n), _n, "in place");
        vf_same(buffer_md5(_y, 0, _n * 2), buffer_md5(_x, 0, _n * 2), "the same after a reset, in place");
        buffer_delete(_x);
        buffer_delete(_y);
        voicefx_chain_destroy(_a);
        voicefx_chain_destroy(_b);
        _s.destroy();
    }));
    vf_then(function()
    {
        // the meters
        var _s = demo_speech(1), _c = voicefx_chain_create(_s.rate, 1), _p = voicefx_effect_add(_c, VoicefxEffect.Pitch), _d = voicefx_effect_add(_c, VoicefxEffect.Denoise);
        var _notes = [], _voice = 0, _out = buffer_create(1024, buffer_fixed, 2);
        buffer_set_used_size(_out, 1024);
        for (var _i = 0; _i < 120; _i++)
        {
            voicefx_process(_c, _s.buffer, _i * 1024, 512, VoicefxFormat.S16, _out);
            var _hz = voicefx_effect_get_meter(_c, _p);
            if (_hz > 0) array_push(_notes, _hz);
            _voice = max(_voice, voicefx_effect_get_meter(_c, _d));
        }
        array_sort(_notes, true);
        var _heard = array_length(_notes) > 20 ? _notes[array_length(_notes) div 2] : 0;
        vf_ok(_heard > 120 && _heard < 500, $"the pitch hears {_heard} Hz");
        vf_ok(_voice > 0.7 && _voice <= 1, $"the noise removal is {_voice} sure that this is a voice");
        // another speed, live
        vf_same(voicefx_process_stretched(_c, _s.buffer, 0, 400, VoicefxFormat.S16, _out, 0, 300), 300, "400 frames in, 300 out");
        buffer_delete(_out);
        voicefx_chain_destroy(_c);
        _s.destroy();
    });
}

/// A single loud sample goes in: when does it come out?
function vf_delay()
{
    static _types = [0, VoicefxEffect.Pitch, VoicefxEffect.PitchHq, VoicefxEffect.Denoise, VoicefxEffect.Gate, VoicefxEffect.Eq, VoicefxEffect.Compressor, VoicefxEffect.Leveller, VoicefxEffect.Vocoder, VoicefxEffect.Reverb];
    for (var _k = 0; _k < 10; _k++) vf_then(method({ type: _types[_k] }, function()
    {
        var _n = 12000, _b = buffer_create(_n * 2, buffer_fixed, 2);
        buffer_fill(_b, 0, buffer_s16, 0, _n * 2);
        buffer_poke(_b, 2000 * 2, buffer_s16, 16000);
        // turned off, an effect is exactly as late as when it is on
        var _c = voicefx_chain_create(48000, 1);
        if (type > 0) voicefx_effect_enable(_c, voicefx_effect_add(_c, type), false);
        voicefx_chain_reset(_c);
        voicefx_process(_c, _b, 0, _n);
        var _at = 0, _most = 0;
        for (var _i = 0; _i < _n; _i++)
        {
            var _v = abs(buffer_peek(_b, _i * 2, buffer_s16));
            if (_v > _most)
            {
                _most = _v;
                _at = _i;
            }
        }
        vf_near((_at - 2000) / 48, voicefx_chain_get_delay(_c), $"{type > 0 ? voicefx_effect_name(type) : "nothing"}: ms late", 0.03);
        voicefx_chain_destroy(_c);
        buffer_delete(_b);
    }));
}

/// Values that jump while a tone runs through
function vf_clicks()
{
    static _cases = [
        [VoicefxEffect.Gain, VoicefxParam.Gain, -30, 0], [VoicefxEffect.Eq, VoicefxParam.HighCut, 300, 20000], [VoicefxEffect.Tremolo, VoicefxParam.Depth, 0, 1], [VoicefxEffect.Echo, VoicefxParam.Mix, 0, 1],
        [VoicefxEffect.Reverb, VoicefxParam.Mix, 0, 1], [VoicefxEffect.Pitch, VoicefxParam.Mix, 0, 1]];
    for (var _k = 0; _k < array_length(_cases); _k++) vf_then(method({ which: _cases[_k] }, function()
    {
        var _s = vf_tone(200, 1, 0.5, 48000, 1, 480), _c = voicefx_chain_create(48000, 1), _e = voicefx_effect_add(_c, which[0]);
        for (var _i = 0; _i < 50; _i++)
        {
            voicefx_process(_c, _s.buffer, _i * 1920, 960);
            if (_i mod 5 == 4) voicefx_effect_set(_c, _e, which[1], which[2 + (_i div 5) mod 2]);
        }
        // the tone itself bends by 11; one that is cut off bends by thousands. (tests/core_test.cpp measures it as the ear does)
        var _bend = vf_bend(_s.buffer, 4800, _s.frames);
        vf_ok(_bend < 80, $"{voicefx_effect_name(which[0])} jumps: {_bend}");
        _s.destroy();
        voicefx_chain_destroy(_c);
    }));
    vf_then(function()
    {
        // on and off, taken out and put in, and a whole voice changed
        var _s = vf_tone(200, 1, 0.5, 48000, 1, 480), _c = voicefx_chain_create(48000, 1), _e = voicefx_effect_add(_c, VoicefxEffect.Gain, [VoicefxParam.Gain, -20]);
        for (var _i = 0; _i < 50; _i++)
        {
            voicefx_process(_c, _s.buffer, _i * 1920, 960);
            if (_i mod 5 == 4 && _i < 30) voicefx_effect_enable(_c, _e, (_i div 5) mod 2 == 1);
            if (_i == 32) voicefx_effect_remove(_c, _e);
            if (_i == 36) _e = voicefx_effect_add(_c, VoicefxEffect.Gain, [VoicefxParam.Gain, -20]);
            if (_i == 40) voicefx_chain_set_voice(_c, VoicefxVoice.Hall);
        }
        var _bend = vf_bend(_s.buffer, 4800, _s.frames);
        vf_ok(_bend < 80, $"on, off, in, out: {_bend}");
        _s.destroy();
        // the measure itself: a cut
        _s = vf_tone(200, 0.2);
        for (var _i = 4860; _i < 6000; _i++) buffer_poke(_s.buffer, _i * 2, buffer_s16, 0);
        vf_ok(vf_bend(_s.buffer, 0, _s.frames) > 1000, "a real click is found");
        _s.destroy();
        voicefx_chain_destroy(_c);
    });
}

function vf_limiter()
{
    var _s = vf_tone(440, 0.5, 0.9), _c = voicefx_chain_create(48000, 1);
    voicefx_effect_add(_c, VoicefxEffect.Gain, [VoicefxParam.Gain, 24]);
    static _ceilings = [-1, -6, -12];
    for (var _i = 0; _i < 3; _i++)
    {
        voicefx_chain_set_setting(_c, VoicefxSetting.Ceiling, _ceilings[_i]);
        var _new = voicefx_sound_change(_s, _c), _m = voicefx_sound_measure(_new);
        vf_ok(_m.peak <= _ceilings[_i] + 0.01 && _m.peak > _ceilings[_i] - 0.5, $"24 dB too loud, ceiling {_ceilings[_i]}: {_m.peak} dB");
        vf_same(_m.clipped, 0, "nothing is cut off");
        _new.destroy();
    }
    _s.destroy();
    voicefx_chain_destroy(_c);
}

function vf_wavs()
{
    var _s = demo_speech(0);
    vf_same($"{_s.rate} {_s.channels} {_s.format} {_s.frames}", "22050 1 4 140602", "joe.wav");
    vf_near(_s.seconds, 6.3765, "seconds", 0.001);
    var _w = voicefx_wav_write(_s), _i = voicefx_wav_info(_w);
    vf_same($"{_i.format} {_i.channels} {_i.rate} {_i.frames} {_i.offset}", "4 1 22050 140602 44", "written and read");
    voicefx_wav_save(_s, "gmvoicefx_test.wav");
    var _t = voicefx_wav_load("gmvoicefx_test.wav");
    vf_same(_t == undefined ? "" : vf_sum(_t), vf_sum(_s), "saved and loaded");
    if (_t != undefined) _t.destroy();
    file_delete("gmvoicefx_test.wav");
    // inside a larger buffer
    var _more = buffer_create(buffer_get_size(_w) + 100, buffer_fixed, 1);
    buffer_fill(_more, 0, buffer_u8, 7, 100);
    buffer_copy(_w, 0, buffer_get_size(_w), _more, 100);
    buffer_set_used_size(_more, buffer_get_size(_more));
    vf_nothing(voicefx_wav_info(_more), VoicefxError.InvalidData, "not at the start");
    _t = voicefx_wav_read(_more, 100);
    vf_same(_t == undefined ? "" : vf_sum(_t), vf_sum(_s), "but 100 bytes later");
    if (_t != undefined) _t.destroy();
    buffer_delete(_more);
    vf_nothing(voicefx_wav_load("not_there.wav"), VoicefxError.InvalidData, "a file that is not there");
    // cut short at every place of its head, and with every byte of it changed
    var _fine = 0, _tried = 0;
    for (var _k = 0; _k < 44; _k++)
    {
        var _q = voicefx_wav_info(_w, 0, _k);
        if (_q == undefined || _q.offset + _q.frames * _q.channels * voicefx_format_bytes(_q.format) <= _k) _fine++;
        _tried++;
        var _old = buffer_peek(_w, _k, buffer_u8);
        for (var _v = 0; _v < 256; _v += 51)
        {
            buffer_poke(_w, _k, buffer_u8, _v);
            _q = voicefx_wav_info(_w);
            if (_q == undefined || (_q.rate > 0 && _q.offset + _q.frames * _q.channels * voicefx_format_bytes(_q.format) <= buffer_get_size(_w))) _fine++;
            _tried++;
        }
        buffer_poke(_w, _k, buffer_u8, _old);
    }
    vf_same(_fine, _tried, "damaged files never lead outside the buffer");
    buffer_delete(_w);
    _s.destroy();
}

function vf_formats()
{
    var _s = vf_tone(440, 0.25, 0.5, 44100, 1), _kinds = [VoicefxFormat.S32, VoicefxFormat.F32, VoicefxFormat.F64, VoicefxFormat.S24], _sum = vf_sum(_s);
    vf_ok(VoicefxFormat.U8 == buffer_u8 && VoicefxFormat.S16 == buffer_s16 && VoicefxFormat.S32 == buffer_s32 && VoicefxFormat.F32 == buffer_f32 && VoicefxFormat.F64 == buffer_f64, "GameMaker's own numbers");
    for (var _i = 0; _i < 4; _i++)
    {
        var _a = voicefx_sound_convert(_s, 44100, 1, _kinds[_i]), _b = voicefx_sound_convert(_a, 44100, 1, VoicefxFormat.S16);
        vf_same(vf_sum(_b), _sum, $"there and back, format {_kinds[_i]}");
        _a.destroy();
        _b.destroy();
    }
    var _u = voicefx_sound_convert(_s, 44100, 1, VoicefxFormat.U8);
    vf_near(voicefx_sound_measure(_u).peak, voicefx_sound_measure(_s).peak, "8 bits", 0.2);
    _u.destroy();
    var _m = voicefx_sound_measure(_s);
    vf_near(_m.peak, -6.02, "peak", 0.02);
    vf_near(_m.level, -9.03, "level", 0.05);
    vf_near(_m.note, 440, "note", 1);
    vf_near(_m.seconds, 0.25, "seconds");
    vf_near(_m.voiced, 1, "voiced", 0.2);
    var _x = voicefx_sound_convert(_s, 16000, 2);
    vf_same($"{_x.frames} {_x.channels} {_x.rate}", "4000 2 16000", "16000 Hz, stereo");
    vf_near(voicefx_sound_measure(_x).note, 440, "the same note", 1);
    vf_near(voicefx_measure(_x.buffer, 16000, 2).peak, -6.02, "as loud", 0.1);
    _x.destroy();
    var _q = vf_tone(1000, 2, 1, 48000, 2), _loud = voicefx_sound_measure(_q);
    vf_near(_loud.loudness, 0, "a tone of 0 dB in both channels is 0 LUFS", 0.2);
    vf_ok(_loud.clipped > 0, "samples at full scale are counted");
    _q.destroy();
    _s.destroy();
}

function vf_wrong()
{
    var _bad = VoicefxError.InvalidArgument, _gone = VoicefxError.InvalidHandle, _b = buffer_create(64, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 0, 64);
    vf_error(voicefx_chain_create(100, 1), _bad, "a rate of 100");
    vf_error(voicefx_chain_create(1000000, 1), _bad, "a rate of 1000000");
    vf_error(voicefx_chain_create(NaN, 1), _bad, "no number as rate");
    vf_error(voicefx_chain_create(48000, 0), _bad, "0 channels");
    vf_error(voicefx_chain_create(48000, 3), _bad, "3 channels");
    var _c = voicefx_chain_create(48000, 2), _e = voicefx_effect_add(_c, VoicefxEffect.Gain);
    vf_error(voicefx_effect_add(_c, 0), _bad, "effect 0");
    vf_error(voicefx_effect_add(_c, 17), _bad, "effect 17");
    vf_error(voicefx_effect_add(_c, VoicefxEffect.Gain, [VoicefxParam.Pitch, 1]), _bad, "a value that it does not have");
    vf_same(array_length(voicefx_chain_get_effects(_c)), 1, "and it is not added");
    vf_error(voicefx_effect_set(_c, _e, VoicefxParam.Pitch, 1), _bad, "set a value that it does not have");
    vf_error(voicefx_effect_set(_c, _e, VoicefxParam.Gain, NaN), _bad, "no number as value");
    vf_error(voicefx_effect_set(_c, 999, VoicefxParam.Gain, 1), _gone, "no such effect");
    vf_error(voicefx_effect_enable(_c, 999, true), _gone, "enable it");
    vf_error(voicefx_effect_get_type(_c, 999), _gone, "its type");
    vf_ok(!voicefx_effect_is_enabled(_c, 999) && voicefx_last_error_code() == _gone, "is it on?");
    vf_ok(voicefx_effect_get(_c, 999, 0) == 0 && voicefx_last_error_code() == _gone, "its value");
    vf_ok(voicefx_effect_get_meter(_c, 999) == 0 && voicefx_last_error_code() == _gone, "its meter");
    vf_ok(voicefx_effect_get_delay(_c, 999) == 0 && voicefx_last_error_code() == _gone, "its delay");
    vf_error(voicefx_chain_set_voice(_c, 22), _bad, "voice 22");
    vf_error(voicefx_chain_set_voice(_c, -1), _bad, "voice -1");
    vf_error(voicefx_chain_set_setting(_c, 9, 1), _bad, "setting 9");
    vf_error(voicefx_chain_set_setting(_c, 0, NaN), _bad, "no number as setting");
    vf_ok(voicefx_chain_get_setting(_c, 9) == 0 && voicefx_last_error_code() == _bad, "get setting 9");
    // nothing of a chain that is not there
    vf_error(voicefx_chain_copy(12345), _gone, "no such chain: copy");
    vf_error(voicefx_chain_clear(12345), _gone, "no such chain: clear");
    vf_error(voicefx_chain_reset(12345), _gone, "no such chain: reset");
    vf_error(voicefx_chain_destroy(12345), _gone, "no such chain: destroy");
    vf_error(voicefx_chain_set_voice(12345, 1), _gone, "no such chain: voice");
    vf_error(voicefx_effect_add(12345, 1), _gone, "no such chain: add");
    vf_nothing(voicefx_chain_get_state(12345), _gone, "no such chain: state");
    vf_ok(array_length(voicefx_chain_get_effects(12345)) == 0 && voicefx_last_error_code() == _gone, "no such chain: effects");
    vf_error(voicefx_process(12345, _b), _gone, "no such chain: process");
    // buffers: 64 bytes are 16 frames of 16 bits and 2 channels
    vf_same(voicefx_process(_c, _b), 16, "all of it");
    vf_same(voicefx_process(_c, _b, 0, 0), 0, "nothing");
    vf_same(voicefx_process(_c, _b, 64), 0, "from its end");
    vf_error(voicefx_process(_c, _b, 0, 17), VoicefxError.BufferTooSmall, "one frame too many");
    vf_error(voicefx_process(_c, _b, 4, 16), VoicefxError.BufferTooSmall, "too far in");
    vf_error(voicefx_process(_c, _b, 65, 0), _bad, "outside");
    vf_error(voicefx_process(_c, _b, -4, 1), _bad, "before the start");
    vf_error(voicefx_process(_c, _b, 0, 1, 7), _bad, "format 7");
    vf_error(voicefx_process(_c, _b, 0, 16, VoicefxFormat.S16, _b, 0, VoicefxFormat.F32), VoicefxError.BufferTooSmall, "no room for floats");
    vf_nothing(voicefx_measure(_b, 48000, 5), _bad, "measure 5 channels");
    vf_nothing(voicefx_measure(_b, 48000, 1, VoicefxFormat.S16, 0, 33), VoicefxError.BufferTooSmall, "measure too much");
    vf_nothing(voicefx_wav_info(_b, 100), _bad, "a WAV file outside");
    var _s = new VoicefxSound(_b, 48000, 2);
    vf_same(_s.frames, 16, "frames of a buffer");
    vf_nothing(voicefx_sound_change(_s, 12345), _gone, "change with no such chain");
    vf_nothing(voicefx_sound_change(_s, _c, 0.1), _bad, "too slow");
    vf_nothing(voicefx_sound_change(_s, _c, 5), _bad, "too fast");
    vf_nothing(voicefx_sound_change(_s, _c, 1, 100), _bad, "too long a tail");
    vf_nothing(voicefx_sound_change(_s, _c, 1, 0, 3), _bad, "result format 3");
    vf_nothing(voicefx_sound_convert(_s, 5), _bad, "convert to 5 Hz");
    vf_error(voicefx_sound_change_async(_s, 12345, function() {}), _gone, "in the background with no such chain");
    vf_error(voicefx_job_cancel(12345), _gone, "cancel no job");
    vf_error(voicefx_job_progress(12345), _gone, "progress of no job");
    // no sound at all, and samples that are no numbers
    var _none = new VoicefxSound(buffer_create(1, buffer_fixed, 1), 48000, 1, VoicefxFormat.S16, 0, 0), _new = voicefx_sound_change(_none, _c, 1, 0);
    vf_same(_new == undefined ? -1 : _new.frames, 0, "a sound without samples");
    if (_new != undefined) _new.destroy();
    vf_same(_none.play(), -1, "playing it is nothing");
    _none.destroy();
    _none.destroy();
    var _f = buffer_create(4096, buffer_fixed, 4), _fine = true;
    for (var _i = 0; _i < 1024; _i++) buffer_write(_f, buffer_u32, _i mod 3 == 0 ? $7FC00000 : (_i mod 3 == 1 ? $7F800000 : $FF7FFFFF));
    voicefx_chain_set_voice(_c, VoicefxVoice.Monster);
    voicefx_process(_c, _f, 0, 512, VoicefxFormat.F32);
    buffer_fill(_f, 0, buffer_f32, 0.1, 4096);
    voicefx_process(_c, _f, 0, 512, VoicefxFormat.F32);
    for (var _i = 0; _i < 1024; _i++) _fine = _fine && abs(buffer_peek(_f, _i * 4, buffer_f32)) <= 1;
    vf_ok(_fine, "it survives samples that are no numbers");
    buffer_delete(_f);
    _s.destroy();
    voicefx_chain_destroy(_c);
}

function vf_background()
{
    var _t = global.vf_state.shared;
    _t.speech = demo_speech(1);
    _t.chain = voicefx_chain_create(48000, 1);
    voicefx_chain_set_voice(_t.chain, VoicefxVoice.Alien);
    _t.now = voicefx_sound_change(_t.speech, _t.chain, 1.2);
    _t.got = 0;
    _t.frames = 0;
    var _come = function(_sound, _message)
    {
        var _t = global.vf_state.shared;
        _t.got++;
        vf_same(_sound == undefined ? _message : vf_sum(_sound), vf_sum(_t.now), "the same as at once");
        if (_sound != undefined) _sound.destroy();
    };
    for (var _i = 0; _i < 3; _i++) _t.job = voicefx_sound_change_async(_t.speech, _t.chain, _come, 1.2);
    var _p = voicefx_job_progress(_t.job);
    vf_ok(_t.job > 0 && _p >= 0 && _p < 1, $"three jobs, the last one at {_p}");
    voicefx_chain_clear(_t.chain); // they have their own copy
    vf_same(_t.got, 0, "no callback before the next frame");
    vf_until(function()
    {
        global.vf_state.shared.frames++;
        return global.vf_state.shared.got == 3;
    });
    vf_then(function()
    {
        var _t = global.vf_state.shared;
        vf_ok(_t.frames > 1, $"the game went on for {_t.frames} frames");
        vf_ok(voicefx_job_progress(_t.job) < 0, "over");
        _t.said = "";
        _t.job = voicefx_sound_change_async(_t.speech, 0, function(_sound, _message)
        {
            global.vf_state.shared.said = _sound == undefined ? _message : "a sound";
            if (_sound != undefined) _sound.destroy();
        }, 0.25);
        vf_same(voicefx_job_cancel(_t.job), 0, "cancel");
        vf_until(function() { return global.vf_state.shared.said != ""; });
    });
    vf_then(function()
    {
        var _t = global.vf_state.shared;
        vf_same(_t.said, "the job was stopped", "its callback");
        vf_error(voicefx_job_progress(_t.job), VoicefxError.InvalidHandle, "forgotten");
        voicefx_sound_change_async(_t.speech, 0, function() { vf_ok(false, "no callback after shutdown"); });
        voicefx_shutdown();
        // Also not when a job is finished but its callback has not come yet
        var _short = vf_tone(440, 0.01, 0.5, 48000);
        voicefx_sound_change_async(_short, 0, function() { vf_ok(false, "no callback after shutdown, finished job"); });
        _t.from = current_time;
        while (current_time - _t.from < 100) {}
        voicefx_shutdown();
        _short.destroy();
        _t.from = current_time;
        vf_until(function() { return current_time - global.vf_state.shared.from > 500; });
    });
    vf_then(function()
    {
        var _t = global.vf_state.shared;
        vf_ok(!voicefx_chain_exists(_t.chain), "shutdown with a job running");
        _t.now.destroy();
        _t.speech.destroy();
    });
}

/// How far the player's place moved, against the clock. In a browser the frames of a test come unevenly
function vf_clock(_value, _expected, _what) { return vf_near(_value, _expected, _what, os_browser == browser_not_a_browser ? 0.2 : 0.6); }
function vf_player()
{
    var _t = global.vf_state.shared;
    _t.speech = demo_speech(1);
    _t.player = new VoicefxPlayer(_t.speech, { voice: VoicefxVoice.Robot, loop: true });
    vf_ok(!_t.player.is_playing() && _t.player.chain > 0, "not yet");
    _t.player.play();
    vf_ok(_t.player.is_playing(), "it plays");
    vf_until(function() { return global.vf_state.shared.player.position() > 0.2; });
    vf_then(function()
    {
        var _t = global.vf_state.shared;
        _t.at = _t.player.position();
        _t.from = current_time;
        vf_until(function() { return current_time - global.vf_state.shared.from > 2500; });
    });
    vf_then(function()
    {
        var _t = global.vf_state.shared, _p = _t.player;
        vf_clock(_p.position() - _t.at, (current_time - _t.from) / 1000, "its place goes with the clock");
        vf_ok(_p.gaps <= (os_browser == browser_not_a_browser ? 0 : 2), $"gaps: {_p.gaps}");
        vf_ok(_p.waiting > 0.02 && _p.waiting < 1.06, $"waiting {_p.waiting}");
        vf_log($"  waiting in the queue: {round(_p.waiting * 1000)} ms");
        vf_same(_p.set_voice(VoicefxVoice.Cave), 0, "another voice while it plays");
        _p.pause();
        vf_ok(_p.is_paused() && !_p.is_playing(), "paused");
        _t.at = _p.position();
        _t.from = current_time;
        vf_until(function() { return current_time - global.vf_state.shared.from > 300; });
    });
    vf_then(function()
    {
        var _t = global.vf_state.shared, _p = _t.player;
        vf_near(_p.position(), _t.at, "it stands still");
        _p.play();
        _p.set_speed(2);
        _p.seek(1);
        _t.from = current_time;
        vf_until(function() { return current_time - global.vf_state.shared.from > 1000; });
    });
    vf_then(function()
    {
        var _t = global.vf_state.shared, _p = _t.player;
        vf_near(_p.position(), 1 + 2 * (current_time - _t.from) / 1000, "from 1 s on, twice as fast", os_browser == browser_not_a_browser ? 0.5 : 1.4);
        // the end comes by itself, with the echoes of the cave
        _p.loop = false;
        _p.seek(5.5);
        _t.from = current_time;
        vf_until(function() { return !global.vf_state.shared.player.is_playing(); });
    });
    vf_then(function()
    {
        var _t = global.vf_state.shared, _p = _t.player, _long = (current_time - _t.from) / 1000;
        vf_ok(_long > 1 && _long < 20, $"the echoes go on after the end: {_long} s");
        _p.set_speed(1);
        _p.play();
        vf_ok(_p.is_playing() && _p.position() < 0.3, "and from the start again");
        _p.stop();
        _p.stop();
        vf_ok(!_p.is_playing(), "stopped");
        _p.destroy();
        _p.destroy();
        vf_same(voicefx_get_chain_count(), 0, "its chain is gone");
        // with a chain of the game's own
        var _c = voicefx_chain_create(_t.speech.rate, 1);
        _p = new VoicefxPlayer(_t.speech, { chain: _c, gain: 0.5, speed: 0.5 });
        _p.play();
        _p.destroy();
        vf_ok(voicefx_chain_exists(_c), "a chain of my own stays");
        voicefx_chain_destroy(_c);
        // a sound that was made beforehand
        var _s = _t.speech.play();
        vf_ok(audio_is_playing(_s), "a whole sound plays");
        vf_ok(_t.speech.__web >= 0, "with the right samples in browsers");
        if (os_browser != browser_not_a_browser) vf_log($"  this version of GameMaker {_t.speech.__web == 1 ? "needed" : "did not need"} the correction for buffer sounds");
        var _high = vf_tone(440, 0.2, 0.5, 96000), _sound = _high.play();
        vf_near(audio_sound_length(_high.__sound), 0.2, "seconds of a sound of 96000 Hz", 0.01);
        audio_stop_sound(_sound);
        _high.destroy();
        // made after another one was freed: in browsers every second one was silent (see tools/web/bridge.js)
        for (var _i = 0; _i < 6; _i++)
        {
            _high = vf_tone(440, 0.1);
            _sound = _high.play(false, 0);
            vf_ok(audio_exists(_high.__sound), $"sound {_i + 1} after a freed one: {_high.__sound}");
            audio_stop_sound(_sound);
            _high.destroy();
        }
        audio_stop_sound(_s);
        _t.speech.destroy();
        _t.speech.destroy();
        _t.from = current_time;
        vf_until(function() { return current_time - global.vf_state.shared.from > 1500; });
    });
}

function vf_left()
{
    var _t = global.vf_state.shared;
    if (_t.piece != undefined) _t.piece.destroy();
    vf_same(voicefx_get_chain_count(), 0, "chains");
    vf_same(array_length(__voicefx_players()), 0, "players");
    vf_same(array_length(__voicefx_bin()), 0, "buffers of players");
}
