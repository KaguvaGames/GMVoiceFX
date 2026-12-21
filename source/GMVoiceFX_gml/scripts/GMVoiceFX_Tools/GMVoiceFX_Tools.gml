// GMVoiceFX: sounds, WAV files, a player and other helpers in GML, on top of the voicefx_* functions. Copy this script with the
// extension.

// --------------------------------------------------------------------------------------------------------------- Effects

/// Adds an effect to a chain. Returns its number, or a negative VoicefxError.
///
///     pitch = voicefx_effect_add(chain, VoicefxEffect.Pitch, [VoicefxParam.Pitch, -4, VoicefxParam.Formant, -2]);
///
/// @param {Real} _chain
/// @param {Real} _type a VoicefxEffect
/// @param {Array} _values a VoicefxParam and its value, again and again. The others keep their normal ones
/// @param {Real} _index its place in the chain, 0 = first. -1 = last
function voicefx_effect_add(_chain, _type, _values = [], _index = -1)
{
    var _effect = __voicefx_effect_add(_chain, _type, _index, true);
    if (_effect <= 0) return _effect;
    for (var _i = 0; _i + 1 < array_length(_values); _i += 2)
    {
        var _code = __voicefx_effect_set(_chain, _effect, _values[_i], _values[_i + 1], 0);
        if (_code != VoicefxError.Ok)
        {
            voicefx_effect_remove(_chain, _effect);
            voicefx_param_info(_type, _values[_i]); // says again what was wrong
            return _code;
        }
    }
    return _effect;
}

/// Changes a value of an effect, without a click also while sound runs. Values outside its range are moved into it.
/// @param {Real} _chain
/// @param {Real} _effect
/// @param {Real} _param a VoicefxParam
/// @param {Real} _value
/// @param {Real} _ramp milliseconds until it is there. -1 = VoicefxSetting.Ramp (20)
function voicefx_effect_set(_chain, _effect, _param, _value, _ramp = -1)
{
    return __voicefx_effect_set(_chain, _effect, _param, _value, _ramp);
}

/// The first effect of this type in a chain, or 0
/// @param {Real} _chain
/// @param {Real} _type a VoicefxEffect
function voicefx_chain_find(_chain, _type)
{
    var _all = voicefx_chain_get_effects(_chain);
    for (var _i = 0; _i < array_length(_all); _i++) if (voicefx_effect_get_type(_chain, _all[_i]) == _type) return _all[_i];
    return 0;
}

/// Everything a chain is set to, as text: to keep a voice that a player made. voicefx_chain_load reads it. "" = no such chain
/// @param {Real} _chain
function voicefx_chain_save(_chain)
{
    if (!voicefx_chain_exists(_chain)) return "";
    var _settings = [], _effects = [];
    for (var _i = 0; _i <= VoicefxSetting.Ramp; _i++) array_push(_settings, voicefx_chain_get_setting(_chain, _i));
    var _all = voicefx_chain_get_effects(_chain);
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _type = voicefx_effect_get_type(_chain, _all[_i]), _params = voicefx_effect_params(_type), _values = [];
        for (var _k = 0; _k < array_length(_params); _k++)
        {
            array_push(_values, _params[_k]);
            array_push(_values, voicefx_effect_get(_chain, _all[_i], _params[_k]));
        }
        array_push(_effects, [_type, voicefx_effect_is_enabled(_chain, _all[_i]) ? 1 : 0, _values]);
    }
    return json_stringify(["GMVoiceFX", 1, _settings, _effects]);
}

/// Sets a chain to what voicefx_chain_save wrote. Returns true, or false when the text is something else; the chain is then empty or
/// has only a part of it
/// @param {Real} _chain
/// @param {String} _text
function voicefx_chain_load(_chain, _text)
{
    if (!voicefx_chain_exists(_chain)) return false;
    var _all = undefined;
    try
    {
        _all = json_parse(_text);
    }
    catch (_e)
    {
        return false;
    }
    if (!is_array(_all) || array_length(_all) != 4 || _all[0] != "GMVoiceFX" || !is_array(_all[2]) || !is_array(_all[3])) return false;
    voicefx_chain_clear(_chain);
    for (var _i = 0; _i < min(array_length(_all[2]), VoicefxSetting.Ramp + 1); _i++)
    {
        if (!is_real(_all[2][_i])) return false;
        voicefx_chain_set_setting(_chain, _i, _all[2][_i]);
    }
    for (var _i = 0; _i < array_length(_all[3]); _i++)
    {
        var _one = _all[3][_i];
        if (!is_array(_one) || array_length(_one) != 3 || !is_real(_one[0]) || !is_real(_one[1]) || !is_array(_one[2])) return false;
        for (var _k = 0; _k < array_length(_one[2]); _k++) if (!is_real(_one[2][_k])) return false;
        var _effect = voicefx_effect_add(_chain, _one[0], _one[2]);
        if (_effect <= 0) return false;
        if (_one[1] < 0.5) voicefx_effect_enable(_chain, _effect, false);
    }
    return true;
}

// ----------------------------------------------------------------------------------------------------------- Live sound

/// Sends a block of sound through a chain: what a microphone gave, what came over the network, what goes into an audio queue. Blocks
/// can have any size, also a different one each time. Returns the frames written, or a negative VoicefxError.
///
///     voicefx_process(chain, pcm, 0, 960);   // 960 samples of buffer_s16, in place
///
/// @param {Real} _chain
/// @param {Id.Buffer} _source
/// @param {Real} _offset bytes
/// @param {Real} _frames samples of each channel. -1 = to the end of the buffer
/// @param {Real} _format a VoicefxFormat
/// @param {Id.Buffer} _destination undefined = back into the same place
/// @param {Real} _destination_offset bytes
/// @param {Real} _destination_format undefined = as the source
function voicefx_process(_chain, _source, _offset = 0, _frames = -1, _format = VoicefxFormat.S16, _destination = undefined, _destination_offset = 0, _destination_format = undefined)
{
    if (_destination_format == undefined) _destination_format = _format;
    if (_destination == undefined)
    {
        _destination = _source;
        _destination_offset = _offset;
    }
    return __voicefx_process(_chain, _source, _offset, _frames, _format, _destination, _destination_offset, -1, _destination_format, false);
}

/// The same with another speed and no change of pitch: _frames go in, _destination_frames come out (0.25 to 4 times as fast is
/// useful). It makes the chain about 85 ms later from its first call on, until voicefx_chain_reset
function voicefx_process_stretched(_chain, _source, _offset, _frames, _format, _destination, _destination_offset, _destination_frames, _destination_format = undefined)
{
    if (_destination_format == undefined) _destination_format = _format;
    return __voicefx_process(_chain, _source, _offset, _frames, _format, _destination, _destination_offset, _destination_frames, _destination_format, true);
}

/// Loudness, peak, note... of samples in a buffer: a VoicefxMeasure, or undefined
/// @param {Id.Buffer} _buffer
/// @param {Real} _rate Hz
/// @param {Real} _channels
/// @param {Real} _format a VoicefxFormat
/// @param {Real} _offset bytes
/// @param {Real} _frames -1 = to the end
function voicefx_measure(_buffer, _rate, _channels = 1, _format = VoicefxFormat.S16, _offset = 0, _frames = -1)
{
    return __voicefx_measure(_buffer, _offset, _frames, _format, _channels, _rate);
}

// --------------------------------------------------------------------------------------------------------- Whole sounds

/// A sound in a buffer. Make one from your own samples, or with voicefx_wav_load, voicefx_sound_change...
/// @param {Id.Buffer} _buffer it belongs to this sound from now on: destroy() deletes it
/// @param {Real} _rate Hz
/// @param {Real} _channels
/// @param {Real} _format a VoicefxFormat
/// @param {Real} _offset where the samples begin, in bytes
/// @param {Real} _frames samples of each channel. -1 = to the end of the buffer
function VoicefxSound(_buffer, _rate, _channels = 1, _format = VoicefxFormat.S16, _offset = 0, _frames = -1) constructor
{
    buffer = _buffer;
    rate = _rate;
    channels = _channels;
    format = _format;
    offset = _offset;
    frames = _frames >= 0 ? _frames : floor((buffer_get_size(_buffer) - _offset) / (_channels * voicefx_format_bytes(_format)));
    seconds = frames / _rate;
    __sound = -1;       // GameMaker's, made when it is played for the first time
    __play_buffer = -1;
    __web = 0;

    /// Plays it with GameMaker's audio, all of it at once: for effects that were made beforehand. Returns the same as audio_play_sound
    static play = function(_loop = false, _gain = 1, _priority = 10)
    {
        if (buffer < 0) return -1;
        if (__sound < 0)
        {
            var _s = __voicefx_playable(self);
            if (_s == undefined) return -1;
            __play_buffer = _s;
            __voicefx_web_sound(true, 0); // only does something in browsers
            __sound = audio_create_buffer_sound(_s, buffer_s16, min(rate, 48000), 0, buffer_get_size(_s), channels == 2 ? audio_stereo : audio_mono);
            __web = __voicefx_web_sound(false, buffer_peek(_s, 0, buffer_s16) / 32768);
        }
        return audio_play_sound(__sound, _priority, _loop, _gain);
    };

    /// Stops it and frees its memory
    static destroy = function()
    {
        if (__sound >= 0)
        {
            audio_stop_sound(__sound);
            audio_free_buffer_sound(__sound);
            __voicefx_throw_away(__play_buffer);
        }
        if (buffer >= 0) buffer_delete(buffer);
        __sound = -1;
        __play_buffer = -1;
        buffer = -1;
        frames = 0;
    };
}

/// Bytes of one sample
/// @param {Real} _format a VoicefxFormat
function voicefx_format_bytes(_format)
{
    switch (_format)
    {
        case VoicefxFormat.U8: return 1;
        case VoicefxFormat.S16: return 2;
        case VoicefxFormat.S24: return 3;
        case VoicefxFormat.F64: return 8;
    }
    return 4;
}

/// Loads a WAV file: an included file, or one in the save folder. Returns a VoicefxSound, or undefined: voicefx_last_error() says why
/// @param {String} _path
function voicefx_wav_load(_path)
{
    var _b = file_exists(_path) ? buffer_load(_path) : -1;
    // Linux and iPhone: the runner writes included files in small letters
    if (_b < 0 && file_exists(string_lower(_path))) _b = buffer_load(string_lower(_path));
    if (_b < 0)
    {
        _b = buffer_create(1, buffer_fixed, 1); // nothing: fails with a clear message
        __voicefx_wav_info(_b, 0, 0);
        buffer_delete(_b);
        return undefined;
    }
    var _sound = voicefx_wav_read(_b);
    buffer_delete(_b);
    return _sound;
}

/// The same from a buffer that holds a WAV file. The buffer stays yours
/// @param {Id.Buffer} _buffer
/// @param {Real} _offset
/// @param {Real} _size -1 = to its end
function voicefx_wav_read(_buffer, _offset = 0, _size = -1)
{
    var _w = __voicefx_wav_info(_buffer, _offset, _size);
    if (_w == undefined) return undefined;
    var _format = _w.format == VoicefxFormat.S24 ? VoicefxFormat.F32 : _w.format;
    var _b = buffer_create(max(1, _w.frames * _w.channels * voicefx_format_bytes(_format)), buffer_fixed, 1);
    buffer_set_used_size(_b, buffer_get_size(_b));
    __voicefx_convert(_buffer, _w.offset, _w.frames, _w.format, _w.channels, _w.rate, _b, 0, _format, _w.channels, _w.rate);
    return new VoicefxSound(_b, _w.rate, _w.channels, _format, 0, _w.frames);
}

/// Where the samples are inside a WAV file in a buffer: a VoicefxWav, or undefined
/// @param {Id.Buffer} _buffer
/// @param {Real} _offset
/// @param {Real} _size -1 = to its end
function voicefx_wav_info(_buffer, _offset = 0, _size = -1) { return __voicefx_wav_info(_buffer, _offset, _size); }

/// Writes a sound as a WAV file of 16 bits into a new buffer. Yours: delete it
/// @param {Struct.VoicefxSound} _sound
function voicefx_wav_write(_sound)
{
    var _bytes = _sound.frames * _sound.channels * 2, _w = buffer_create(44 + _bytes, buffer_fixed, 1);
    buffer_write(_w, buffer_text, "RIFF");
    buffer_write(_w, buffer_u32, 36 + _bytes);
    buffer_write(_w, buffer_text, "WAVEfmt ");
    buffer_write(_w, buffer_u32, 16);
    buffer_write(_w, buffer_u16, 1);
    buffer_write(_w, buffer_u16, _sound.channels);
    buffer_write(_w, buffer_u32, _sound.rate);
    buffer_write(_w, buffer_u32, _sound.rate * _sound.channels * 2);
    buffer_write(_w, buffer_u16, _sound.channels * 2);
    buffer_write(_w, buffer_u16, 16);
    buffer_write(_w, buffer_text, "data");
    buffer_write(_w, buffer_u32, _bytes);
    buffer_set_used_size(_w, 44 + _bytes);
    if (_bytes > 0) __voicefx_convert(_sound.buffer, _sound.offset, _sound.frames, _sound.format, _sound.channels, _sound.rate, _w, 44, VoicefxFormat.S16, _sound.channels, _sound.rate);
    return _w;
}

/// Saves a sound as a WAV file of 16 bits in the save folder
/// @param {Struct.VoicefxSound} _sound
/// @param {String} _path
function voicefx_wav_save(_sound, _path)
{
    var _w = voicefx_wav_write(_sound);
    buffer_save(_w, _path);
    buffer_delete(_w);
}

/// A sound with another rate, number of channels or format: a new VoicefxSound, or undefined
/// @param {Struct.VoicefxSound} _sound
/// @param {Real} _rate Hz
/// @param {Real} _channels
/// @param {Real} _format a VoicefxFormat
function voicefx_sound_convert(_sound, _rate, _channels = undefined, _format = undefined)
{
    if (_channels == undefined) _channels = _sound.channels;
    if (_format == undefined) _format = _sound.format;
    var _n = __voicefx_converted_frames(_sound.frames, _sound.rate, _rate);
    var _b = buffer_create(max(1, _n * _channels * voicefx_format_bytes(_format)), buffer_fixed, 1);
    buffer_set_used_size(_b, buffer_get_size(_b));
    if (__voicefx_convert(_sound.buffer, _sound.offset, _sound.frames, _sound.format, _sound.channels, _sound.rate, _b, 0, _format, _channels, _rate) < 0)
    {
        buffer_delete(_b);
        return undefined;
    }
    return new VoicefxSound(_b, _rate, _channels, _format, 0, _n);
}

/// Loudness, peak, note... of a sound: a VoicefxMeasure, or undefined
/// @param {Struct.VoicefxSound} _sound
function voicefx_sound_measure(_sound)
{
    return __voicefx_measure(_sound.buffer, _sound.offset, _sound.frames, _sound.format, _sound.channels, _sound.rate);
}

/// A whole sound through the effects of a chain, now. Returns a new VoicefxSound, or undefined: voicefx_last_error() says why. The delay
/// of the chain is taken off. The chain is only read: sound that runs through it isn't disturbed, and its rate doesn't matter.
/// @param {Struct.VoicefxSound} _sound
/// @param {Real} _chain 0 = no effects, only the speed
/// @param {Real} _speed 0.25 to 4: faster or slower with the same pitch
/// @param {Real} _tail seconds of echo to keep after the end. -1 = all
/// @param {Real} _format of the new sound: a VoicefxFormat
function voicefx_sound_change(_sound, _chain, _speed = 1, _tail = -1, _format = VoicefxFormat.S16)
{
    var _job = __voicefx_job_now(_chain, _sound.rate, _sound.channels, _sound.buffer, _sound.offset, _sound.frames, _sound.format, _speed, _tail, _format);
    return _job > 0 ? __voicefx_fetch(_job, _sound.rate, _sound.channels, _format) : undefined;
}

/// The same in the background, for long sounds: the game goes on. Returns a job, or a negative VoicefxError.
/// @param {Struct.VoicefxSound} _sound it is copied: you can destroy it at once
/// @param {Real} _chain it is copied too
/// @param {Function} _callback function(sound, message): the new VoicefxSound, or undefined and what went wrong
/// @param {Real} _speed
/// @param {Real} _tail
/// @param {Real} _format
function voicefx_sound_change_async(_sound, _chain, _callback, _speed = 1, _tail = -1, _format = VoicefxFormat.S16)
{
    var _me = { after: _callback, rate: _sound.rate, channels: _sound.channels, format: _format };
    return __voicefx_job_start(_chain, _sound.rate, _sound.channels, _sound.buffer, _sound.offset, _sound.frames, _sound.format, _speed, _tail, _format, method(_me, function(_job, _frames, _message)
    {
        var _new = __voicefx_fetch(_job, rate, channels, format); // also takes a failed job out of the list
        if (_new == undefined && voicefx_last_error_code() == VoicefxError.InvalidHandle) return; // finished just before voicefx_shutdown
        var _call = after;
        _call(_new, _new == undefined ? (_message != "" ? _message : voicefx_last_error()) : "");
    }));
}
/// Stops a job. Its callback comes with undefined, or with the sound when it was just finished
/// @param {Real} _job
function voicefx_job_cancel(_job) { return __voicefx_job_cancel(_job); }
/// How far a job is: 0 to 1. Below 0: it is over and its callback was called
/// @param {Real} _job
function voicefx_job_progress(_job) { return __voicefx_job_progress(_job); }

/// @ignore
function __voicefx_fetch(_job, _rate, _channels, _format)
{
    var _bytes = __voicefx_job_size(_job);
    if (_bytes < 0) return undefined;
    var _b = buffer_create(max(1, _bytes), buffer_fixed, 1);
    buffer_set_used_size(_b, buffer_get_size(_b));
    if (__voicefx_job_read(_job, _b, 0) < 0)
    {
        buffer_delete(_b);
        return undefined;
    }
    return new VoicefxSound(_b, _rate, _channels, _format, 0, _bytes / (_channels * voicefx_format_bytes(_format)));
}

/// @ignore The samples as GameMaker's audio takes them
function __voicefx_playable(_s)
{
    if (_s.frames <= 0) return undefined;
    var _rate = min(_s.rate, 48000), _n = __voicefx_converted_frames(_s.frames, _s.rate, _rate); // it plays nothing above 48000 Hz
    if (_n <= 0) return undefined;
    var _b = buffer_create(_n * _s.channels * 2, buffer_fixed, 2);
    buffer_set_used_size(_b, buffer_get_size(_b));
    if (__voicefx_convert(_s.buffer, _s.offset, _s.frames, _s.format, _s.channels, _s.rate, _b, 0, VoicefxFormat.S16, _s.channels, _rate) < 0)
    {
        buffer_delete(_b);
        return undefined;
    }
    return _b;
}

// ----------------------------------------------------------------------------------------------------------- The player

/// Plays a sound through a chain, live: values, voices and the speed can change while it plays. It looks after itself every frame until
/// destroy(). What is heard now was worked out `waiting` seconds ago (about 0.15): for effects that never change, voicefx_sound_change
/// and VoicefxSound.play() start at once instead.
///
///     sound = voicefx_wav_load("guard.wav");
///     player = new VoicefxPlayer(sound, { voice: VoicefxVoice.Robot, loop: true });
///     player.play();
///     voicefx_effect_set(player.chain, voicefx_chain_find(player.chain, VoicefxEffect.Pitch), VoicefxParam.Note, 90);
///     ...
///     player.destroy();
///
/// A chain of your own must have the rate and channels of the sound (at most 48000 Hz).
///
/// @param {Struct.VoicefxSound} _sound it stays yours: destroy it after the player
/// @param {Struct} _options any of: voice, chain (one of your own), loop, speed, gain, ahead, ahead_most, priority, emitter
function VoicefxPlayer(_sound, _options = undefined) constructor
{
    sound = _sound;
    chain = 0;               // change it as you like, with all voicefx_effect_ and voicefx_chain_ functions
    loop = false;
    speed_now = 1;           // set_speed
    gain = 1;                // of what is played: changes at once
    ahead = 0.12;            // seconds of sound that wait in the queue, at least. Less = changes are heard sooner, more = safer on slow frames
    ahead_most = 1;          // it grows by itself up to this when frames are slow
    priority = 100;
    emitter = undefined;     // an audio emitter, for a place in the world

    // Read these
    gaps = 0;                // how often the queue ran empty
    waiting = 0;             // seconds of sound in the queue now: how long a change takes until it is heard

    __own_chain = true;
    __voice = -1;
    if (is_struct(_options))
    {
        var _names = variable_struct_get_names(_options);
        for (var _i = 0; _i < array_length(_names); _i++)
        {
            switch (_names[_i])
            {
                case "voice": __voice = _options.voice; break;
                case "chain": chain = _options.chain; __own_chain = false; break;
                case "loop": loop = _options.loop; break;
                case "speed": speed_now = clamp(_options.speed, 0.25, 4); break;
                case "gain": gain = _options.gain; break;
                case "ahead": ahead = _options.ahead; break;
                case "ahead_most": ahead_most = _options.ahead_most; break;
                case "priority": priority = _options.priority; break;
                case "emitter": emitter = _options.emitter; break;
                default: show_error("GMVoiceFX: VoicefxPlayer has no option called " + _names[_i], true);
            }
        }
    }
    // GameMaker plays nothing above 48000 Hz
    __copy = _sound.rate > 48000 ? voicefx_sound_convert(_sound, 48000) : undefined;
    if (__copy != undefined) sound = __copy;
    if (__own_chain) chain = voicefx_chain_create(sound.rate, sound.channels);
    if (__voice >= 0) voicefx_chain_set_voice(chain, __voice);

    __playing_sound = -1;
    __queue = -1;
    __playing = false;
    __paused = false;
    __pieces = [];           // { buffer, start, finish }: GameMaker reads them while they play
    __piece = 0.05;          // seconds that go into the queue at once, at least: with many small ones GameMaker's sound has dropouts
    __at = 0;                // frames: where GameMaker said it is
    __in = -1;               // frames: what it said last
    __lost = 0;              // frames: how far around it to look
    __again = -1;            // frames: where pieces were queued a second time
    __rendered = 0;          // frames of output that were made
    __heard = 0;             // frames
    __filled = 0;
    __need = ahead;
    __place = 0;             // frames of the sound that went in, with its fraction
    __turned = false;        // it began again from the start: a loop
    __left = -1;             // frames of echo still to come after the end
    __stretched = speed_now != 1;
    __size = sound.channels * voicefx_format_bytes(sound.format);
    __silence = -1;
    array_push(__voicefx_players(), self);
    __voicefx_wake();

    /// From where it is. After the end: from the start
    static play = function()
    {
        if (__paused)
        {
            pause(false);
            return;
        }
        if (__playing) return;
        if (__finished()) __rewind(0);
        __playing = true;
        update(0);
    };

    /// Silence at once, and back to the start
    static stop = function()
    {
        __playing = false;
        __paused = false;
        __close();
        __rewind(0);
    };

    /// @param {Bool} _pause
    static pause = function(_pause = true)
    {
        if (_pause == __paused || !__playing) return;
        __paused = _pause;
        if (__playing_sound < 0) return;
        if (_pause) audio_pause_sound(__playing_sound);
        else audio_resume_sound(__playing_sound);
    };

    static is_playing = function() { return __playing && !__paused; };
    static is_paused = function() { return __paused; };

    /// Goes to that second of the sound at once: what was waiting in the queue is not heard
    /// @param {Real} _seconds
    static seek = function(_seconds)
    {
        __close();
        __rewind(clamp(_seconds, 0, sound.seconds) * sound.rate);
    };

    /// The second of the sound that is heard now, about
    static position = function()
    {
        var _back = (__rendered - __heard) * speed_now + voicefx_chain_get_delay(chain) / 1000 * sound.rate;
        var _now = __place - _back;
        if (_now < 0 && __turned && sound.frames > 0) _now += sound.frames;
        return clamp(_now, 0, sound.frames) / sound.rate;
    };

    /// @param {Real} _voice a VoicefxVoice
    static set_voice = function(_voice) { return voicefx_chain_set_voice(chain, _voice); };

    /// Faster or slower with the same pitch. The first change from 1 makes the sound about 85 ms later
    /// @param {Real} _speed 0.25 to 4
    static set_speed = function(_speed)
    {
        speed_now = clamp(_speed, 0.25, 4);
        if (speed_now != 1) __stretched = true;
    };

    static destroy = function()
    {
        var _all = __voicefx_players();
        for (var _i = array_length(_all) - 1; _i >= 0; _i--) if (_all[_i] == self) array_delete(_all, _i, 1);
        __playing = false;
        __paused = false;
        __close();
        if (__own_chain && chain > 0) voicefx_chain_destroy(chain);
        if (__silence >= 0) buffer_delete(__silence);
        __silence = -1;
        if (__copy != undefined) __copy.destroy();
        __copy = undefined;
        chain = 0;
    };

    /// Runs by itself every frame
    /// @param {Real} _passed seconds
    static update = function(_passed = delta_time / 1000000)
    {
        if (!__playing || __paused) return;
        var _web = os_browser != browser_not_a_browser, _rate = sound.rate;
        if (_web && !audio_system_is_available()) return; // browsers: no sound before the first press
        if (__playing_sound >= 0)
        {
            __clock(_passed);
            if (!audio_is_playing(__playing_sound))
            {
                // It ran empty: over, or the game was too slow
                if (!__queue_again())
                {
                    __heard = __rendered;
                    __close_sound();
                    if (__finished())
                    {
                        __playing = false;
                        waiting = 0;
                        return;
                    }
                }
                gaps++;
                __need = min(max(ahead_most - __piece, ahead), __need * 1.5);
            }
        }
        // __fill puts a piece more than this into it. Slow frames need more in the queue. That goes away again slowly
        __need = clamp(_passed * 2.5 + 0.05, max(ahead, __need - _passed * 0.02), max(ahead_most - __piece, ahead));
        __fill(__need);
        if (__playing_sound < 0 && __queue >= 0) __start(_web);
        if (__playing_sound >= 0) audio_sound_gain(__playing_sound, gain, 0);
        waiting = (__rendered - __heard) / _rate;
        while (array_length(__pieces) > 0 && __pieces[0].finish < __heard - _rate)
        {
            __voicefx_throw_away(__pieces[0].buffer);
            array_delete(__pieces, 0, 1);
        }
    };

    /// @ignore
    static __finished = function() { return !loop && __place >= sound.frames && __left == 0; };

    /// @ignore
    static __rewind = function(_frame)
    {
        __place = _frame;
        __turned = false;
        __left = -1;
        __stretched = speed_now != 1;
        voicefx_chain_reset(chain);
    };

    /// Works out the next _want frames. Returns how many there were
    /// @ignore
    static __render = function(_b, _want)
    {
        var _done = 0, _guard = 0;
        while (_done < _want && _guard < 1000)
        {
            _guard++;
            if (__place >= sound.frames && loop && sound.frames > 0)
            {
                __place -= sound.frames;
                __turned = true;
            }
            var _n = _want - _done, _code = 0;
            if (__place < sound.frames)
            {
                // a part of the sound
                var _from = floor(__place), _go = speed_now;
                if (!__stretched) _go = 1;
                _n = min(_n, max(1, ceil((sound.frames - __place) / _go)));
                var _in = min(floor(__place + _n * _go), sound.frames) - _from;
                _code = __voicefx_process(chain, sound.buffer, sound.offset + _from * __size, _in, sound.format, _b, _done * sound.channels * 2, _n, VoicefxFormat.S16, __stretched);
                __place = min(__place + _n * _go, sound.frames);
            }
            else
            {
                // the end: what is still in the chain, and its echoes
                if (__left < 0) __left = ceil((voicefx_chain_get_tail(chain) + voicefx_chain_get_delay(chain) / 1000) * sound.rate);
                _n = min(_n, __left, 4096);
                if (_n <= 0) break;
                if (__silence < 0) __silence = buffer_create(4096 * 16, buffer_fixed, 1);
                buffer_set_used_size(__silence, buffer_get_size(__silence));
                _code = __voicefx_process(chain, __silence, 0, _n, VoicefxFormat.S16, _b, _done * sound.channels * 2, _n, VoicefxFormat.S16, __stretched);
                __left -= _n;
            }
            if (_code < 0) break;
            _done += _n;
        }
        return _done;
    };
    /// How many frames were heard
    /// @ignore
    static __clock = function(_passed)
    {
        var _moved = _passed * sound.rate;
        __heard = min(__rendered, __heard + _moved);
        // The sound device has a clock of its own, and it can stumble: the game's time alone would go wrong little by little, and
        // the queue with it. GameMaker tells where it is inside the piece that plays, but not which one that is. It can only have
        // gone on, about as far as the time that passed
        if (!audio_is_playing(__playing_sound)) return;
        var _in = audio_sound_get_track_position(__playing_sound) * sound.rate;
        if (is_nan(_in) || _in <= 0) return; // browsers always say 0
        var _found = -1;
        if (_in == __in) _found = __at; // it stands still
        else
        {
            var _aim = __at + _moved, _least = __at - 64 - __lost, _most = _aim + 0.045 * sound.rate + __lost;
            for (var _i = array_length(__pieces) - 1; _i >= 0; _i--)
            {
                var _piece = __pieces[_i], _now = _piece.start + _in;
                if (_now < _least || _now > _most || _now > _piece.finish + 64) continue;
                if (_found < 0 || abs(_now - _aim) < abs(_found - _aim)) _found = _now;
            }
            if (_found >= 0) __lost = 0;
        }
        __in = _in;
        if (_found < 0)
        {
            // looks further around with every frame until it finds it again
            __at += _moved;
            __lost = min(__lost + _moved * 0.25, 0.5 * sound.rate);
            return;
        }
        __at = _found;
        // it goes on in steps of some ms: a little towards it each time
        __heard = clamp(__heard + (_found - __heard) * 0.1, 0, __rendered);
    };

    /// @ignore
    static __fill = function(_seconds)
    {
        // Below so many seconds it is filled up, by a whole piece more: no crumbs, and never less than asked for
        if (__queue >= 0 && __rendered - __heard >= _seconds * sound.rate) return;
        if (__finished()) return;
        _seconds += min(__piece, _seconds / 2);
        if (__queue < 0)
        {
            __queue = __voicefx_queue_create(sound.rate, sound.channels);
            __filled = current_time;
            __heard = __rendered;
            __at = __rendered;
            __in = -1;
            __lost = 0;
            __again = -1;
        }
        var _want = floor(_seconds * sound.rate - (__rendered - __heard)), _bytes = sound.channels * 2;
        if (_want <= 0) return;
        var _b = buffer_create(_want * _bytes, buffer_fixed, 4);
        buffer_set_used_size(_b, _want * _bytes);
        var _n = __render(_b, _want);
        if (_n <= 0)
        {
            buffer_delete(_b);
            return;
        }
        audio_queue_sound(__queue, _b, 0, _n * _bytes);
        __rendered += _n;
        array_push(__pieces, { buffer: _b, start: __rendered - _n, finish: __rendered });
    };

    /// @ignore
    static __start = function(_web)
    {
        // Browsers decode what was queued a moment later, and refuse to play a queue that is still empty
        if (_web && current_time - __filled < 60) return;
        if (array_length(__pieces) == 0) return;
        __playing_sound = emitter == undefined ? audio_play_sound(__queue, priority, false) : audio_play_sound_on(emitter, __queue, false, priority);
        if (_web) __playing_sound = __queue; // the id that audio_play_sound returns for a queue means nothing there
        if (_web && !audio_is_playing(__playing_sound))
        {
            __playing_sound = -1;
            __filled = current_time;
        }
    };

    /// The sound ended although there should be more: it ran empty just before the last pieces came, and they were never played.
    /// They go into a new queue
    /// @ignore
    static __queue_again = function()
    {
        if (__rendered - __heard < 0.03 * sound.rate) return false;
        var _first = -1;
        for (var _i = array_length(__pieces) - 1; _i >= 0 && _first < 0; _i--) if (__pieces[_i].start <= __heard) _first = _i;
        // once for each place: without a sound device it would go on for ever
        if (_first < 0 || __pieces[_first].start <= __again) return false;
        __again = __pieces[_first].start;
        audio_stop_sound(__playing_sound);
        __voicefx_queue_free(__queue);
        __playing_sound = -1;
        __queue = __voicefx_queue_create(sound.rate, sound.channels);
        __filled = current_time;
        for (var _i = _first; _i < array_length(__pieces); _i++)
        {
            var _one = __pieces[_i];
            audio_queue_sound(__queue, _one.buffer, 0, (_one.finish - _one.start) * sound.channels * 2);
        }
        __heard = __again;
        __at = __again;
        __in = -1;
        __lost = 0;
        return true;
    };

    /// @ignore
    static __close_sound = function()
    {
        if (__playing_sound >= 0) audio_stop_sound(__playing_sound);
        if (__queue >= 0) __voicefx_queue_free(__queue);
        for (var _i = 0; _i < array_length(__pieces); _i++) __voicefx_throw_away(__pieces[_i].buffer);
        __playing_sound = -1;
        __queue = -1;
        __pieces = [];
    };

    /// @ignore
    static __close = function()
    {
        __close_sound();
        waiting = 0;
        __heard = __rendered;
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// Inside
// ---------------------------------------------------------------------------------------------------------------------

/// @ignore
function __voicefx_players()
{
    static _all = [];
    return _all;
}

/// Buffers that a sound has played wait here for a second (see __voicefx_every_frame)
/// @ignore
function __voicefx_throw_away(_buffer)
{
    array_push(__voicefx_bin(), { buffer: _buffer, since: current_time, tries: 0 });
    __voicefx_wake();
}

/// Buffers that a sound has played. GameMaker can still hold one for a moment after the sound was stopped, and deleting it then is
/// an error: they wait here for a second
/// @ignore
function __voicefx_bin()
{
    static _bin = [];
    return _bin;
}

/// Starts the time source that keeps players going and empties the bin. It ends when there is nothing left to do
/// @ignore
function __voicefx_wake()
{
    static _inside = { source: -1 };
    if (_inside.source != -1) return _inside;
    _inside.source = time_source_create(time_source_global, 1, time_source_units_frames, __voicefx_every_frame, [], -1);
    time_source_start(_inside.source);
    return _inside;
}

/// @ignore
function __voicefx_every_frame()
{
    var _all = __voicefx_players();
    var _passed = delta_time / 1000000;
    for (var _i = array_length(_all) - 1; _i >= 0; _i--) if (_i < array_length(_all)) _all[_i].update(_passed);

    var _bin = __voicefx_bin();
    while (array_length(_bin) > 0 && current_time - _bin[0].since > 1000)
    {
        var _old = _bin[0];
        array_delete(_bin, 0, 1);
        try
        {
            buffer_delete(_old.buffer);
        }
        catch (_e)
        {
            // still in use: again in a second, for a minute
            _old.since = current_time;
            _old.tries++;
            if (_old.tries < 60) array_push(_bin, _old);
            break;
        }
    }
    if (array_length(_all) == 0 && array_length(_bin) == 0)
    {
        var _inside = __voicefx_wake();
        time_source_destroy(_inside.source);
        _inside.source = -1;
    }
}

/// Makes or frees a play queue. In browsers GameMaker counts its queues wrong when one is freed before a later one, and then two
/// sounds can get the same queue: there the last one is always freed first, and the others wait for it
/// @ignore
function __voicefx_queue_create(_rate, _channels)
{
    var _queue = audio_create_play_queue(buffer_s16, _rate, _channels == 2 ? audio_stereo : audio_mono);
    if (os_browser != browser_not_a_browser && _queue >= 0) array_push(__voicefx_web_queues(), { queue: _queue, used: true });
    return _queue;
}

/// @ignore
function __voicefx_queue_free(_queue)
{
    if (os_browser == browser_not_a_browser)
    {
        audio_free_play_queue(_queue);
        return;
    }
    var _all = __voicefx_web_queues();
    for (var _i = 0; _i < array_length(_all); _i++) if (_all[_i].queue == _queue) _all[_i].used = false;
    while (array_length(_all) > 0 && !array_last(_all).used)
    {
        var _last = array_pop(_all);
        audio_free_play_queue(_last.queue);
    }
}

/// @ignore
function __voicefx_web_queues()
{
    static _all = [];
    return _all;
}
