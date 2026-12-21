// A chain: effects one after the other, and a limiter that is always the last. Everything can change while sound runs through it.
#pragma once
#include "effect.h"
#include "stretch.h"

#include <deque>
#include <string>

namespace gmvfx
{

// What a chain consists of, without its sound: for copies, voices and work in the background
struct SlotPlan
{
    Type type = Type::Gain;
    bool enabled = true;
    float value[kMaxParams + 1] = {}; // the last one after its parameters is Mix
};
enum class Setting : int
{
    InputGain = 0, OutputGain, Ceiling, LimiterRelease, Ramp,
    End
};
struct Plan
{
    std::vector<SlotPlan> slots;
    float setting[static_cast<int>(Setting::End)] = {0, 0, -1, 80, 20};
};
bool settingRange(int id, float& lo, float& hi);

// The ready voices
int voiceCount();
const char* voiceName(int voice); // nullptr = no such voice
bool voicePlan(int voice, std::vector<SlotPlan>& out);

struct Meters
{
    double inPeak = 0, inPower = 0, outPeak = 0, outPower = 0, reduction = 0; // factors; reduction in dB
};

class Chain
{
public:
    Chain(double rate, int channels, const Plan& plan = Plan());
    ~Chain();
    double rate() const { return rate_; }
    int channels() const { return ch_; }

    // n samples in, m out. n = m except when the speed changes: then the first such call adds the stage that does it (and its delay)
    void process(const float* const* in, int n, float* const* out, int m, bool stretched);
    void reset(); // forgets the sound, keeps effects and settings

    // Effects. An id stays the same for as long as its effect exists
    double add(Type type, int index, bool enabled = true); // index < 0 = at the end
    bool remove(double id);
    void clear();
    void load(const std::vector<SlotPlan>& slots); // all others go; the sound goes over in one piece
    std::vector<double> ids() const;
    const SlotPlan* plan(double id) const;
    int latencyOf(double id) const; // -1 = no such effect
    float meterOf(double id) const;
    void enable(double id, bool on);
    void set(double id, int slotParam, float value, double ms);

    void setSetting(Setting s, float v);
    float setting(Setting s) const { return plan_.setting[static_cast<int>(s)]; }
    Plan whole() const; // everything that it is set to now
    int latency(double speed = 1) const; // samples from in to out, when all fades are over
    bool stretching() const { return stretch_ != nullptr; }
    double tail() const; // seconds that echoes ring on
    Meters meters();     // since the last call

private:
    struct Slot;
    struct Rack;
    void cell(const Cell& c, float* const* x);
    void limit(float* const* x, int n);
    Slot* find(double id) const;
    void startStretch();
    std::unique_ptr<Rack> build(const std::vector<SlotPlan>& slots, bool waiting);
    Rack& newest() const { return later_ ? *later_ : next_ ? *next_ : *rack_; }

    double rate_, nextId_ = 1;
    int ch_;
    Plan plan_;
    std::int64_t pos_ = 0;
    std::unique_ptr<Rack> rack_, next_, later_; // the sound goes from rack_ to next_; later_ waits for the end of that
    float over_ = 0;
    float in0_ = 1, in1_ = 1, out0_ = 1, out1_ = 1;

    std::unique_ptr<Stretch> stretch_;
    std::vector<float> fifo_[kMaxChannels];
    float made_[kMaxChannels][Stretch::kStep] = {};
    int used_ = Stretch::kStep;

    // Limiter
    int ahead_ = 1;
    std::int64_t limitPos_ = 0;
    Ring wait_[kMaxChannels], smooth_;
    std::deque<std::pair<std::int64_t, float>> least_;
    double sum_ = 0;
    float held_ = 1;
    Meters m_;
    std::int64_t mIn_ = 0, mOut_ = 0;
};

} // namespace gmvfx
