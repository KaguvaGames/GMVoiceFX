/// Tries both examples and ends the game
audio_master_gain(0);
text = "";
failed = 0;
log = function(_line) { text += _line + "\n"; show_debug_message(_line); };
check = function(_ok, _what) { if (!_ok) failed++; log((_ok ? "ok      " : "FAILED  ") + _what); };
// Middle pitch in Hz, by comparing 40 ms with itself later: only for these tests
note = function(_b, _samples)
{
    var _all = [];
    for (var _at = 4800; _at + 3400 < _samples; _at += 4800)
    {
        var _best = 0, _lag = 0, _e = 0;
        for (var _i = 0; _i < 1920; _i += 4) _e += sqr(buffer_peek(_b, (_at + _i) * 2, buffer_s16));
        if (_e / 480 < 1000000) continue; // silence
        for (var _l = 120; _l < 800; _l += 4)
        {
            var _s = 0, _f = 0;
            for (var _i = 0; _i < 1920; _i += 8)
            {
                var _y = buffer_peek(_b, (_at + _i + _l) * 2, buffer_s16);
                _s += buffer_peek(_b, (_at + _i) * 2, buffer_s16) * _y;
                _f += _y * _y;
            }
            var _r = _s / sqrt(max(1, _f * _e / 2));
            if (_r > _best + 0.03) { _best = _r; _lag = _l; }
        }
        if (_best > 0.7) array_push(_all, 48000 / _lag);
    }
    array_sort(_all, true);
    return array_length(_all) > 0 ? _all[array_length(_all) div 2] : 0;
};

var _wav = voicefx_wav_load("voicefx/kristin.wav");
global.fake_sound = voicefx_sound_convert(_wav, 48000, 1, VoicefxFormat.S16);
_wav.destroy();
var _blocks = global.fake_sound.frames div 960, _before = note(global.fake_sound.buffer, global.fake_sound.frames);
log($"{_blocks} blocks, middle pitch {_before} Hz");
check(_before > 120, "the speech is there");

// ---- examples/microphone_voice.gml
var _changer = new MicrophoneVoice(VoicefxVoice.Deep), _recorder = new VoiceRecorder();
check(_changer.running, "MicrophoneVoice runs");
var _top = 0;
for (var _i = 0; _i < _blocks; _i += 2)
{
    global.fake_ready = 2;
    _changer.step(_recorder.take);
    _top = max(_top, _changer.level);
}
var _me = _recorder.finish(), _after = note(_me.buffer, _me.frames);
check(_me.frames == _blocks * 960, "every block was recorded");
check(_after > 0 && _after < _before * 0.9, $"the recorded voice is deeper: {_after} Hz");
check(_top > 0.02 && _top <= 1, $"its level: {_top}");
_changer.destroy();
_me.destroy();
check(global.fake_running == 0 && voicefx_get_chain_count() == 0, "destroy cleans up");

// ---- examples/network_voice.gml
var _client = new FakeClient(), _voice = new NetworkVoice(method(_client, _client.take), VoicefxVoice.Deep);
check(mic_get_option(MIC_OPTION.TRANSMIT) == 0, "the microphone sends no unchanged packets");
global.fake_at = 0;
repeat (20) { global.fake_ready = 1; _voice.step(); }
check(_client.packets == 0 && !_voice.sending, "silent: nothing is sent");
_voice.mode = 1;
while (global.fake_at + 960 <= global.fake_sound.frames) { global.fake_ready = 1; _voice.step(); }
check(_client.packets == _blocks - 20, $"push to talk: {_client.packets} packets");
check(_client.wrong == 0, "numbers and packets are right");
var _heard = note(_client.heard, _client.heard_at / 2);
check(_heard > 0 && _heard < _before * 0.9, $"others hear the deeper voice: {_heard} Hz, {_client.bytes * 8 / (_client.packets * 20)} kbit/s");
_voice.mode = 0;
var _until = current_time + 300, _packets = _client.packets;
while (current_time < _until) {}
global.fake_at = 0;
repeat (10) { global.fake_ready = 1; _voice.step(); }
check(_client.packets == _packets, "after letting go it stops");
_voice.mode = 2;
global.fake_voice = false;
repeat (10) { global.fake_ready = 1; _voice.step(); }
check(_client.packets == _packets, "open microphone: nothing while nobody speaks");
global.fake_voice = true;
repeat (10) { global.fake_ready = 1; _voice.step(); }
check(_client.packets == _packets + 10, "and packets as soon as somebody does");
_voice.destroy();
_voice.step();
check(voicefx_get_chain_count() == 0, "destroy cleans up, and step does nothing afterwards");

log(failed == 0 ? "RESULT=PASS" : "RESULT=FAIL");
var _f = file_text_open_write("gmvoicefx_autotest_log.txt");
file_text_write_string(_f, text);
file_text_close(_f);
game_end();
