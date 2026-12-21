// The ready voices: chains with names
#include "chain.h"

namespace gmvfx
{

namespace
{
using T = Type;
using P = Param;
struct Value
{
    P id;
    float v;
};
struct Part
{
    T type;
    std::vector<Value> values;
};
struct Voice
{
    const char* name;
    std::vector<Part> parts;
};

const std::vector<Voice>& voices()
{
    static const std::vector<Voice> all = {
        {"none", {}},
        {"clean", {{T::Denoise, {}}, {T::Gate, {{P::Threshold, -50}, {P::Range, 30}}}, {T::Eq, {{P::LowCut, 80}, {P::High, 2}}}, {T::Leveller, {{P::Target, -18}}}, {T::Compressor, {{P::Threshold, -18}, {P::Ratio, 2.5f}, {P::Gain, 3}}}}},
        {"deep", {{T::Pitch, {{P::Pitch, -4}, {P::Formant, -2}}}, {T::Eq, {{P::Low, 3}}}}},
        {"high", {{T::Pitch, {{P::Pitch, 5}, {P::Formant, 2.5f}}}}},
        {"giant", {{T::Pitch, {{P::Pitch, -7}, {P::Formant, -5}}}, {T::Eq, {{P::Low, 4}, {P::High, 2}}}, {T::Reverb, {{P::Seconds, 1.2f}, {P::Size, 0.7f}, {P::Mix, 0.15f}}}, {T::Gain, {{P::Gain, 1}}}}},
        {"monster", {{T::Pitch, {{P::Pitch, -9}, {P::Formant, -4.5f}, {P::Melody, 0.8f}}}, {T::Distortion, {{P::Drive, 20}, {P::Bias, 0.3f}, {P::HighCut, 5000}, {P::Mix, 0.6f}}}, {T::Chorus, {{P::Speed, 7}, {P::Depth, 0.6f}, {P::Delay, 9}, {P::Voices, 1}, {P::Mix, 0.4f}}}, {T::Eq, {{P::Low, 4}, {P::High, 3}}}, {T::Gain, {{P::Gain, 1}}}}},
        {"demon", {{T::Pitch, {{P::Pitch, -12}, {P::Formant, -3}, {P::Mix, 0.7f}}}, {T::Ring, {{P::Hz, 38}, {P::Mix, 0.35f}}}, {T::Distortion, {{P::Drive, 14}, {P::HighCut, 6000}, {P::Mix, 0.5f}}}, {T::Reverb, {{P::Seconds, 3}, {P::Size, 0.8f}, {P::HighCut, 3000}, {P::Mix, 0.25f}}}, {T::Gain, {{P::Gain, 6}}}}},
        {"chipmunk", {{T::Pitch, {{P::Pitch, 9}, {P::Formant, 6}}}, {T::Eq, {{P::LowCut, 180}}}}},
        {"robot", {{T::Pitch, {{P::Melody, 0}, {P::Note, 110}}}, {T::Chorus, {{P::Speed, 0.05f}, {P::Depth, 0}, {P::Delay, 9.09f}, {P::Feedback, 0.55f}, {P::Voices, 1}, {P::Mix, 0.45f}}}, {T::Eq, {{P::LowCut, 120}, {P::Peak, 4}, {P::PeakHz, 2500}}}, {T::Gain, {{P::Gain, 2.5f}}}}},
        {"cyborg", {{T::Vocoder, {{P::Note, 98}, {P::Gain, -1}, {P::Noise, 0.05f}, {P::Mix, 0.85f}}}, {T::Crusher, {{P::Bits, 10}, {P::Rate, 16000}, {P::Mix, 0.4f}}}, {T::Eq, {{P::LowCut, 90}}}}},
        {"alien", {{T::Pitch, {{P::Pitch, 4}, {P::Formant, -4}, {P::Melody, 1.6f}, {P::Note, 170}}}, {T::Ring, {{P::Hz, 95}, {P::Mix, 0.45f}}}, {T::Chorus, {{P::Speed, 5}, {P::Depth, 2}, {P::Delay, 8}, {P::Voices, 2}, {P::Mix, 0.4f}}}, {T::Gain, {{P::Gain, 8}}}}},
        {"ghost", {{T::Pitch, {{P::Pitch, 2}, {P::Formant, 1}}}, {T::Vocoder, {{P::Noise, 1}, {P::Release, 20}, {P::Mix, 0.5f}}}, {T::Tremolo, {{P::Speed, 4.5f}, {P::Depth, 0.25f}}}, {T::Reverb, {{P::Seconds, 3}, {P::Size, 0.9f}, {P::LowCut, 250}, {P::Mix, 0.32f}}}, {T::Gain, {{P::Gain, 4}}}}},
        {"whisper", {{T::Vocoder, {{P::Noise, 1}, {P::Release, 10}, {P::Gain, -5.5f}}}, {T::Eq, {{P::LowCut, 300}, {P::High, 5}}}}},
        {"radio", {{T::Eq, {{P::LowCut, 380}, {P::HighCut, 3300}, {P::Peak, 7}, {P::PeakHz, 1700}}}, {T::Compressor, {{P::Threshold, -32}, {P::Ratio, 8}, {P::Gain, 8}}}, {T::Distortion, {{P::Drive, 16}, {P::Hardness, 0.5f}, {P::HighCut, 4000}, {P::Mix, 0.8f}}}, {T::Eq, {{P::LowCut, 300}, {P::HighCut, 3600}}}, {T::Gain, {{P::Gain, 5}}}}},
        {"telephone", {{T::Eq, {{P::LowCut, 300}, {P::HighCut, 3400}, {P::Peak, 3}, {P::PeakHz, 1200}}}, {T::Crusher, {{P::Bits, 8}, {P::Rate, 8000}, {P::Mix, 0.7f}}}, {T::Eq, {{P::LowCut, 300}, {P::HighCut, 3400}}}, {T::Gain, {{P::Gain, 2}}}}},
        {"megaphone", {{T::Eq, {{P::LowCut, 500}, {P::HighCut, 5000}, {P::Peak, 10}, {P::PeakHz, 2200}, {P::PeakWidth, 0.8f}}}, {T::Distortion, {{P::Drive, 26}, {P::Hardness, 1}, {P::HighCut, 5000}, {P::Gain, -1.5f}}}, {T::Eq, {{P::LowCut, 450}, {P::HighCut, 5500}}}, {T::Echo, {{P::Delay, 95}, {P::Feedback, 0.15f}, {P::HighCut, 2500}, {P::Mix, 0.15f}}}}},
        {"old_radio", {{T::Eq, {{P::LowCut, 250}, {P::HighCut, 2600}, {P::Peak, 5}, {P::PeakHz, 900}}}, {T::Distortion, {{P::Drive, 10}, {P::Bias, 0.5f}, {P::HighCut, 3000}}}, {T::Chorus, {{P::Speed, 0.7f}, {P::Depth, 0.8f}, {P::Delay, 2}, {P::Voices, 1}, {P::Mix, 1}}}, {T::Gain, {{P::Gain, -1.5f}}}}},
        {"helmet", {{T::Eq, {{P::LowCut, 180}, {P::HighCut, 4200}, {P::Peak, 6}, {P::PeakHz, 750}, {P::PeakWidth, 0.7f}}}, {T::Chorus, {{P::Speed, 0.05f}, {P::Depth, 0}, {P::Delay, 1.4f}, {P::Feedback, 0.6f}, {P::Voices, 1}, {P::Mix, 0.5f}}}, {T::Reverb, {{P::Seconds, 0.15f}, {P::Size, 0}, {P::Delay, 0}, {P::Mix, 0.2f}}}, {T::Gain, {{P::Gain, 2.5f}}}}},
        {"underwater", {{T::Eq, {{P::LowCut, 60}, {P::HighCut, 900}, {P::Low, 3}}}, {T::Chorus, {{P::Speed, 1.7f}, {P::Depth, 3}, {P::Delay, 6}, {P::Voices, 2}, {P::Mix, 0.5f}}}, {T::Gain, {{P::Gain, 5}}}}},
        {"cave", {{T::Echo, {{P::Delay, 240}, {P::Feedback, 0.35f}, {P::HighCut, 2600}, {P::Mix, 0.25f}, {P::Width, 0.6f}}}, {T::Reverb, {{P::Seconds, 4}, {P::Size, 0.95f}, {P::Delay, 30}, {P::HighCut, 3000}, {P::Mix, 0.35f}}}, {T::Gain, {{P::Gain, 5}}}}},
        {"hall", {{T::Reverb, {{P::Seconds, 2.2f}, {P::Size, 0.7f}, {P::Delay, 20}, {P::Mix, 0.3f}}}, {T::Gain, {{P::Gain, 3}}}}},
        {"dream", {{T::Pitch, {{P::Pitch, 12}, {P::Mix, 0.25f}}}, {T::Chorus, {{P::Voices, 3}, {P::Depth, 5}, {P::Mix, 0.5f}}}, {T::Echo, {{P::Delay, 420}, {P::Feedback, 0.45f}, {P::Width, 1}, {P::Mix, 0.25f}}}, {T::Reverb, {{P::Seconds, 5}, {P::Size, 0.8f}, {P::Mix, 0.35f}}}, {T::Gain, {{P::Gain, 10}}}}},
    };
    return all;
}
} // namespace

int voiceCount() { return static_cast<int>(voices().size()); }
const char* voiceName(int v) { return v >= 0 && v < voiceCount() ? voices()[static_cast<std::size_t>(v)].name : nullptr; }

bool voicePlan(int voice, std::vector<SlotPlan>& out)
{
    if (!voiceName(voice))
        return false;
    out.clear();
    for (const Part& part : voices()[static_cast<std::size_t>(voice)].parts)
    {
        const EffectDef* d = effectDef(static_cast<int>(part.type));
        SlotPlan p;
        p.type = part.type;
        for (int i = 0; i < d->count; ++i)
            p.value[i] = d->params[i].def;
        p.value[d->count] = d->mix;
        for (const Value& v : part.values)
            for (int i = 0; i <= d->count; ++i)
                if (i == d->count ? v.id == P::Mix : d->params[i].id == v.id)
                    p.value[i] = v.v;
        out.push_back(p);
    }
    return true;
}

} // namespace gmvfx
