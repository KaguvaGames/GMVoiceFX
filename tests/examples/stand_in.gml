// Instead of a microphone and a network: see make_project.py

global.fake_sound = undefined; // 48000 Hz, one channel, 16 bits
global.fake_at = 0;            // sample
global.fake_ready = 0;         // blocks that "have come"
global.fake_voice = true;
global.fake_running = 0;

function fake_mic_start(_device) { global.fake_running++; return 0; }
function fake_mic_stop() { global.fake_running--; }
function fake_mic_voice() { return global.fake_voice; }
function fake_mic_pcm_next(_out, _offset)
{
    if (global.fake_ready <= 0 || global.fake_at + 960 > global.fake_sound.frames) return 0;
    global.fake_ready--;
    buffer_copy(global.fake_sound.buffer, global.fake_at * 2, 1920, _out, _offset);
    global.fake_at += 960;
    return 1920;
}

/// The other end of the network: takes the packets and hears them as another player would
function FakeClient() constructor
{
    decoder = mic_opus_decoder_create(48000, 1);
    heard = buffer_create(48000 * 2 * 12, buffer_fixed, 2);
    heard_at = 0;
    packets = 0;
    bytes = 0;
    wrong = 0;
    last_number = 0;
    one = buffer_create(5760 * 2, buffer_fixed, 2);
    buffer_set_used_size(one, 5760 * 2); // buffer_copy takes nothing from a buffer that only an extension has written to
    static take = function(_buffer, _size)
    {
        if (_size < 4 || buffer_peek(_buffer, 0, buffer_u16) != last_number + 1) wrong++;
        last_number = buffer_peek(_buffer, 0, buffer_u16);
        var _n = mic_opus_decode(decoder, _buffer, 2, _size - 2, one, 0);
        if (_n != 960) wrong++;
        buffer_copy(one, 0, 1920, heard, heard_at);
        heard_at += 1920;
        packets++;
        bytes += _size;
    };
}
