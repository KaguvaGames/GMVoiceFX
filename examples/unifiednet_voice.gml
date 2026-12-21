// Example: changed voices in a multiplayer game made with UnifiedNet and GMMicrophone.
//
// The voice is changed before it is sent, so nobody ever gets the real one, and each player's computer only works on its own voice. The
// server and the other players need no change: they get ordinary voice packets (UnifiedNet's lane UNIFIED_NET_LANE_VOICE).
//
// Your client object inherits from obj_unified_net_client_voice, as for a voice without changes. Then:
//
//     // Create, after event_inherited()
//     changer = new UnifiedNetVoice(id, VoicefxVoice.Radio);
//     // Step, after event_inherited()
//     changer.step();
//     // Clean Up, before event_inherited()
//     changer.destroy();
//
//     changer.mode = keyboard_check(ord("V")) ? 1 : 0;   // 0 = silent, 1 = send, 2 = send when somebody speaks
//     changer.set_voice(VoicefxVoice.None);              // at any time
//
// Use changer.mode in place of voice_talk() and voice_set_mode(): those would send the unchanged voice too. voice_level() of the others
// works as before; changer.sending says whether you are heard.

/// @param {Id.Instance} _client the instance of your client object
/// @param {Real} _voice a VoicefxVoice
function UnifiedNetVoice(_client, _voice = VoicefxVoice.Radio) constructor
{
    client = _client;
    mode = 0;
    sending = false;
    chain = voicefx_chain_create(48000, 1);
    voicefx_chain_set_voice(chain, _voice);
    block = buffer_create(1920, buffer_fixed, 2);  // 20 ms, 48000 Hz, one channel, 16 bits
    packet = buffer_create(1600, buffer_fixed, 1); // [u16 number][Opus], as obj_unified_net_client_voice sends it
    buffer_set_used_size(block, 1920);
    buffer_set_used_size(packet, 1600);
    encoder = mic_opus_encoder_create(48000, 1, 24000);
    number = 0;
    send_to = 0; // current_time until which it sends
    client.voice_set_mode(0);              // the microphone makes no packets of its own
    mic_set_option(MIC_OPTION.PCM_TAP, 1); // but gives its sound

    static set_voice = function(_new_voice) { return voicefx_chain_set_voice(chain, _new_voice); };

    static step = function()
    {
        if (!client.voice_on || encoder <= 0) return;
        // The changed voice comes some milliseconds late: go on that much longer, or the last sound of a word is lost
        if (mode == 1) send_to = current_time + voicefx_chain_get_delay(chain) + 60;
        if (mode == 2 && mic_voice()) send_to = current_time + voicefx_chain_get_delay(chain) + 400;
        sending = current_time < send_to && client.voice_lanes;
        repeat (16) // a slow frame: several blocks have come
        {
            if (mic_pcm_next(block, 0) <= 0) break;
            voicefx_process(chain, block, 0, 960); // also while nothing is sent, so that the start of a word is not cut off
            if (!sending) continue;
            var _size = mic_opus_encode(encoder, block, 0, 960, packet, 2);
            if (_size <= 0) continue;
            number = (number + 1) & $FFFF;
            buffer_poke(packet, 0, buffer_u16, number);
            client.unified_net_send_lane(UNIFIED_NET_LANE_VOICE, packet, 2 + _size, UNIFIED_SEND.UNRELIABLE_NO_NAGLE);
        }
    };

    static destroy = function()
    {
        if (encoder > 0) mic_opus_encoder_destroy(encoder);
        encoder = 0;
        if (chain > 0) voicefx_chain_destroy(chain);
        chain = 0;
        if (buffer_exists(block)) buffer_delete(block);
        if (buffer_exists(packet)) buffer_delete(packet);
    };
}
