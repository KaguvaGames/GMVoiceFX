// The table of all effects and parameters
#include "effect.h"

namespace gmvfx
{

namespace
{
using P = Param;
const EffectDef kEffects[] = {
    {Type::Pitch, "pitch", {{P::Pitch, -24, 24, 0, false}, {P::Formant, -12, 12, 0, false}, {P::Melody, 0, 2, 1, false}, {P::Note, 50, 600, 120, true}}, 4, 1},
    {Type::PitchHq, "pitch_hq", {{P::Pitch, -24, 24, 0, false}, {P::Formant, -12, 12, 0, false}}, 2, 1},
    {Type::Gate, "gate", {{P::Threshold, -90, 0, -45, false}, {P::Range, 0, 90, 60, false}, {P::Attack, 0.1f, 100, 2, true}, {P::Hold, 0, 1000, 80, false}, {P::Release, 5, 2000, 120, true}}, 5, 1},
    {Type::Denoise, "denoise", {}, 0, 1},
    {Type::Eq, "eq", {{P::LowCut, 10, 8000, 10, true}, {P::HighCut, 100, 24000, 24000, true}, {P::Low, -24, 24, 0, false}, {P::Peak, -24, 24, 0, false}, {P::PeakHz, 50, 16000, 2000, true}, {P::PeakWidth, 0.1f, 4, 1, true}, {P::High, -24, 24, 0, false}}, 7, 1},
    {Type::Compressor, "compressor", {{P::Threshold, -60, 0, -20, false}, {P::Ratio, 1, 20, 4, true}, {P::Attack, 0.1f, 200, 5, true}, {P::Release, 5, 2000, 120, true}, {P::Gain, -24, 48, 0, false}}, 5, 1},
    {Type::Leveller, "leveller", {{P::Target, -40, -6, -18, false}, {P::MostGain, 0, 40, 20, false}, {P::Seconds, 0.1f, 10, 1, true}, {P::Threshold, -90, -20, -50, false}}, 4, 1},
    {Type::Distortion, "distortion", {{P::Drive, 0, 60, 18, false}, {P::Hardness, 0, 1, 0, false}, {P::Bias, 0, 1, 0, false}, {P::HighCut, 200, 24000, 8000, true}, {P::Gain, -48, 24, 0, false}}, 5, 1},
    {Type::Crusher, "crusher", {{P::Bits, 1, 16, 8, false}, {P::Rate, 500, 48000, 8000, true}}, 2, 1},
    {Type::Ring, "ring", {{P::Hz, 1, 5000, 50, true}}, 1, 1},
    {Type::Vocoder, "vocoder", {{P::Note, 30, 1000, 110, true}, {P::Noise, 0, 1, 0, false}, {P::Formant, -12, 12, 0, false}, {P::Release, 2, 500, 12, true}, {P::Gain, -24, 24, 0, false}}, 5, 1},
    {Type::Chorus, "chorus", {{P::Speed, 0.01f, 20, 0.8f, true}, {P::Depth, 0, 20, 3, false}, {P::Delay, 0.1f, 50, 15, true}, {P::Feedback, -0.95f, 0.95f, 0, false}, {P::Voices, 1, 3, 2, false}}, 5, 0.5f},
    {Type::Tremolo, "tremolo", {{P::Speed, 0.05f, 60, 5, true}, {P::Depth, 0, 1, 0.5f, false}}, 2, 1},
    {Type::Echo, "echo", {{P::Delay, 1, 2000, 300, true}, {P::Feedback, 0, 0.95f, 0.4f, false}, {P::HighCut, 200, 24000, 4000, true}, {P::LowCut, 10, 4000, 80, true}, {P::Width, 0, 1, 0, false}}, 5, 0.3f},
    {Type::Reverb, "reverb", {{P::Seconds, 0.1f, 20, 1.5f, true}, {P::Size, 0, 1, 0.5f, false}, {P::Delay, 0, 200, 10, false}, {P::HighCut, 200, 24000, 5000, true}, {P::LowCut, 10, 4000, 80, true}, {P::Width, 0, 1, 1, false}}, 6, 0.3f},
    {Type::Gain, "gain", {{P::Gain, -80, 48, 0, false}}, 1, 1},
};
static_assert(sizeof(kEffects) / sizeof(kEffects[0]) == static_cast<int>(Type::End) - 1, "every effect has its line");

struct Name
{
    const char *name, *unit;
};
const Name kNames[] = {
    {"mix", ""}, {"pitch", "semitones"}, {"formant", "semitones"}, {"melody", ""}, {"note", "Hz"}, {"threshold", "dB"}, {"range", "dB"}, {"attack", "ms"}, {"hold", "ms"}, {"release", "ms"},
    {"low_cut", "Hz"}, {"high_cut", "Hz"}, {"low", "dB"}, {"peak", "dB"}, {"peak_hz", "Hz"}, {"peak_width", "octaves"}, {"high", "dB"}, {"ratio", ""}, {"gain", "dB"}, {"target", "LUFS"},
    {"most_gain", "dB"}, {"seconds", "s"}, {"drive", "dB"}, {"hardness", ""}, {"bias", ""}, {"bits", ""}, {"rate", "Hz"}, {"hz", "Hz"}, {"noise", ""}, {"speed", "Hz"}, {"depth", ""}, {"delay", "ms"},
    {"feedback", ""}, {"voices", ""}, {"size", ""}, {"width", ""},
};
static_assert(sizeof(kNames) / sizeof(kNames[0]) == static_cast<int>(Param::End), "every parameter has its name");
} // namespace

const EffectDef* effectDef(int type) { return type >= 1 && type < static_cast<int>(Type::End) ? &kEffects[type - 1] : nullptr; }
const char* paramName(int id) { return id >= 0 && id < static_cast<int>(Param::End) ? kNames[id].name : ""; }
const char* paramUnit(int id) { return id >= 0 && id < static_cast<int>(Param::End) ? kNames[id].unit : ""; }

} // namespace gmvfx
