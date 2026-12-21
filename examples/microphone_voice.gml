// Example: your own voice, changed, with GMMicrophone by Kaguva Games. Copy these functions into a script.
//
//     // Create
//     changer = new MicrophoneVoice(VoicefxVoice.Monster);
//     // Step: hands every changed block of 20 ms to you
//     changer.step(function(_buffer, _bytes) { /* record it, send it, measure it */ });
//     // Clean Up
//     changer.destroy();
//
// GMMicrophone gives its cleaned sound (echo, noise and volume are done there) as blocks of 960 samples, 48000 Hz, one channel,
// 16 bits: what voicefx_process takes. So leave VoicefxEffect.Denoise and VoicefxVoice.Clean out here.
//
// Android: ask for the permission first, as GMMicrophone's README says.

function MicrophoneVoice(_voice = VoicefxVoice.Robot) constructor
{
    chain = voicefx_chain_create(48000, 1);
    voicefx_chain_set_voice(chain, _voice);
    block = buffer_create(1920, buffer_fixed, 2);
    buffer_set_used_size(block, 1920);
    level = 0; // 0 to 1: how loud the changed voice is

    mic_set_option(MIC_OPTION.TRANSMIT, 0); // nothing goes out unchanged
    mic_set_option(MIC_OPTION.PCM_TAP, 1);
    running = mic_start(-1) >= 0;

    static set_voice = function(_new_voice) { return voicefx_chain_set_voice(chain, _new_voice); };

    /// @param {Function} _take function(buffer, bytes): the buffer is used again for the next block
    static step = function(_take)
    {
        if (!running) return;
        repeat (16) // a slow frame: several blocks have come
        {
            if (mic_pcm_next(block, 0) <= 0) break;
            voicefx_process(chain, block, 0, 960);
            _take(block, 1920);
        }
        level = power(10, voicefx_chain_get_state(chain).out_level / 20);
    };

    static destroy = function()
    {
        if (running) mic_stop();
        running = false;
        if (chain > 0) voicefx_chain_destroy(chain);
        chain = 0;
        if (buffer_exists(block)) buffer_delete(block);
    };
}

/// Example of _take: keeps the changed voice, to play or save it afterwards
///
///     recorder = new VoiceRecorder();
///     changer.step(recorder.take);
///     sound = recorder.finish();                // a VoicefxSound: sound.play(), voicefx_wav_save(sound, "me.wav")
function VoiceRecorder() constructor
{
    __all = buffer_create(96000, buffer_grow, 1);
    take = method(self, function(_buffer, _bytes)
    {
        var _at = buffer_tell(__all);
        if (buffer_get_size(__all) < _at + _bytes) buffer_resize(__all, (_at + _bytes) * 2);
        buffer_copy(_buffer, 0, _bytes, __all, _at);
        buffer_seek(__all, buffer_seek_start, _at + _bytes);
    });
    static finish = function()
    {
        var _bytes = buffer_tell(__all), _b = buffer_create(max(1, _bytes), buffer_fixed, 2);
        buffer_copy(__all, 0, _bytes, _b, 0);
        buffer_set_used_size(_b, buffer_get_size(_b));
        buffer_delete(__all);
        return new VoicefxSound(_b, 48000, 1, VoicefxFormat.S16, 0, _bytes / 2);
    };
}
