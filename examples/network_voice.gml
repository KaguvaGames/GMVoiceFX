// Example: changed voices in a multiplayer game made with GMMicrophone and any connection.
//
// The voice is changed before it is sent, so nobody ever gets the real one, and each player's computer only works on its own voice. The
// server and the other players get ordinary Opus packets: [u16 number][Opus, 20 ms, 48000 Hz, one channel].
//
//     // Create, after mic_start
//     changer = new NetworkVoice(function(_buffer, _size) { my_send_unreliable(_buffer, _size); }, VoicefxVoice.Radio);
//     // Step
//     changer.step();
//     // Clean Up
//     changer.destroy();
//
//     changer.mode = keyboard_check(ord("V")) ? 1 : 0;   // 0 = silent, 1 = send, 2 = send when somebody speaks
//     changer.set_voice(VoicefxVoice.None);              // at any time
//
// Send the bytes at once and unreliably: a voice packet that comes late is worth nothing. The listener gives them, without the number, to
// mic_opus_decode. changer.sending says whether you are heard.

/// @param {Function} _send function(buffer, size): sends the first bytes of the buffer. It is used again for the next packet
/// @param {Real} _voice a VoicefxVoice
function NetworkVoice(_send, _voice = VoicefxVoice.Radio) constructor
{
    send = _send;
    mode = 0;
    sending = false;
    chain = voicefx_chain_create(48000, 1);
    voicefx_chain_set_voice(chain, _voice);
    block = buffer_create(1920, buffer_fixed, 2);  // 20 ms, 48000 Hz, one channel, 16 bits
    packet = buffer_create(1600, buffer_fixed, 1); // [u16 number][Opus]
    buffer_set_used_size(block, 1920);
    buffer_set_used_size(packet, 1600);
    encoder = mic_opus_encoder_create(48000, 1, 24000);
    number = 0;
    send_to = 0; // current_time until which it sends
    mic_set_option(MIC_OPTION.TRANSMIT, 0); // the microphone makes no packets of its own
    mic_set_option(MIC_OPTION.PCM_TAP, 1); // but gives its sound

    static set_voice = function(_new_voice) { return voicefx_chain_set_voice(chain, _new_voice); };

    static step = function()
    {
        if (encoder <= 0) return;
        // The changed voice comes some milliseconds late: go on that much longer, or the last sound of a word is lost
        if (mode == 1) send_to = current_time + voicefx_chain_get_delay(chain) + 60;
        if (mode == 2 && mic_voice()) send_to = current_time + voicefx_chain_get_delay(chain) + 400;
        sending = current_time < send_to;
        repeat (16) // a slow frame: several blocks have come
        {
            if (mic_pcm_next(block, 0) <= 0) break;
            voicefx_process(chain, block, 0, 960); // also while nothing is sent, so that the start of a word is not cut off
            if (!sending) continue;
            var _size = mic_opus_encode(encoder, block, 0, 960, packet, 2);
            if (_size <= 0) continue;
            number = (number + 1) & $FFFF;
            buffer_poke(packet, 0, buffer_u16, number);
            send(packet, 2 + _size);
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
