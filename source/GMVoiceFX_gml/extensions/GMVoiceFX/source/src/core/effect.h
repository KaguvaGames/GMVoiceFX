// What an effect is. A chain (chain.h) gives it small pieces of at most kCell samples that never cross a cell border, and moves its
// parameters once per cell. So the sound does not depend on the size of the blocks that the game sends.
#pragma once
#include "dsp.h"

#include <memory>

namespace gmvfx
{

constexpr int kCell = 32; // samples
constexpr int kMaxChannels = 2;
constexpr int kMaxParams = 8;

// The numbers of the enums in spec.gmidl
enum class Type : int
{
    Pitch = 1, PitchHq, Gate, Denoise, Eq, Compressor, Leveller, Distortion, Crusher, Ring, Vocoder, Chorus, Tremolo, Echo, Reverb, Gain,
    End
};
enum class Param : int
{
    Mix = 0, Pitch, Formant, Melody, Note, Threshold, Range, Attack, Hold, Release, LowCut, HighCut, Low, Peak, PeakHz, PeakWidth, High, Ratio, Gain, Target,
    MostGain, Seconds, Drive, Hardness, Bias, Bits, Rate, Hz, Noise, Speed, Depth, Delay, Feedback, Voices, Size, Width,
    End
};

struct ParamDef
{
    Param id;
    float lo, hi, def;
    bool log; // moves evenly in octaves
};
struct EffectDef
{
    Type type;
    const char* name;
    ParamDef params[kMaxParams]; // Mix is not in the list: every effect has it
    int count;
    float mix; // its default
};
const EffectDef* effectDef(int type); // nullptr = no such effect
const char* paramName(int id);        // "" = no such parameter
const char* paramUnit(int id);

struct Cell
{
    std::int64_t pos;     // of the first sample here, counted from the start of the sound
    int k;                // where in the cell it is (0 = the cell begins: new parameters)
    int n;                // samples: k + n <= kCell
    const float *p0, *p1; // parameters at the start and at the end of this cell
    float at(int param, int i) const { return p0[param] + (p1[param] - p0[param]) * (static_cast<float>(k + i + 1) * (1.0f / kCell)); }
};

class Effect
{
public:
    virtual ~Effect() = default;
    virtual void process(const Cell& c, float* const* x) = 0; // in place
    virtual int latency() const { return 0; }                 // samples; never changes
    virtual float meter() const { return 0; }                 // Pitch: the note it hears in Hz. Denoise: how sure it is of a voice. Gate, compressor, leveller: the gain in dB
};
std::unique_ptr<Effect> makeEffect(Type type, double rate, int channels);

// In files of their own
std::unique_ptr<Effect> makePitch(double rate, int channels);
std::unique_ptr<Effect> makePitchHq(double rate, int channels);
std::unique_ptr<Effect> makeDenoise(double rate, int channels);
void prepareDenoise(); // once, before other threads make sound

// Finds the note of a voice, in a signal that is thinned out to about 8000 samples a second
class NoteFinder
{
public:
    void prepare(double rate);
    void push(const float* mono, int n);
    // Looks at the newest part. Returns the period in (original) samples, or 0 for noise and silence
    double find();
    double lowRate() const { return rate_ / step_; }
    int step() const { return step_; }
    int delay() const { return static_cast<int>(kernel_.size()) / 2; } // samples of the original
    std::int64_t thin() const { return count_; }                      // thin samples so far: number i belongs to original sample i * step - delay
    float at(std::int64_t i) const { return low_.at(i); }
    double longest() const { return longest_; } // period in original samples

private:
    double rate_ = 48000, longest_ = 0;
    int step_ = 6, wait_ = 0;
    std::vector<float> kernel_, score_;
    Ring full_, low_;
    std::int64_t in_ = 0, count_ = 0;
    double last_ = 0;
};

} // namespace gmvfx
