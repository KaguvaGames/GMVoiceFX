// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum VoicefxError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BufferTooSmall = -4,
    InvalidData = -5,
    Cancelled = -6,
    NotReady = -7
}

enum VoicefxFormat
{
    U8 = 1,
    S16 = 4,
    S32 = 6,
    F32 = 8,
    F64 = 9,
    S24 = 124
}

enum VoicefxEffect
{
    Pitch = 1,
    PitchHq = 2,
    Gate = 3,
    Denoise = 4,
    Eq = 5,
    Compressor = 6,
    Leveller = 7,
    Distortion = 8,
    Crusher = 9,
    Ring = 10,
    Vocoder = 11,
    Chorus = 12,
    Tremolo = 13,
    Echo = 14,
    Reverb = 15,
    Gain = 16
}

enum VoicefxParam
{
    Mix = 0,
    Pitch = 1,
    Formant = 2,
    Melody = 3,
    Note = 4,
    Threshold = 5,
    Range = 6,
    Attack = 7,
    Hold = 8,
    Release = 9,
    LowCut = 10,
    HighCut = 11,
    Low = 12,
    Peak = 13,
    PeakHz = 14,
    PeakWidth = 15,
    High = 16,
    Ratio = 17,
    Gain = 18,
    Target = 19,
    MostGain = 20,
    Seconds = 21,
    Drive = 22,
    Hardness = 23,
    Bias = 24,
    Bits = 25,
    Rate = 26,
    Hz = 27,
    Noise = 28,
    Speed = 29,
    Depth = 30,
    Delay = 31,
    Feedback = 32,
    Voices = 33,
    Size = 34,
    Width = 35
}

enum VoicefxSetting
{
    InputGain = 0,
    OutputGain = 1,
    Ceiling = 2,
    LimiterRelease = 3,
    Ramp = 4
}

enum VoicefxVoice
{
    None = 0,
    Clean = 1,
    Deep = 2,
    High = 3,
    Giant = 4,
    Monster = 5,
    Demon = 6,
    Chipmunk = 7,
    Robot = 8,
    Cyborg = 9,
    Alien = 10,
    Ghost = 11,
    Whisper = 12,
    Radio = 13,
    Telephone = 14,
    Megaphone = 15,
    OldRadio = 16,
    Helmet = 17,
    Underwater = 18,
    Cave = 19,
    Hall = 20,
    Dream = 21
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.VoicefxState}
 */
function VoicefxState() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1820180160;

    self.in_peak = undefined;
    self.in_level = undefined;
    self.out_peak = undefined;
    self.out_level = undefined;
    self.reduction = undefined;
    self.delay = undefined;

}

/**
 * @returns {Struct.VoicefxMeasure}
 */
function VoicefxMeasure() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3087333757;

    self.seconds = undefined;
    self.peak = undefined;
    self.level = undefined;
    self.loudness = undefined;
    self.note = undefined;
    self.voiced = undefined;
    self.clipped = undefined;

}

/**
 * @returns {Struct.VoicefxWav}
 */
function VoicefxWav() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2404394375;

    self.format = undefined;
    self.channels = undefined;
    self.rate = undefined;
    self.frames = undefined;
    self.offset = undefined;

}

/**
 * @returns {Struct.VoicefxParamInfo}
 */
function VoicefxParamInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3815809696;

    self.param = undefined;
    self.name = undefined;
    self.unit = undefined;
    self.lowest = undefined;
    self.highest = undefined;
    self.normal = undefined;
    self.logarithmic = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __VoicefxState_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.VoicefxState} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __VoicefxState_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: in_peak, type: Float64
        if (!is_numeric(self.in_peak)) show_error($"{_where} :: self.in_peak expected number", true);
        buffer_write(_buffer, buffer_f64, self.in_peak);

        // field: in_level, type: Float64
        if (!is_numeric(self.in_level)) show_error($"{_where} :: self.in_level expected number", true);
        buffer_write(_buffer, buffer_f64, self.in_level);

        // field: out_peak, type: Float64
        if (!is_numeric(self.out_peak)) show_error($"{_where} :: self.out_peak expected number", true);
        buffer_write(_buffer, buffer_f64, self.out_peak);

        // field: out_level, type: Float64
        if (!is_numeric(self.out_level)) show_error($"{_where} :: self.out_level expected number", true);
        buffer_write(_buffer, buffer_f64, self.out_level);

        // field: reduction, type: Float64
        if (!is_numeric(self.reduction)) show_error($"{_where} :: self.reduction expected number", true);
        buffer_write(_buffer, buffer_f64, self.reduction);

        // field: delay, type: Float64
        if (!is_numeric(self.delay)) show_error($"{_where} :: self.delay expected number", true);
        buffer_write(_buffer, buffer_f64, self.delay);

    }
}

/**
 * @func __VoicefxState_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.VoicefxState}
 * @ignore
 */
function __VoicefxState_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new VoicefxState();
    with (_inst)
    {
        // field: in_peak, type: Float64
        self.in_peak = buffer_read(_buffer, buffer_f64);

        // field: in_level, type: Float64
        self.in_level = buffer_read(_buffer, buffer_f64);

        // field: out_peak, type: Float64
        self.out_peak = buffer_read(_buffer, buffer_f64);

        // field: out_level, type: Float64
        self.out_level = buffer_read(_buffer, buffer_f64);

        // field: reduction, type: Float64
        self.reduction = buffer_read(_buffer, buffer_f64);

        // field: delay, type: Float64
        self.delay = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __VoicefxMeasure_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.VoicefxMeasure} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __VoicefxMeasure_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: seconds, type: Float64
        if (!is_numeric(self.seconds)) show_error($"{_where} :: self.seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds);

        // field: peak, type: Float64
        if (!is_numeric(self.peak)) show_error($"{_where} :: self.peak expected number", true);
        buffer_write(_buffer, buffer_f64, self.peak);

        // field: level, type: Float64
        if (!is_numeric(self.level)) show_error($"{_where} :: self.level expected number", true);
        buffer_write(_buffer, buffer_f64, self.level);

        // field: loudness, type: Float64
        if (!is_numeric(self.loudness)) show_error($"{_where} :: self.loudness expected number", true);
        buffer_write(_buffer, buffer_f64, self.loudness);

        // field: note, type: Float64
        if (!is_numeric(self.note)) show_error($"{_where} :: self.note expected number", true);
        buffer_write(_buffer, buffer_f64, self.note);

        // field: voiced, type: Float64
        if (!is_numeric(self.voiced)) show_error($"{_where} :: self.voiced expected number", true);
        buffer_write(_buffer, buffer_f64, self.voiced);

        // field: clipped, type: Float64
        if (!is_numeric(self.clipped)) show_error($"{_where} :: self.clipped expected number", true);
        buffer_write(_buffer, buffer_f64, self.clipped);

    }
}

/**
 * @func __VoicefxMeasure_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.VoicefxMeasure}
 * @ignore
 */
function __VoicefxMeasure_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new VoicefxMeasure();
    with (_inst)
    {
        // field: seconds, type: Float64
        self.seconds = buffer_read(_buffer, buffer_f64);

        // field: peak, type: Float64
        self.peak = buffer_read(_buffer, buffer_f64);

        // field: level, type: Float64
        self.level = buffer_read(_buffer, buffer_f64);

        // field: loudness, type: Float64
        self.loudness = buffer_read(_buffer, buffer_f64);

        // field: note, type: Float64
        self.note = buffer_read(_buffer, buffer_f64);

        // field: voiced, type: Float64
        self.voiced = buffer_read(_buffer, buffer_f64);

        // field: clipped, type: Float64
        self.clipped = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __VoicefxWav_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.VoicefxWav} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __VoicefxWav_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: format, type: Float64
        if (!is_numeric(self.format)) show_error($"{_where} :: self.format expected number", true);
        buffer_write(_buffer, buffer_f64, self.format);

        // field: channels, type: Float64
        if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
        buffer_write(_buffer, buffer_f64, self.channels);

        // field: rate, type: Float64
        if (!is_numeric(self.rate)) show_error($"{_where} :: self.rate expected number", true);
        buffer_write(_buffer, buffer_f64, self.rate);

        // field: frames, type: Float64
        if (!is_numeric(self.frames)) show_error($"{_where} :: self.frames expected number", true);
        buffer_write(_buffer, buffer_f64, self.frames);

        // field: offset, type: Float64
        if (!is_numeric(self.offset)) show_error($"{_where} :: self.offset expected number", true);
        buffer_write(_buffer, buffer_f64, self.offset);

    }
}

/**
 * @func __VoicefxWav_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.VoicefxWav}
 * @ignore
 */
function __VoicefxWav_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new VoicefxWav();
    with (_inst)
    {
        // field: format, type: Float64
        self.format = buffer_read(_buffer, buffer_f64);

        // field: channels, type: Float64
        self.channels = buffer_read(_buffer, buffer_f64);

        // field: rate, type: Float64
        self.rate = buffer_read(_buffer, buffer_f64);

        // field: frames, type: Float64
        self.frames = buffer_read(_buffer, buffer_f64);

        // field: offset, type: Float64
        self.offset = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __VoicefxParamInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.VoicefxParamInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __VoicefxParamInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: param, type: Float64
        if (!is_numeric(self.param)) show_error($"{_where} :: self.param expected number", true);
        buffer_write(_buffer, buffer_f64, self.param);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: unit, type: String
        if (!is_string(self.unit)) show_error($"{_where} :: self.unit expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.unit));
        buffer_write(_buffer, buffer_string, self.unit);

        // field: lowest, type: Float64
        if (!is_numeric(self.lowest)) show_error($"{_where} :: self.lowest expected number", true);
        buffer_write(_buffer, buffer_f64, self.lowest);

        // field: highest, type: Float64
        if (!is_numeric(self.highest)) show_error($"{_where} :: self.highest expected number", true);
        buffer_write(_buffer, buffer_f64, self.highest);

        // field: normal, type: Float64
        if (!is_numeric(self.normal)) show_error($"{_where} :: self.normal expected number", true);
        buffer_write(_buffer, buffer_f64, self.normal);

        // field: logarithmic, type: Bool
        if (!is_bool(self.logarithmic)) show_error($"{_where} :: self.logarithmic expected bool", true);
        buffer_write(_buffer, buffer_bool, self.logarithmic);

    }
}

/**
 * @func __VoicefxParamInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.VoicefxParamInfo}
 * @ignore
 */
function __VoicefxParamInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new VoicefxParamInfo();
    with (_inst)
    {
        // field: param, type: Float64
        self.param = buffer_read(_buffer, buffer_f64);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: unit, type: String
        buffer_read(_buffer, buffer_u32);
        self.unit = buffer_read(_buffer, buffer_string);

        // field: lowest, type: Float64
        self.lowest = buffer_read(_buffer, buffer_f64);

        // field: highest, type: Float64
        self.highest = buffer_read(_buffer, buffer_f64);

        // field: normal, type: Float64
        self.normal = buffer_read(_buffer, buffer_f64);

        // field: logarithmic, type: Bool
        self.logarithmic = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function voicefx_get_version (no wrapper is required)


// Skipping function voicefx_is_ready (no wrapper is required)


// Skipping function voicefx_last_error_code (no wrapper is required)


// Skipping function voicefx_last_error (no wrapper is required)


// Skipping function voicefx_get_chain_count (no wrapper is required)


// Skipping function voicefx_shutdown (no wrapper is required)


// Skipping function voicefx_chain_create (no wrapper is required)


// Skipping function voicefx_chain_exists (no wrapper is required)


// Skipping function voicefx_chain_destroy (no wrapper is required)


// Skipping function voicefx_chain_copy (no wrapper is required)


// Skipping function voicefx_chain_clear (no wrapper is required)


// Skipping function voicefx_chain_reset (no wrapper is required)


// Skipping function voicefx_chain_set_voice (no wrapper is required)


// Skipping function voicefx_chain_set_setting (no wrapper is required)


// Skipping function voicefx_chain_get_setting (no wrapper is required)


// Skipping function voicefx_chain_get_delay (no wrapper is required)


// Skipping function voicefx_chain_get_tail (no wrapper is required)


/**
 * @param {Real} _chain
 * @returns {Struct.VoicefxState}
 */
function voicefx_chain_get_state(_chain)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voicefx_chain_get_state(_chain, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoicefxState_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _chain
 * @returns {Array[Real]}
 */
function voicefx_chain_get_effects(_chain)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voicefx_chain_get_effects(_chain, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = buffer_read(__ret_buffer__, buffer_f64);
    }
    return __result__;
}

// Skipping function voicefx_effect_remove (no wrapper is required)


// Skipping function voicefx_effect_enable (no wrapper is required)


// Skipping function voicefx_effect_is_enabled (no wrapper is required)


// Skipping function voicefx_effect_get_type (no wrapper is required)


// Skipping function voicefx_effect_get (no wrapper is required)


// Skipping function voicefx_effect_get_delay (no wrapper is required)


// Skipping function voicefx_effect_get_meter (no wrapper is required)


// Skipping function voicefx_voice_count (no wrapper is required)


// Skipping function voicefx_voice_name (no wrapper is required)


// Skipping function voicefx_effect_count (no wrapper is required)


// Skipping function voicefx_effect_name (no wrapper is required)


/**
 * @param {Real} _type
 * @returns {Array[Real]}
 */
function voicefx_effect_params(_type)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voicefx_effect_params(_type, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = buffer_read(__ret_buffer__, buffer_f64);
    }
    return __result__;
}

/**
 * @param {Real} _type
 * @param {Real} _param
 * @returns {Struct.VoicefxParamInfo}
 */
function voicefx_param_info(_type, _param)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voicefx_param_info(_type, _param, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoicefxParamInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function __voicefx_effect_add (no wrapper is required)


// Skipping function __voicefx_effect_set (no wrapper is required)


/**
 * @param {Real} _chain
 * @param {Id.Buffer} _source
 * @param {Real} _source_offset
 * @param {Real} _source_frames
 * @param {Real} _source_format
 * @param {Id.Buffer} _destination
 * @param {Real} _destination_offset
 * @param {Real} _destination_frames
 * @param {Real} _destination_format
 * @param {Bool} _stretched
 * @returns {Real}
 */
function __voicefx_process(_chain, _source, _source_offset, _source_frames, _source_format, _destination, _destination_offset, _destination_frames, _destination_format, _stretched)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _chain, type: Float64
    if (!is_numeric(_chain)) show_error($"{_GMFUNCTION_} :: _chain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _chain);

    // param: _source, type: Buffer
    if (!buffer_exists(_source)) show_error($"{_GMFUNCTION_} :: _source expected Id.Buffer", true);

    // param: _source_offset, type: Float64
    if (!is_numeric(_source_offset)) show_error($"{_GMFUNCTION_} :: _source_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _source_offset);

    // param: _source_frames, type: Float64
    if (!is_numeric(_source_frames)) show_error($"{_GMFUNCTION_} :: _source_frames expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _source_frames);

    // param: _source_format, type: Float64
    if (!is_numeric(_source_format)) show_error($"{_GMFUNCTION_} :: _source_format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _source_format);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _destination_offset, type: Float64
    if (!is_numeric(_destination_offset)) show_error($"{_GMFUNCTION_} :: _destination_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_offset);

    // param: _destination_frames, type: Float64
    if (!is_numeric(_destination_frames)) show_error($"{_GMFUNCTION_} :: _destination_frames expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_frames);

    // param: _destination_format, type: Float64
    if (!is_numeric(_destination_format)) show_error($"{_GMFUNCTION_} :: _destination_format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_format);

    // param: _stretched, type: Bool
    if (!is_bool(_stretched)) show_error($"{_GMFUNCTION_} :: _stretched expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _stretched);

    __GMVoiceFX_queue_buffer(buffer_get_address(_source), buffer_get_size(_source));
    __GMVoiceFX_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____voicefx_process(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _chain
 * @param {Real} _rate
 * @param {Real} _channels
 * @param {Id.Buffer} _source
 * @param {Real} _offset
 * @param {Real} _frames
 * @param {Real} _format
 * @param {Real} _speed
 * @param {Real} _tail
 * @param {Real} _result_format
 * @returns {Real}
 */
function __voicefx_job_now(_chain, _rate, _channels, _source, _offset, _frames, _format, _speed, _tail, _result_format)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _chain, type: Float64
    if (!is_numeric(_chain)) show_error($"{_GMFUNCTION_} :: _chain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _chain);

    // param: _rate, type: Float64
    if (!is_numeric(_rate)) show_error($"{_GMFUNCTION_} :: _rate expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rate);

    // param: _channels, type: Float64
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _channels);

    // param: _source, type: Buffer
    if (!buffer_exists(_source)) show_error($"{_GMFUNCTION_} :: _source expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _frames, type: Float64
    if (!is_numeric(_frames)) show_error($"{_GMFUNCTION_} :: _frames expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _frames);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _speed, type: Float64
    if (!is_numeric(_speed)) show_error($"{_GMFUNCTION_} :: _speed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _speed);

    // param: _tail, type: Float64
    if (!is_numeric(_tail)) show_error($"{_GMFUNCTION_} :: _tail expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _tail);

    // param: _result_format, type: Float64
    if (!is_numeric(_result_format)) show_error($"{_GMFUNCTION_} :: _result_format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _result_format);

    __GMVoiceFX_queue_buffer(buffer_get_address(_source), buffer_get_size(_source));
    var __return_value__ = ____voicefx_job_now(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _chain
 * @param {Real} _rate
 * @param {Real} _channels
 * @param {Id.Buffer} _source
 * @param {Real} _offset
 * @param {Real} _frames
 * @param {Real} _format
 * @param {Real} _speed
 * @param {Real} _tail
 * @param {Real} _result_format
 * @param {Function} _callback
 * @returns {Real}
 */
function __voicefx_job_start(_chain, _rate, _channels, _source, _offset, _frames, _format, _speed, _tail, _result_format, _callback)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMVoiceFX_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _chain, type: Float64
    if (!is_numeric(_chain)) show_error($"{_GMFUNCTION_} :: _chain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _chain);

    // param: _rate, type: Float64
    if (!is_numeric(_rate)) show_error($"{_GMFUNCTION_} :: _rate expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rate);

    // param: _channels, type: Float64
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _channels);

    // param: _source, type: Buffer
    if (!buffer_exists(_source)) show_error($"{_GMFUNCTION_} :: _source expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _frames, type: Float64
    if (!is_numeric(_frames)) show_error($"{_GMFUNCTION_} :: _frames expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _frames);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _speed, type: Float64
    if (!is_numeric(_speed)) show_error($"{_GMFUNCTION_} :: _speed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _speed);

    // param: _tail, type: Float64
    if (!is_numeric(_tail)) show_error($"{_GMFUNCTION_} :: _tail expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _tail);

    // param: _result_format, type: Float64
    if (!is_numeric(_result_format)) show_error($"{_GMFUNCTION_} :: _result_format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _result_format);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    __GMVoiceFX_queue_buffer(buffer_get_address(_source), buffer_get_size(_source));
    var __return_value__ = ____voicefx_job_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __voicefx_job_cancel (no wrapper is required)


// Skipping function __voicefx_job_progress (no wrapper is required)


// Skipping function __voicefx_job_size (no wrapper is required)


/**
 * @param {Real} _job
 * @param {Id.Buffer} _destination
 * @param {Real} _offset
 * @returns {Real}
 */
function __voicefx_job_read(_job, _destination, _offset)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _job, type: Float64
    if (!is_numeric(_job)) show_error($"{_GMFUNCTION_} :: _job expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _job);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMVoiceFX_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____voicefx_job_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _source
 * @param {Real} _offset
 * @param {Real} _frames
 * @param {Real} _format
 * @param {Real} _channels
 * @param {Real} _rate
 * @returns {Struct.VoicefxMeasure}
 */
function __voicefx_measure(_source, _offset, _frames, _format, _channels, _rate)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Buffer
    if (!buffer_exists(_source)) show_error($"{_GMFUNCTION_} :: _source expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _frames, type: Float64
    if (!is_numeric(_frames)) show_error($"{_GMFUNCTION_} :: _frames expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _frames);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _channels, type: Float64
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _channels);

    // param: _rate, type: Float64
    if (!is_numeric(_rate)) show_error($"{_GMFUNCTION_} :: _rate expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rate);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    __GMVoiceFX_queue_buffer(buffer_get_address(_source), buffer_get_size(_source));
    var __return_value__ = ____voicefx_measure(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoicefxMeasure_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Id.Buffer} _source
 * @param {Real} _offset
 * @param {Real} _frames
 * @param {Real} _format
 * @param {Real} _channels
 * @param {Real} _rate
 * @param {Id.Buffer} _destination
 * @param {Real} _destination_offset
 * @param {Real} _destination_format
 * @param {Real} _destination_channels
 * @param {Real} _destination_rate
 * @returns {Real}
 */
function __voicefx_convert(_source, _offset, _frames, _format, _channels, _rate, _destination, _destination_offset, _destination_format, _destination_channels, _destination_rate)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Buffer
    if (!buffer_exists(_source)) show_error($"{_GMFUNCTION_} :: _source expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _frames, type: Float64
    if (!is_numeric(_frames)) show_error($"{_GMFUNCTION_} :: _frames expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _frames);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _channels, type: Float64
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _channels);

    // param: _rate, type: Float64
    if (!is_numeric(_rate)) show_error($"{_GMFUNCTION_} :: _rate expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rate);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _destination_offset, type: Float64
    if (!is_numeric(_destination_offset)) show_error($"{_GMFUNCTION_} :: _destination_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_offset);

    // param: _destination_format, type: Float64
    if (!is_numeric(_destination_format)) show_error($"{_GMFUNCTION_} :: _destination_format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_format);

    // param: _destination_channels, type: Float64
    if (!is_numeric(_destination_channels)) show_error($"{_GMFUNCTION_} :: _destination_channels expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_channels);

    // param: _destination_rate, type: Float64
    if (!is_numeric(_destination_rate)) show_error($"{_GMFUNCTION_} :: _destination_rate expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_rate);

    __GMVoiceFX_queue_buffer(buffer_get_address(_source), buffer_get_size(_source));
    __GMVoiceFX_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____voicefx_convert(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __voicefx_web_sound (no wrapper is required)


// Skipping function __voicefx_converted_frames (no wrapper is required)


/**
 * @param {Id.Buffer} _source
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Struct.VoicefxWav}
 */
function __voicefx_wav_info(_source, _offset, _size)
{
    var __available__ = __GMVoiceFX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: Buffer
    if (!buffer_exists(_source)) show_error($"{_GMFUNCTION_} :: _source expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    __GMVoiceFX_queue_buffer(buffer_get_address(_source), buffer_get_size(_source));
    var __return_value__ = ____voicefx_wav_info(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoicefxWav_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/// @ignore
function __GMVoiceFX_get_decoders()
{
    static __decoders__ = [
        __VoicefxState_decode,
        __VoicefxMeasure_decode,
        __VoicefxWav_decode,
        __VoicefxParamInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMVoiceFX_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMVoiceFX_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMVoiceFX_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMVoiceFX_is_available()
{
    static __available__ = extension_exists("GMVoiceFX");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export VoicefxError, VoicefxFormat, VoicefxEffect, VoicefxParam, VoicefxSetting, VoicefxVoice, VoicefxState, VoicefxMeasure, VoicefxWav, VoicefxParamInfo, voicefx_chain_get_state, voicefx_chain_get_effects, voicefx_effect_params, voicefx_param_info, __voicefx_process, __voicefx_job_now, __voicefx_job_start, __voicefx_job_read, __voicefx_measure, __voicefx_convert, __voicefx_wav_info
