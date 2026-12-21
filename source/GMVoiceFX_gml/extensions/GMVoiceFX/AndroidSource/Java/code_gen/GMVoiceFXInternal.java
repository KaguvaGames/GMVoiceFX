package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMVoiceFXBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMVoiceFXInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMVoiceFX_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMVoiceFX_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMVoiceFX_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMVoiceFX_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__voicefx_get_version()
    {
        return __EXT_JNI__voicefx_get_version();
    }
    public double __EXT_NATIVE__voicefx_is_ready()
    {
        return __EXT_JNI__voicefx_is_ready();
    }
    public double __EXT_NATIVE__voicefx_last_error_code()
    {
        return __EXT_JNI__voicefx_last_error_code();
    }
    public String __EXT_NATIVE__voicefx_last_error()
    {
        return __EXT_JNI__voicefx_last_error();
    }
    public double __EXT_NATIVE__voicefx_get_chain_count()
    {
        return __EXT_JNI__voicefx_get_chain_count();
    }
    public double __EXT_NATIVE__voicefx_shutdown()
    {
        return __EXT_JNI__voicefx_shutdown();
    }
    public double __EXT_NATIVE__voicefx_chain_create(double rate, double channels)
    {
        return __EXT_JNI__voicefx_chain_create(rate, channels);
    }
    public double __EXT_NATIVE__voicefx_chain_exists(double chain)
    {
        return __EXT_JNI__voicefx_chain_exists(chain);
    }
    public double __EXT_NATIVE__voicefx_chain_destroy(double chain)
    {
        return __EXT_JNI__voicefx_chain_destroy(chain);
    }
    public double __EXT_NATIVE__voicefx_chain_copy(double chain)
    {
        return __EXT_JNI__voicefx_chain_copy(chain);
    }
    public double __EXT_NATIVE__voicefx_chain_clear(double chain)
    {
        return __EXT_JNI__voicefx_chain_clear(chain);
    }
    public double __EXT_NATIVE__voicefx_chain_reset(double chain)
    {
        return __EXT_JNI__voicefx_chain_reset(chain);
    }
    public double __EXT_NATIVE__voicefx_chain_set_voice(double chain, double voice)
    {
        return __EXT_JNI__voicefx_chain_set_voice(chain, voice);
    }
    public double __EXT_NATIVE__voicefx_chain_set_setting(double chain, double setting, double value)
    {
        return __EXT_JNI__voicefx_chain_set_setting(chain, setting, value);
    }
    public double __EXT_NATIVE__voicefx_chain_get_setting(double chain, double setting)
    {
        return __EXT_JNI__voicefx_chain_get_setting(chain, setting);
    }
    public double __EXT_NATIVE__voicefx_chain_get_delay(double chain)
    {
        return __EXT_JNI__voicefx_chain_get_delay(chain);
    }
    public double __EXT_NATIVE__voicefx_chain_get_tail(double chain)
    {
        return __EXT_JNI__voicefx_chain_get_tail(chain);
    }
    public double __EXT_NATIVE__voicefx_chain_get_state(double chain, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voicefx_chain_get_state(chain, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__voicefx_chain_get_effects(double chain, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voicefx_chain_get_effects(chain, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__voicefx_effect_remove(double chain, double effect)
    {
        return __EXT_JNI__voicefx_effect_remove(chain, effect);
    }
    public double __EXT_NATIVE__voicefx_effect_enable(double chain, double effect, double on)
    {
        return __EXT_JNI__voicefx_effect_enable(chain, effect, on);
    }
    public double __EXT_NATIVE__voicefx_effect_is_enabled(double chain, double effect)
    {
        return __EXT_JNI__voicefx_effect_is_enabled(chain, effect);
    }
    public double __EXT_NATIVE__voicefx_effect_get_type(double chain, double effect)
    {
        return __EXT_JNI__voicefx_effect_get_type(chain, effect);
    }
    public double __EXT_NATIVE__voicefx_effect_get(double chain, double effect, double param)
    {
        return __EXT_JNI__voicefx_effect_get(chain, effect, param);
    }
    public double __EXT_NATIVE__voicefx_effect_get_delay(double chain, double effect)
    {
        return __EXT_JNI__voicefx_effect_get_delay(chain, effect);
    }
    public double __EXT_NATIVE__voicefx_effect_get_meter(double chain, double effect)
    {
        return __EXT_JNI__voicefx_effect_get_meter(chain, effect);
    }
    public double __EXT_NATIVE__voicefx_voice_count()
    {
        return __EXT_JNI__voicefx_voice_count();
    }
    public String __EXT_NATIVE__voicefx_voice_name(double voice)
    {
        return __EXT_JNI__voicefx_voice_name(voice);
    }
    public double __EXT_NATIVE__voicefx_effect_count()
    {
        return __EXT_JNI__voicefx_effect_count();
    }
    public String __EXT_NATIVE__voicefx_effect_name(double type)
    {
        return __EXT_JNI__voicefx_effect_name(type);
    }
    public double __EXT_NATIVE__voicefx_effect_params(double type, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voicefx_effect_params(type, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__voicefx_param_info(double type, double param, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voicefx_param_info(type, param, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____voicefx_effect_add(double chain, double type, double index, double enabled)
    {
        return __EXT_JNI____voicefx_effect_add(chain, type, index, enabled);
    }
    public double __EXT_NATIVE____voicefx_effect_set(double chain, double effect, double param, double value, double ramp)
    {
        return __EXT_JNI____voicefx_effect_set(chain, effect, param, value, ramp);
    }
    public double __EXT_NATIVE____voicefx_process(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____voicefx_process(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____voicefx_job_now(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____voicefx_job_now(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____voicefx_job_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____voicefx_job_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____voicefx_job_cancel(double job)
    {
        return __EXT_JNI____voicefx_job_cancel(job);
    }
    public double __EXT_NATIVE____voicefx_job_progress(double job)
    {
        return __EXT_JNI____voicefx_job_progress(job);
    }
    public double __EXT_NATIVE____voicefx_job_size(double job)
    {
        return __EXT_JNI____voicefx_job_size(job);
    }
    public double __EXT_NATIVE____voicefx_job_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____voicefx_job_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____voicefx_measure(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI____voicefx_measure(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____voicefx_convert(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____voicefx_convert(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____voicefx_web_sound(double begin, double first)
    {
        return __EXT_JNI____voicefx_web_sound(begin, first);
    }
    public double __EXT_NATIVE____voicefx_converted_frames(double frames, double rate, double destination_rate)
    {
        return __EXT_JNI____voicefx_converted_frames(frames, rate, destination_rate);
    }
    public double __EXT_NATIVE____voicefx_wav_info(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI____voicefx_wav_info(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
}