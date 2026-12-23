/// On a real phone: the microphone, then the demo's self-test (room rm_vf_demo). Nothing is played out loud, nothing is sent and
/// nothing that was heard leaves the phone: only numbers go into the log. See make_project.py --phone
global.vf_phone_text = "";
state = "ask";
since = current_time;
passed = 0;
failed = 0;
block = buffer_create(1920, buffer_fixed, 2);
buffer_set_used_size(block, 1920);
raw = buffer_create(48000 * 2 * 12, buffer_fixed, 2);
buffer_set_used_size(raw, buffer_get_size(raw));
deep = buffer_create(48000 * 2 * 12, buffer_fixed, 2);
buffer_set_used_size(deep, buffer_get_size(deep));
blocks = 0;
got = 0;        // blocks while waiting for sound
loudest = -120;
told = current_time;
granted_at = -1;
reopened = 0;
reopened2 = 0;
voices = [VoicefxVoice.Deep, VoicefxVoice.Robot, VoicefxVoice.Radio, VoicefxVoice.Monster, VoicefxVoice.Whisper];
chains = [];
spent = array_create(array_length(voices), 0);
worst = 0;
copy = buffer_create(1920, buffer_fixed, 2);
buffer_set_used_size(copy, 1920);

say = function(_line)
{
    global.vf_phone_text += _line + "\n";
    show_debug_message("GVF: " + _line);
};
check = function(_ok, _what)
{
    if (_ok) passed++; else failed++;
    say((_ok ? "  ok     " : "  FAILED ") + _what);
};
/// The settings of GMMicrophone for these tests: nothing comes out of the loudspeaker
quiet_start = function()
{
    mic_set_option(MIC_OPTION.OUTPUT_VOLUME, 0);
    mic_set_option(MIC_OPTION.MONITOR, 0);
    mic_set_option(MIC_OPTION.TRANSMIT, 0);
    mic_set_option(MIC_OPTION.LISTEN_ONLY, 0);
    mic_set_option(MIC_OPTION.PCM_TAP, 1);
    return mic_start(-1);
};
db = function(_v) { return _v <= 0.000001 ? -120 : 20 * log10(_v); };
finish = function()
{
    if (mic_is_running()) mic_stop();
    for (var _i = 0; _i < array_length(chains); _i++) voicefx_chain_destroy(chains[_i]);
    chains = [];
    say($"microphone: {passed} passed, {failed} failed");
    state = "done";
    room_goto(rm_vf_demo);
};
say("Microphone on a real phone. Waiting for the permission (the person answers it)");
audio_master_gain(0);
