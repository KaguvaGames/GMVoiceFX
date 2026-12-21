// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMVoiceFXInternal_native.h"
#include "GMVoiceFXInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMVoiceFX_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMVoiceFX_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__voicefx_get_version()
{
    static std::string __result;
    __result = voicefx_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voicefx_is_ready()
{
    auto&& __result = voicefx_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_last_error_code()
{
    auto&& __result = voicefx_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__voicefx_last_error()
{
    static std::string __result;
    __result = voicefx_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voicefx_get_chain_count()
{
    auto&& __result = voicefx_get_chain_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_shutdown()
{
    voicefx_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_create(double rate, double channels)
{
    auto&& __result = voicefx_chain_create(static_cast<double>(rate), static_cast<double>(channels));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_exists(double chain)
{
    auto&& __result = voicefx_chain_exists(static_cast<double>(chain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_destroy(double chain)
{
    auto&& __result = voicefx_chain_destroy(static_cast<double>(chain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_copy(double chain)
{
    auto&& __result = voicefx_chain_copy(static_cast<double>(chain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_clear(double chain)
{
    auto&& __result = voicefx_chain_clear(static_cast<double>(chain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_reset(double chain)
{
    auto&& __result = voicefx_chain_reset(static_cast<double>(chain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_set_voice(double chain, double voice)
{
    auto&& __result = voicefx_chain_set_voice(static_cast<double>(chain), static_cast<double>(voice));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_set_setting(double chain, double setting, double value)
{
    auto&& __result = voicefx_chain_set_setting(static_cast<double>(chain), static_cast<double>(setting), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_get_setting(double chain, double setting)
{
    auto&& __result = voicefx_chain_get_setting(static_cast<double>(chain), static_cast<double>(setting));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_get_delay(double chain)
{
    auto&& __result = voicefx_chain_get_delay(static_cast<double>(chain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_get_tail(double chain)
{
    auto&& __result = voicefx_chain_get_tail(static_cast<double>(chain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_get_state(double chain, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = voicefx_chain_get_state(static_cast<double>(chain));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoicefxState>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__voicefx_chain_get_effects(double chain, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = voicefx_chain_get_effects(static_cast<double>(chain));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: Float64[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_remove(double chain, double effect)
{
    auto&& __result = voicefx_effect_remove(static_cast<double>(chain), static_cast<double>(effect));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_enable(double chain, double effect, double on)
{
    auto&& __result = voicefx_effect_enable(static_cast<double>(chain), static_cast<double>(effect), static_cast<bool>(on));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_is_enabled(double chain, double effect)
{
    auto&& __result = voicefx_effect_is_enabled(static_cast<double>(chain), static_cast<double>(effect));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_get_type(double chain, double effect)
{
    auto&& __result = voicefx_effect_get_type(static_cast<double>(chain), static_cast<double>(effect));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_get(double chain, double effect, double param)
{
    auto&& __result = voicefx_effect_get(static_cast<double>(chain), static_cast<double>(effect), static_cast<double>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_get_delay(double chain, double effect)
{
    auto&& __result = voicefx_effect_get_delay(static_cast<double>(chain), static_cast<double>(effect));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_get_meter(double chain, double effect)
{
    auto&& __result = voicefx_effect_get_meter(static_cast<double>(chain), static_cast<double>(effect));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voicefx_voice_count()
{
    auto&& __result = voicefx_voice_count();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__voicefx_voice_name(double voice)
{
    static std::string __result;
    __result = voicefx_voice_name(static_cast<double>(voice));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_count()
{
    auto&& __result = voicefx_effect_count();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__voicefx_effect_name(double type)
{
    static std::string __result;
    __result = voicefx_effect_name(static_cast<double>(type));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voicefx_effect_params(double type, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = voicefx_effect_params(static_cast<double>(type));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: Float64[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__voicefx_param_info(double type, double param, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = voicefx_param_info(static_cast<double>(type), static_cast<double>(param));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoicefxParamInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____voicefx_effect_add(double chain, double type, double index, double enabled)
{
    auto&& __result = __voicefx_effect_add(static_cast<double>(chain), static_cast<double>(type), static_cast<double>(index), static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_effect_set(double chain, double effect, double param, double value, double ramp)
{
    auto&& __result = __voicefx_effect_set(static_cast<double>(chain), static_cast<double>(effect), static_cast<double>(param), static_cast<double>(value), static_cast<double>(ramp));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_process(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: chain, type: Float64
    double chain = gm::wire::codec::readValue<double>(__br);

    // field: source, type: Buffer
    gm::wire::GMBuffer source = __buffer_queue.front();
    __buffer_queue.pop();

    // field: source_offset, type: Float64
    double source_offset = gm::wire::codec::readValue<double>(__br);

    // field: source_frames, type: Float64
    double source_frames = gm::wire::codec::readValue<double>(__br);

    // field: source_format, type: Float64
    double source_format = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: destination_offset, type: Float64
    double destination_offset = gm::wire::codec::readValue<double>(__br);

    // field: destination_frames, type: Float64
    double destination_frames = gm::wire::codec::readValue<double>(__br);

    // field: destination_format, type: Float64
    double destination_format = gm::wire::codec::readValue<double>(__br);

    // field: stretched, type: Bool
    bool stretched = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __voicefx_process(chain, source, source_offset, source_frames, source_format, destination, destination_offset, destination_frames, destination_format, stretched);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_job_now(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: chain, type: Float64
    double chain = gm::wire::codec::readValue<double>(__br);

    // field: rate, type: Float64
    double rate = gm::wire::codec::readValue<double>(__br);

    // field: channels, type: Float64
    double channels = gm::wire::codec::readValue<double>(__br);

    // field: source, type: Buffer
    gm::wire::GMBuffer source = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: frames, type: Float64
    double frames = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: speed, type: Float64
    double speed = gm::wire::codec::readValue<double>(__br);

    // field: tail, type: Float64
    double tail = gm::wire::codec::readValue<double>(__br);

    // field: result_format, type: Float64
    double result_format = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __voicefx_job_now(chain, rate, channels, source, offset, frames, format, speed, tail, result_format);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_job_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: chain, type: Float64
    double chain = gm::wire::codec::readValue<double>(__br);

    // field: rate, type: Float64
    double rate = gm::wire::codec::readValue<double>(__br);

    // field: channels, type: Float64
    double channels = gm::wire::codec::readValue<double>(__br);

    // field: source, type: Buffer
    gm::wire::GMBuffer source = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: frames, type: Float64
    double frames = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: speed, type: Float64
    double speed = gm::wire::codec::readValue<double>(__br);

    // field: tail, type: Float64
    double tail = gm::wire::codec::readValue<double>(__br);

    // field: result_format, type: Float64
    double result_format = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = __voicefx_job_start(chain, rate, channels, source, offset, frames, format, speed, tail, result_format, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_job_cancel(double job)
{
    auto&& __result = __voicefx_job_cancel(static_cast<double>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_job_progress(double job)
{
    auto&& __result = __voicefx_job_progress(static_cast<double>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_job_size(double job)
{
    auto&& __result = __voicefx_job_size(static_cast<double>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_job_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: job, type: Float64
    double job = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __voicefx_job_read(job, destination, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_measure(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Buffer
    gm::wire::GMBuffer source = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: frames, type: Float64
    double frames = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: channels, type: Float64
    double channels = gm::wire::codec::readValue<double>(__br);

    // field: rate, type: Float64
    double rate = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __voicefx_measure(source, offset, frames, format, channels, rate);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoicefxMeasure>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____voicefx_convert(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Buffer
    gm::wire::GMBuffer source = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: frames, type: Float64
    double frames = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: channels, type: Float64
    double channels = gm::wire::codec::readValue<double>(__br);

    // field: rate, type: Float64
    double rate = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: destination_offset, type: Float64
    double destination_offset = gm::wire::codec::readValue<double>(__br);

    // field: destination_format, type: Float64
    double destination_format = gm::wire::codec::readValue<double>(__br);

    // field: destination_channels, type: Float64
    double destination_channels = gm::wire::codec::readValue<double>(__br);

    // field: destination_rate, type: Float64
    double destination_rate = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __voicefx_convert(source, offset, frames, format, channels, rate, destination, destination_offset, destination_format, destination_channels, destination_rate);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_web_sound(double begin, double first)
{
    auto&& __result = __voicefx_web_sound(static_cast<bool>(begin), static_cast<double>(first));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_converted_frames(double frames, double rate, double destination_rate)
{
    auto&& __result = __voicefx_converted_frames(static_cast<double>(frames), static_cast<double>(rate), static_cast<double>(destination_rate));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____voicefx_wav_info(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: Buffer
    gm::wire::GMBuffer source = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __voicefx_wav_info(source, offset, size);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoicefxWav>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

