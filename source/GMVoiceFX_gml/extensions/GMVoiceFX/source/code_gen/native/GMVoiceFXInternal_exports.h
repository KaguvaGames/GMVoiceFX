// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMVoiceFX_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMVoiceFX_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__voicefx_get_version();
GMEXPORT double __EXT_NATIVE__voicefx_is_ready();
GMEXPORT double __EXT_NATIVE__voicefx_last_error_code();
GMEXPORT char* __EXT_NATIVE__voicefx_last_error();
GMEXPORT double __EXT_NATIVE__voicefx_get_chain_count();
GMEXPORT double __EXT_NATIVE__voicefx_shutdown();
GMEXPORT double __EXT_NATIVE__voicefx_chain_create(double rate, double channels);
GMEXPORT double __EXT_NATIVE__voicefx_chain_exists(double chain);
GMEXPORT double __EXT_NATIVE__voicefx_chain_destroy(double chain);
GMEXPORT double __EXT_NATIVE__voicefx_chain_copy(double chain);
GMEXPORT double __EXT_NATIVE__voicefx_chain_clear(double chain);
GMEXPORT double __EXT_NATIVE__voicefx_chain_reset(double chain);
GMEXPORT double __EXT_NATIVE__voicefx_chain_set_voice(double chain, double voice);
GMEXPORT double __EXT_NATIVE__voicefx_chain_set_setting(double chain, double setting, double value);
GMEXPORT double __EXT_NATIVE__voicefx_chain_get_setting(double chain, double setting);
GMEXPORT double __EXT_NATIVE__voicefx_chain_get_delay(double chain);
GMEXPORT double __EXT_NATIVE__voicefx_chain_get_tail(double chain);
GMEXPORT double __EXT_NATIVE__voicefx_chain_get_state(double chain, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__voicefx_chain_get_effects(double chain, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__voicefx_effect_remove(double chain, double effect);
GMEXPORT double __EXT_NATIVE__voicefx_effect_enable(double chain, double effect, double on);
GMEXPORT double __EXT_NATIVE__voicefx_effect_is_enabled(double chain, double effect);
GMEXPORT double __EXT_NATIVE__voicefx_effect_get_type(double chain, double effect);
GMEXPORT double __EXT_NATIVE__voicefx_effect_get(double chain, double effect, double param);
GMEXPORT double __EXT_NATIVE__voicefx_effect_get_delay(double chain, double effect);
GMEXPORT double __EXT_NATIVE__voicefx_effect_get_meter(double chain, double effect);
GMEXPORT double __EXT_NATIVE__voicefx_voice_count();
GMEXPORT char* __EXT_NATIVE__voicefx_voice_name(double voice);
GMEXPORT double __EXT_NATIVE__voicefx_effect_count();
GMEXPORT char* __EXT_NATIVE__voicefx_effect_name(double type);
GMEXPORT double __EXT_NATIVE__voicefx_effect_params(double type, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__voicefx_param_info(double type, double param, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____voicefx_effect_add(double chain, double type, double index, double enabled);
GMEXPORT double __EXT_NATIVE____voicefx_effect_set(double chain, double effect, double param, double value, double ramp);
GMEXPORT double __EXT_NATIVE____voicefx_process(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____voicefx_job_now(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____voicefx_job_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____voicefx_job_cancel(double job);
GMEXPORT double __EXT_NATIVE____voicefx_job_progress(double job);
GMEXPORT double __EXT_NATIVE____voicefx_job_size(double job);
GMEXPORT double __EXT_NATIVE____voicefx_job_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____voicefx_measure(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____voicefx_convert(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____voicefx_web_sound(double begin, double first);
GMEXPORT double __EXT_NATIVE____voicefx_converted_frames(double frames, double rate, double destination_rate);
GMEXPORT double __EXT_NATIVE____voicefx_wav_info(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);

