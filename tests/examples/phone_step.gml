/// The steps, one after the other. Every wait has a limit
var _waited = (current_time - since) / 1000;
switch (state)
{
    case "ask":
        if (os_type == os_android && !os_check_permission("android.permission.RECORD_AUDIO")) os_request_permission("android.permission.RECORD_AUDIO");
        state = "permission";
        break;

    case "permission":
        // Android answers through os_check_permission; iOS asks by itself when the microphone opens
        if (os_type != os_android || os_check_permission("android.permission.RECORD_AUDIO"))
        {
            // just after "Allow" the app is not in front yet: Android then records exact zeros (GMMicrophone, Pixel 9)
            if (granted_at < 0) granted_at = current_time;
            if (current_time - granted_at < 1000) break;
            var _r = quiet_start();
            say($"  mic_start: {_r} {mic_error()} after {round(_waited)} s");
            state = "sound";
            since = current_time;
        }
        else if (_waited > 150)
        {
            check(false, "the microphone permission: refused, or no answer in 150 s. Microphone not tried");
            finish();
        }
        break;

    case "sound":
        // Until the person answers on iOS, the microphone gives only zeros. Then the first real block
        repeat (16)
        {
            if (mic_pcm_next(block, 0) <= 0) break;
            got++;
            var _m = voicefx_measure(block, 48000, 1, VoicefxFormat.S16);
            if (_m != undefined) loudest = max(loudest, _m.peak);
            if (_m != undefined && _m.peak > -119)
            {
                check(true, $"sound from the microphone after {round(_waited)} s");
                say("Recording 12 s. The person may speak (counting is good): only numbers are kept");
                for (var _i = 0; _i < array_length(voices); _i++)
                {
                    array_push(chains, voicefx_chain_create(48000, 1));
                    voicefx_chain_set_voice(chains[_i], voices[_i]);
                }
                state = "record";
                since = current_time;
                break;
            }
        }
        // Exact zeros: open the microphone again. Android: after 1.5 s, at most 3 times. iOS: every 5 s, since a microphone
        // opened before the person tapped Allow stays silent (GMWhisper, iPhone 13)
        if (state == "sound" && loudest <= -119 && (os_type == os_ios ? got >= 250 : (got >= 75 && reopened < 3)))
        {
            reopened++;
            mic_stop();
            say($"  {round(_waited)} s of exact zeros: the microphone opened again ({reopened}), mic_start {quiet_start()}");
            got = 0;
        }
        if (state == "sound" && current_time - told > 10000)
        {
            told = current_time;
            say($"  {round(_waited)} s: {got} blocks came, loudest {string_format(loudest, 1, 1)} dB, running {mic_is_running()}, listen only {mic_listen_only()}, restarts {mic_restarts()}, device {mic_device_current()} {mic_error()}");
        }
        if (state == "sound" && _waited > 150)
        {
            check(false, $"no sound from the microphone in 150 s (permission refused?): {mic_error()}, listen only {mic_listen_only()}");
            finish();
        }
        break;

    case "record":
        repeat (16)
        {
            if (blocks >= 600 || mic_pcm_next(block, 0) <= 0) break;
            buffer_copy(block, 0, 1920, raw, blocks * 1920);
            for (var _i = 0; _i < array_length(chains); _i++)
            {
                buffer_copy(block, 0, 1920, copy, 0);
                var _t = get_timer();
                voicefx_process(chains[_i], copy, 0, 960);
                var _d = get_timer() - _t;
                spent[_i] += _d;
                worst = max(worst, _d);
                if (_i == 0) buffer_copy(copy, 0, 1920, deep, blocks * 1920);
            }
            blocks++;
        }
        if (blocks >= 600 || _waited > 20)
        {
            check(blocks >= 600, $"blocks of 20 ms in {string_format(_waited, 1, 1)} s: {blocks}");
            var _a = voicefx_measure(raw, 48000, 1, VoicefxFormat.S16, 0, blocks * 960), _b = voicefx_measure(deep, 48000, 1, VoicefxFormat.S16, 0, blocks * 960);
            say($"  heard: level {string_format(_a.level, 1, 1)} dB, peak {string_format(_a.peak, 1, 1)} dB, loudness {string_format(_a.loudness, 1, 1)} LUFS, voiced {string_format(_a.voiced, 1, 2)}, note {string_format(_a.note, 1, 1)} Hz");
            say($"  as Deep: level {string_format(_b.level, 1, 1)} dB, peak {string_format(_b.peak, 1, 1)} dB, voiced {string_format(_b.voiced, 1, 2)}, note {string_format(_b.note, 1, 1)} Hz");
            check(_a.level > -80, "the room is not silent");
            check(is_real(_b.peak) && !is_nan(_b.peak) && _b.peak <= -0.9, "the changed voice stays under the limiter's ceiling");
            if (_a.voiced > 0.15 && _a.note > 0 && _b.note > 0)
                check(_b.note / _a.note > 0.7 && _b.note / _a.note < 0.88, $"somebody spoke: Deep is lower, {string_format(_b.note / _a.note, 1, 3)} of the note (0.794 is 4 semitones)");
            else say("  nobody spoke clearly enough: the pitch was not compared");
            for (var _i = 0; _i < array_length(voices); _i++)
            {
                var _ms = spent[_i] / 1000 / max(1, blocks * 0.02);
                say($"  {voicefx_voice_name(voices[_i])}: {string_format(_ms, 1, 1)} ms for a second of sound, live");
                check(_ms < 200, $"{voicefx_voice_name(voices[_i])} keeps up with the microphone");
                var _s = voicefx_chain_get_state(chains[_i]);
                check(_s.out_peak <= -0.9, $"{voicefx_voice_name(voices[_i])} under the ceiling: {string_format(_s.out_peak, 1, 1)} dB");
            }
            say($"  the slowest block: {string_format(worst / 1000, 1, 2)} ms");
            mic_stop();
            // examples/microphone_voice.gml as it is, with the real microphone
            changer = new MicrophoneVoice(VoicefxVoice.Robot);
            recorder = new VoiceRecorder();
            check(changer.running, "MicrophoneVoice starts the microphone");
            state = "example1";
            since = current_time;
        }
        break;

    case "example1":
        changer.step(recorder.take);
        if (_waited > 3)
        {
            changer.destroy();
            var _s = recorder.finish(), _m = voicefx_sound_measure(_s);
            check(_s.seconds > 2.4 && _s.seconds < 3.6, $"MicrophoneVoice: {string_format(_s.seconds, 1, 2)} s recorded in 3 s");
            check(_m.level > -80 && _m.peak <= -0.9, $"its level {string_format(_m.level, 1, 1)} dB, peak {string_format(_m.peak, 1, 1)} dB");
            _s.destroy();
            // examples/network_voice.gml, with a stand-in for the network that takes the packets
            client = new FakeClient();
            quiet_start();
            sender = new NetworkVoice(method(client, client.take), VoicefxVoice.Radio);
            sender.mode = 1;
            state = "example2";
            since = current_time;
        }
        break;

    case "example2":
        sender.step();
        // the microphone opened again may give exact zeros at first (Pixel 9): as above, open it again, at most 3 times
        if (_waited > 1.5 && client.heard_at > 0 && reopened2 < 3)
        {
            var _so_far = voicefx_measure(client.heard, 48000, 1, VoicefxFormat.S16, 0, client.heard_at / 2);
            if (_so_far == undefined || _so_far.level < -100)
            {
                reopened2++;
                mic_stop();
                say($"  NetworkVoice: 1.5 s of silence, the microphone opened again ({reopened2}), mic_start {quiet_start()}");
                client.heard_at = 0;
                client.packets = 0;
                client.bytes = 0;
                since = current_time;
                break;
            }
            reopened2 = 3;
        }
        if (_waited > 3)
        {
            sender.destroy();
            mic_stop();
            var _m = voicefx_measure(client.heard, 48000, 1, VoicefxFormat.S16, 0, client.heard_at / 2);
            check(client.packets > 120 && client.packets < 180, $"NetworkVoice: {client.packets} packets in 3 s, {string_format(client.bytes * 8 / max(1, client.packets * 20), 1, 1)} kbit/s");
            check(client.wrong == 0 && _m != undefined && _m.level > -80, $"others would hear it: level {string_format(_m.level, 1, 1)} dB");
            finish();
        }
        break;
}
