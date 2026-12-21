// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMVoiceFXInternal : NSObject
- (char*)__EXT_NATIVE__voicefx_get_version;
- (double)__EXT_NATIVE__voicefx_is_ready;
- (double)__EXT_NATIVE__voicefx_last_error_code;
- (char*)__EXT_NATIVE__voicefx_last_error;
- (double)__EXT_NATIVE__voicefx_get_chain_count;
- (double)__EXT_NATIVE__voicefx_shutdown;
- (double)__EXT_NATIVE__voicefx_chain_create:(double)rate arg1:(double)channels;
- (double)__EXT_NATIVE__voicefx_chain_exists:(double)chain;
- (double)__EXT_NATIVE__voicefx_chain_destroy:(double)chain;
- (double)__EXT_NATIVE__voicefx_chain_copy:(double)chain;
- (double)__EXT_NATIVE__voicefx_chain_clear:(double)chain;
- (double)__EXT_NATIVE__voicefx_chain_reset:(double)chain;
- (double)__EXT_NATIVE__voicefx_chain_set_voice:(double)chain arg1:(double)voice;
- (double)__EXT_NATIVE__voicefx_chain_set_setting:(double)chain arg1:(double)setting arg2:(double)value;
- (double)__EXT_NATIVE__voicefx_chain_get_setting:(double)chain arg1:(double)setting;
- (double)__EXT_NATIVE__voicefx_chain_get_delay:(double)chain;
- (double)__EXT_NATIVE__voicefx_chain_get_tail:(double)chain;
- (double)__EXT_NATIVE__voicefx_chain_get_state:(double)chain arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__voicefx_chain_get_effects:(double)chain arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__voicefx_effect_remove:(double)chain arg1:(double)effect;
- (double)__EXT_NATIVE__voicefx_effect_enable:(double)chain arg1:(double)effect arg2:(double)on;
- (double)__EXT_NATIVE__voicefx_effect_is_enabled:(double)chain arg1:(double)effect;
- (double)__EXT_NATIVE__voicefx_effect_get_type:(double)chain arg1:(double)effect;
- (double)__EXT_NATIVE__voicefx_effect_get:(double)chain arg1:(double)effect arg2:(double)param;
- (double)__EXT_NATIVE__voicefx_effect_get_delay:(double)chain arg1:(double)effect;
- (double)__EXT_NATIVE__voicefx_effect_get_meter:(double)chain arg1:(double)effect;
- (double)__EXT_NATIVE__voicefx_voice_count;
- (char*)__EXT_NATIVE__voicefx_voice_name:(double)voice;
- (double)__EXT_NATIVE__voicefx_effect_count;
- (char*)__EXT_NATIVE__voicefx_effect_name:(double)type;
- (double)__EXT_NATIVE__voicefx_effect_params:(double)type arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__voicefx_param_info:(double)type arg1:(double)param arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____voicefx_effect_add:(double)chain arg1:(double)type arg2:(double)index arg3:(double)enabled;
- (double)__EXT_NATIVE____voicefx_effect_set:(double)chain arg1:(double)effect arg2:(double)param arg3:(double)value arg4:(double)ramp;
- (double)__EXT_NATIVE____voicefx_process:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____voicefx_job_now:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____voicefx_job_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____voicefx_job_cancel:(double)job;
- (double)__EXT_NATIVE____voicefx_job_progress:(double)job;
- (double)__EXT_NATIVE____voicefx_job_size:(double)job;
- (double)__EXT_NATIVE____voicefx_job_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____voicefx_measure:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____voicefx_convert:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____voicefx_web_sound:(double)begin arg1:(double)first;
- (double)__EXT_NATIVE____voicefx_converted_frames:(double)frames arg1:(double)rate arg2:(double)destination_rate;
- (double)__EXT_NATIVE____voicefx_wav_info:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMVoiceFX_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMVoiceFX_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

