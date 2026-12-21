#include "stretch.h"

#define signalsmith gmvfx_signalsmith // its namespace: another extension may hold another version of it
#include "signalsmith/signalsmith-stretch.h"

namespace gmvfx
{

struct Stretch::Inside
{
    signalsmith::stretch::SignalsmithStretch<float, Random> s{1};
    double pitch = 1, formant = 1, rate = 48000;
};

Stretch::Stretch(double rate, int channels) : in_(std::make_unique<Inside>())
{
    in_->rate = rate;
    // The work of a block is spread over the time until the next: no jumps in the processor's load
    in_->s.configure(channels, static_cast<int>(rate * 0.085), static_cast<int>(rate * 0.02125), true);
}
Stretch::~Stretch() = default;

void Stretch::set(double pitch, double formant)
{
    if (pitch != in_->pitch)
        in_->s.setTransposeFactor(static_cast<float>(pitch), static_cast<float>(8000 / in_->rate));
    if (formant != in_->formant || pitch != in_->pitch)
        in_->s.setFormantFactor(static_cast<float>(formant), true); // the formants stay when the pitch moves
    in_->pitch = pitch;
    in_->formant = formant;
}
void Stretch::step(const float* const* in, int n, float* const* out) { in_->s.process(in, n, out, kStep); }
int Stretch::before() const { return in_->s.inputLatency(); }
int Stretch::after() const { return in_->s.outputLatency(); }
int Stretch::behind(double speed) const { return static_cast<int>(in_->s.inputLatency() / speed + in_->s.outputLatency() + 0.5); }

namespace
{

class PitchHq : public Effect // Pitch, Formant
{
public:
    PitchHq(double rate, int channels) : rate_(rate), ch_(channels), s_(rate, channels)
    {
        for (int j = 0; j < kMaxChannels; ++j)
        {
            pin_[j] = a_[j];
            pout_[j] = b_[j];
        }
    }
    int latency() const override { return s_.before() + s_.after() + Stretch::kStep; }
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            const int part = static_cast<int>(c.pos & (Stretch::kStep - 1));
            if (part == 0)
            {
                s_.set(semitones(c.p1[0]), semitones(c.p1[1]));
                s_.step(pin_, Stretch::kStep, pout_);
                level(c.p1[0] != 0 || c.p1[1] != 0);
            }
        }
        for (int i = 0; i < c.n; ++i)
        {
            const auto q = static_cast<std::size_t>((c.pos + i) & (Stretch::kStep - 1));
            for (int j = 0; j < ch_; ++j)
            {
                a_[j][q] = x[j][i];
                x[j][i] = b_[j][q] * (g0_ + (g1_ - g0_) * (static_cast<float>(q + 1) * (1.0f / Stretch::kStep)));
            }
        }
    }

private:
    // Moved tones lose up to 5 dB in the stretching (their parts no longer add up as before). Slowly brought back to the loudness of the input
    void level(bool moved)
    {
        double in = 0, out = 0;
        for (int j = 0; j < ch_; ++j)
            for (int i = 0; i < Stretch::kStep; ++i)
            {
                in += static_cast<double>(a_[j][i]) * a_[j][i];
                out += static_cast<double>(b_[j][i]) * b_[j][i];
            }
        const double k = Stretch::kStep / (0.4 * rate_);
        in_ += (in - in_) * k;
        out_ += (out - out_) * k;
        g0_ = g1_;
        const double want = !moved || in_ < 1e-7 ? (moved ? g0_ : 1.0) : std::sqrt(std::min(4.0, std::max(0.7, in_ / (out_ + 1e-9))));
        g1_ += static_cast<float>((want - g1_) * std::min(1.0, k * 4));
    }
    double rate_, in_ = 0, out_ = 0;
    float g0_ = 1, g1_ = 1;
    int ch_;
    Stretch s_;
    float a_[kMaxChannels][Stretch::kStep] = {}, b_[kMaxChannels][Stretch::kStep] = {};
    float *pin_[kMaxChannels], *pout_[kMaxChannels];
};

} // namespace

std::unique_ptr<Effect> makePitchHq(double rate, int channels) { return std::make_unique<PitchHq>(rate, channels); }

} // namespace gmvfx
