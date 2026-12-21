package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMVoiceFXBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMVoiceFX");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMVoiceFX_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMVoiceFX_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__voicefx_get_version();
    public static native double __EXT_JNI__voicefx_is_ready();
    public static native double __EXT_JNI__voicefx_last_error_code();
    public static native String __EXT_JNI__voicefx_last_error();
    public static native double __EXT_JNI__voicefx_get_chain_count();
    public static native double __EXT_JNI__voicefx_shutdown();
    public static native double __EXT_JNI__voicefx_chain_create(double rate, double channels);
    public static native double __EXT_JNI__voicefx_chain_exists(double chain);
    public static native double __EXT_JNI__voicefx_chain_destroy(double chain);
    public static native double __EXT_JNI__voicefx_chain_copy(double chain);
    public static native double __EXT_JNI__voicefx_chain_clear(double chain);
    public static native double __EXT_JNI__voicefx_chain_reset(double chain);
    public static native double __EXT_JNI__voicefx_chain_set_voice(double chain, double voice);
    public static native double __EXT_JNI__voicefx_chain_set_setting(double chain, double setting, double value);
    public static native double __EXT_JNI__voicefx_chain_get_setting(double chain, double setting);
    public static native double __EXT_JNI__voicefx_chain_get_delay(double chain);
    public static native double __EXT_JNI__voicefx_chain_get_tail(double chain);
    public static native double __EXT_JNI__voicefx_chain_get_state(double chain, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__voicefx_chain_get_effects(double chain, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__voicefx_effect_remove(double chain, double effect);
    public static native double __EXT_JNI__voicefx_effect_enable(double chain, double effect, double on);
    public static native double __EXT_JNI__voicefx_effect_is_enabled(double chain, double effect);
    public static native double __EXT_JNI__voicefx_effect_get_type(double chain, double effect);
    public static native double __EXT_JNI__voicefx_effect_get(double chain, double effect, double param);
    public static native double __EXT_JNI__voicefx_effect_get_delay(double chain, double effect);
    public static native double __EXT_JNI__voicefx_effect_get_meter(double chain, double effect);
    public static native double __EXT_JNI__voicefx_voice_count();
    public static native String __EXT_JNI__voicefx_voice_name(double voice);
    public static native double __EXT_JNI__voicefx_effect_count();
    public static native String __EXT_JNI__voicefx_effect_name(double type);
    public static native double __EXT_JNI__voicefx_effect_params(double type, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__voicefx_param_info(double type, double param, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____voicefx_effect_add(double chain, double type, double index, double enabled);
    public static native double __EXT_JNI____voicefx_effect_set(double chain, double effect, double param, double value, double ramp);
    public static native double __EXT_JNI____voicefx_process(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____voicefx_job_now(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____voicefx_job_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____voicefx_job_cancel(double job);
    public static native double __EXT_JNI____voicefx_job_progress(double job);
    public static native double __EXT_JNI____voicefx_job_size(double job);
    public static native double __EXT_JNI____voicefx_job_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____voicefx_measure(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____voicefx_convert(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____voicefx_web_sound(double begin, double first);
    public static native double __EXT_JNI____voicefx_converted_frames(double frames, double rate, double destination_rate);
    public static native double __EXT_JNI____voicefx_wav_info(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
}