// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class VoicefxError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        OutOfMemory = -3,
        BufferTooSmall = -4,
        InvalidData = -5,
        Cancelled = -6,
        NotReady = -7
    };

    enum class VoicefxFormat : std::int32_t
    {
        U8 = 1,
        S16 = 4,
        S32 = 6,
        F32 = 8,
        F64 = 9,
        S24 = 124
    };

    enum class VoicefxEffect : std::int32_t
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
    };

    enum class VoicefxParam : std::int32_t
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
    };

    enum class VoicefxSetting : std::int32_t
    {
        InputGain = 0,
        OutputGain = 1,
        Ceiling = 2,
        LimiterRelease = 3,
        Ramp = 4
    };

    enum class VoicefxVoice : std::int32_t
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
    };

}


namespace gm_structs
{
    struct VoicefxState;
    struct VoicefxMeasure;
    struct VoicefxWav;
    struct VoicefxParamInfo;

    struct VoicefxState
    {
        double in_peak;
        double in_level;
        double out_peak;
        double out_level;
        double reduction;
        double delay;
    };

    struct VoicefxMeasure
    {
        double seconds;
        double peak;
        double level;
        double loudness;
        double note;
        double voiced;
        double clipped;
    };

    struct VoicefxWav
    {
        double format;
        double channels;
        double rate;
        double frames;
        double offset;
    };

    struct VoicefxParamInfo
    {
        double param;
        std::string name;
        std::string unit;
        double lowest;
        double highest;
        double normal;
        bool logarithmic;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::VoicefxState>(gm::byteio::IByteWriter& _buf, const gm_structs::VoicefxState& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.in_peak);
        gm::wire::codec::writeValue(_buf, obj.in_level);
        gm::wire::codec::writeValue(_buf, obj.out_peak);
        gm::wire::codec::writeValue(_buf, obj.out_level);
        gm::wire::codec::writeValue(_buf, obj.reduction);
        gm::wire::codec::writeValue(_buf, obj.delay);
    }

    template<>
    inline gm_structs::VoicefxState readValue<gm_structs::VoicefxState>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::VoicefxState obj;
        obj.in_peak = gm::wire::codec::readValue<double>(_buf);
        obj.in_level = gm::wire::codec::readValue<double>(_buf);
        obj.out_peak = gm::wire::codec::readValue<double>(_buf);
        obj.out_level = gm::wire::codec::readValue<double>(_buf);
        obj.reduction = gm::wire::codec::readValue<double>(_buf);
        obj.delay = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::VoicefxMeasure>(gm::byteio::IByteWriter& _buf, const gm_structs::VoicefxMeasure& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.seconds);
        gm::wire::codec::writeValue(_buf, obj.peak);
        gm::wire::codec::writeValue(_buf, obj.level);
        gm::wire::codec::writeValue(_buf, obj.loudness);
        gm::wire::codec::writeValue(_buf, obj.note);
        gm::wire::codec::writeValue(_buf, obj.voiced);
        gm::wire::codec::writeValue(_buf, obj.clipped);
    }

    template<>
    inline gm_structs::VoicefxMeasure readValue<gm_structs::VoicefxMeasure>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::VoicefxMeasure obj;
        obj.seconds = gm::wire::codec::readValue<double>(_buf);
        obj.peak = gm::wire::codec::readValue<double>(_buf);
        obj.level = gm::wire::codec::readValue<double>(_buf);
        obj.loudness = gm::wire::codec::readValue<double>(_buf);
        obj.note = gm::wire::codec::readValue<double>(_buf);
        obj.voiced = gm::wire::codec::readValue<double>(_buf);
        obj.clipped = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::VoicefxWav>(gm::byteio::IByteWriter& _buf, const gm_structs::VoicefxWav& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.format);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.rate);
        gm::wire::codec::writeValue(_buf, obj.frames);
        gm::wire::codec::writeValue(_buf, obj.offset);
    }

    template<>
    inline gm_structs::VoicefxWav readValue<gm_structs::VoicefxWav>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::VoicefxWav obj;
        obj.format = gm::wire::codec::readValue<double>(_buf);
        obj.channels = gm::wire::codec::readValue<double>(_buf);
        obj.rate = gm::wire::codec::readValue<double>(_buf);
        obj.frames = gm::wire::codec::readValue<double>(_buf);
        obj.offset = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::VoicefxParamInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::VoicefxParamInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.param);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.unit);
        gm::wire::codec::writeValue(_buf, obj.lowest);
        gm::wire::codec::writeValue(_buf, obj.highest);
        gm::wire::codec::writeValue(_buf, obj.normal);
        gm::wire::codec::writeValue(_buf, obj.logarithmic);
    }

    template<>
    inline gm_structs::VoicefxParamInfo readValue<gm_structs::VoicefxParamInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::VoicefxParamInfo obj;
        obj.param = gm::wire::codec::readValue<double>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.unit = gm::wire::codec::readValue<std::string>(_buf);
        obj.lowest = gm::wire::codec::readValue<double>(_buf);
        obj.highest = gm::wire::codec::readValue<double>(_buf);
        obj.normal = gm::wire::codec::readValue<double>(_buf);
        obj.logarithmic = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::VoicefxState>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::VoicefxMeasure>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::VoicefxWav>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::VoicefxParamInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

}

std::string voicefx_get_version();
bool voicefx_is_ready();
std::int32_t voicefx_last_error_code();
std::string voicefx_last_error();
std::int32_t voicefx_get_chain_count();
void voicefx_shutdown();
double voicefx_chain_create(double rate, double channels);
bool voicefx_chain_exists(double chain);
std::int32_t voicefx_chain_destroy(double chain);
double voicefx_chain_copy(double chain);
std::int32_t voicefx_chain_clear(double chain);
std::int32_t voicefx_chain_reset(double chain);
std::int32_t voicefx_chain_set_voice(double chain, double voice);
std::int32_t voicefx_chain_set_setting(double chain, double setting, double value);
double voicefx_chain_get_setting(double chain, double setting);
double voicefx_chain_get_delay(double chain);
double voicefx_chain_get_tail(double chain);
std::optional<gm_structs::VoicefxState> voicefx_chain_get_state(double chain);
std::vector<double> voicefx_chain_get_effects(double chain);
std::int32_t voicefx_effect_remove(double chain, double effect);
std::int32_t voicefx_effect_enable(double chain, double effect, bool on);
bool voicefx_effect_is_enabled(double chain, double effect);
std::int32_t voicefx_effect_get_type(double chain, double effect);
double voicefx_effect_get(double chain, double effect, double param);
double voicefx_effect_get_delay(double chain, double effect);
double voicefx_effect_get_meter(double chain, double effect);
std::int32_t voicefx_voice_count();
std::string voicefx_voice_name(double voice);
std::int32_t voicefx_effect_count();
std::string voicefx_effect_name(double type);
std::vector<double> voicefx_effect_params(double type);
std::optional<gm_structs::VoicefxParamInfo> voicefx_param_info(double type, double param);
double __voicefx_effect_add(double chain, double type, double index, bool enabled);
std::int32_t __voicefx_effect_set(double chain, double effect, double param, double value, double ramp);
double __voicefx_process(double chain, gm::wire::GMBuffer source, double source_offset, double source_frames, double source_format, gm::wire::GMBuffer destination, double destination_offset, double destination_frames, double destination_format, bool stretched);
double __voicefx_job_now(double chain, double rate, double channels, gm::wire::GMBuffer source, double offset, double frames, double format, double speed, double tail, double result_format);
double __voicefx_job_start(double chain, double rate, double channels, gm::wire::GMBuffer source, double offset, double frames, double format, double speed, double tail, double result_format, const gm::wire::GMFunction& callback);
std::int32_t __voicefx_job_cancel(double job);
double __voicefx_job_progress(double job);
double __voicefx_job_size(double job);
std::int32_t __voicefx_job_read(double job, gm::wire::GMBuffer destination, double offset);
std::optional<gm_structs::VoicefxMeasure> __voicefx_measure(gm::wire::GMBuffer source, double offset, double frames, double format, double channels, double rate);
double __voicefx_convert(gm::wire::GMBuffer source, double offset, double frames, double format, double channels, double rate, gm::wire::GMBuffer destination, double destination_offset, double destination_format, double destination_channels, double destination_rate);
std::int32_t __voicefx_web_sound(bool begin, double first);
double __voicefx_converted_frames(double frames, double rate, double destination_rate);
std::optional<gm_structs::VoicefxWav> __voicefx_wav_info(gm::wire::GMBuffer source, double offset, double size);
