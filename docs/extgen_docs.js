/**
 * @function_partial voicefx_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voicefx_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial voicefx_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voicefx_get_chain_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_shutdown
 * @function_end
 */

/**
 * @function_partial voicefx_chain_create
 * @param {Real} rate
 * @param {Real} channels
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_exists
 * @param {Real} chain
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_destroy
 * @param {Real} chain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_copy
 * @param {Real} chain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_clear
 * @param {Real} chain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_reset
 * @param {Real} chain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_set_voice
 * @param {Real} chain
 * @param {Real} voice
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_set_setting
 * @param {Real} chain
 * @param {Real} setting
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_get_setting
 * @param {Real} chain
 * @param {Real} setting
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_get_delay
 * @param {Real} chain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_get_tail
 * @param {Real} chain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_get_state
 * @param {Real} chain
 * @returns {Struct.VoicefxState}
 * @function_end
 */

/**
 * @function_partial voicefx_chain_get_effects
 * @param {Real} chain
 * @returns {Array[Real]}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_remove
 * @param {Real} chain
 * @param {Real} effect
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_enable
 * @param {Real} chain
 * @param {Real} effect
 * @param {Bool} on
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_is_enabled
 * @param {Real} chain
 * @param {Real} effect
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_get_type
 * @param {Real} chain
 * @param {Real} effect
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_get
 * @param {Real} chain
 * @param {Real} effect
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_get_delay
 * @param {Real} chain
 * @param {Real} effect
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_get_meter
 * @param {Real} chain
 * @param {Real} effect
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_voice_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_voice_name
 * @param {Real} voice
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_name
 * @param {Real} type
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voicefx_effect_params
 * @param {Real} type
 * @returns {Array[Real]}
 * @function_end
 */

/**
 * @function_partial voicefx_param_info
 * @param {Real} type
 * @param {Real} param
 * @returns {Struct.VoicefxParamInfo}
 * @function_end
 */

/**
 * @function_partial __voicefx_effect_add
 * @param {Real} chain
 * @param {Real} type
 * @param {Real} index
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_effect_set
 * @param {Real} chain
 * @param {Real} effect
 * @param {Real} param
 * @param {Real} value
 * @param {Real} ramp
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_process
 * @param {Real} chain
 * @param {Buffer} source
 * @param {Real} source_offset
 * @param {Real} source_frames
 * @param {Real} source_format
 * @param {Buffer} destination
 * @param {Real} destination_offset
 * @param {Real} destination_frames
 * @param {Real} destination_format
 * @param {Bool} stretched
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_job_now
 * @param {Real} chain
 * @param {Real} rate
 * @param {Real} channels
 * @param {Buffer} source
 * @param {Real} offset
 * @param {Real} frames
 * @param {Real} format
 * @param {Real} speed
 * @param {Real} tail
 * @param {Real} result_format
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_job_start
 * @param {Real} chain
 * @param {Real} rate
 * @param {Real} channels
 * @param {Buffer} source
 * @param {Real} offset
 * @param {Real} frames
 * @param {Real} format
 * @param {Real} speed
 * @param {Real} tail
 * @param {Real} result_format
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_job_cancel
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_job_progress
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_job_size
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_job_read
 * @param {Real} job
 * @param {Buffer} destination
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_measure
 * @param {Buffer} source
 * @param {Real} offset
 * @param {Real} frames
 * @param {Real} format
 * @param {Real} channels
 * @param {Real} rate
 * @returns {Struct.VoicefxMeasure}
 * @function_end
 */

/**
 * @function_partial __voicefx_convert
 * @param {Buffer} source
 * @param {Real} offset
 * @param {Real} frames
 * @param {Real} format
 * @param {Real} channels
 * @param {Real} rate
 * @param {Buffer} destination
 * @param {Real} destination_offset
 * @param {Real} destination_format
 * @param {Real} destination_channels
 * @param {Real} destination_rate
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_web_sound
 * @param {Bool} begin
 * @param {Real} first
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_converted_frames
 * @param {Real} frames
 * @param {Real} rate
 * @param {Real} destination_rate
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __voicefx_wav_info
 * @param {Buffer} source
 * @param {Real} offset
 * @param {Real} size
 * @returns {Struct.VoicefxWav}
 * @function_end
 */

/**
 * @struct_partial VoicefxState
 * @member {Real} in_peak
 * @member {Real} in_level
 * @member {Real} out_peak
 * @member {Real} out_level
 * @member {Real} reduction
 * @member {Real} delay
 * @struct_end
 */

/**
 * @struct_partial VoicefxMeasure
 * @member {Real} seconds
 * @member {Real} peak
 * @member {Real} level
 * @member {Real} loudness
 * @member {Real} note
 * @member {Real} voiced
 * @member {Real} clipped
 * @struct_end
 */

/**
 * @struct_partial VoicefxWav
 * @member {Real} format
 * @member {Real} channels
 * @member {Real} rate
 * @member {Real} frames
 * @member {Real} offset
 * @struct_end
 */

/**
 * @struct_partial VoicefxParamInfo
 * @member {Real} param
 * @member {String} name
 * @member {String} unit
 * @member {Real} lowest
 * @member {Real} highest
 * @member {Real} normal
 * @member {Bool} logarithmic
 * @struct_end
 */

/**
 * @enum_partial VoicefxError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member BufferTooSmall
 * @member InvalidData
 * @member Cancelled
 * @member NotReady
 * @enum_end
 */

/**
 * @enum_partial VoicefxFormat
 * @member U8
 * @member S16
 * @member S32
 * @member F32
 * @member F64
 * @member S24
 * @enum_end
 */

/**
 * @enum_partial VoicefxEffect
 * @member Pitch
 * @member PitchHq
 * @member Gate
 * @member Denoise
 * @member Eq
 * @member Compressor
 * @member Leveller
 * @member Distortion
 * @member Crusher
 * @member Ring
 * @member Vocoder
 * @member Chorus
 * @member Tremolo
 * @member Echo
 * @member Reverb
 * @member Gain
 * @enum_end
 */

/**
 * @enum_partial VoicefxParam
 * @member Mix
 * @member Pitch
 * @member Formant
 * @member Melody
 * @member Note
 * @member Threshold
 * @member Range
 * @member Attack
 * @member Hold
 * @member Release
 * @member LowCut
 * @member HighCut
 * @member Low
 * @member Peak
 * @member PeakHz
 * @member PeakWidth
 * @member High
 * @member Ratio
 * @member Gain
 * @member Target
 * @member MostGain
 * @member Seconds
 * @member Drive
 * @member Hardness
 * @member Bias
 * @member Bits
 * @member Rate
 * @member Hz
 * @member Noise
 * @member Speed
 * @member Depth
 * @member Delay
 * @member Feedback
 * @member Voices
 * @member Size
 * @member Width
 * @enum_end
 */

/**
 * @enum_partial VoicefxSetting
 * @member InputGain
 * @member OutputGain
 * @member Ceiling
 * @member LimiterRelease
 * @member Ramp
 * @enum_end
 */

/**
 * @enum_partial VoicefxVoice
 * @member None
 * @member Clean
 * @member Deep
 * @member High
 * @member Giant
 * @member Monster
 * @member Demon
 * @member Chipmunk
 * @member Robot
 * @member Cyborg
 * @member Alien
 * @member Ghost
 * @member Whisper
 * @member Radio
 * @member Telephone
 * @member Megaphone
 * @member OldRadio
 * @member Helmet
 * @member Underwater
 * @member Cave
 * @member Hall
 * @member Dream
 * @enum_end
 */

