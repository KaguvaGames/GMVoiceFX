// Takes noise away from a voice: RNNoise, a small neural network. It works at 48000 samples a second in frames of 480, so other rates are
// changed on the way in and out
#include "effect.h"

#define GMVOICEFX_NAMES_ONLY
#include "gmvoicefx_names.h"
#include "rnnoise/rnnoise.h"

extern "C" double gmvfx_sin(double x) { return gmvfx::dsin(x); }
extern "C" double gmvfx_cos(double x) { return gmvfx::dcos(x); }
extern "C" double gmvfx_log10(double x) { return gmvfx::dlog10(x); }

namespace gmvfx
{

namespace
{

class Denoise : public Effect
{
public:
    static constexpr int kFrame = 480;
    Denoise(double rate, int channels) : ratio_(48000 / rate), ch_(channels)
    {
        same_ = rate == 48000;
        up_.make(std::min(1.0, ratio_) * (same_ ? 1 : 0.95));
        down_.make(std::min(1.0, 1 / ratio_) * (same_ ? 1 : 0.95));
        for (int j = 0; j < ch_; ++j)
        {
            state_[j] = rnnoise_create(nullptr);
            in_[j].resize(static_cast<std::size_t>(rate * 0.06) + 256);
            fast_[j].resize(8192);
            clean_[j].resize(8192);
        }
        // Until a sample can come out: a frame must be full, the network answers one frame later, and changing the rate looks ahead
        const double wide = same_ ? 0 : Sinc::kHalf + 1;
        latency_ = static_cast<int>(floorD((2 * kFrame + wide) / ratio_ + wide + 1.999)) + kCell;
    }
    ~Denoise() override
    {
        for (int j = 0; j < ch_; ++j)
            rnnoise_destroy(state_[j]);
    }
    Denoise(const Denoise&) = delete;
    Denoise& operator=(const Denoise&) = delete;
    int latency() const override { return latency_; }
    float meter() const override { return speech_; }

    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            const std::int64_t have = c.pos; // samples before this cell
            const int reach = same_ ? 0 : Sinc::kHalf;
            for (;;)
            {
                const double at = static_cast<double>(made_) / ratio_;
                if (at + reach >= static_cast<double>(have))
                    break;
                for (int j = 0; j < ch_; ++j)
                    fast_[j].at(made_) = same_ ? in_[j].at(made_) : up_.read(at, [&](std::int64_t i) { return i < 0 ? 0.0f : in_[j].at(i); });
                if (++made_ % kFrame == 0)
                    frame();
            }
        }
        for (int i = 0; i < c.n; ++i)
        {
            const std::int64_t now = c.pos + i;
            const double at = static_cast<double>(now - latency_) * ratio_;
            for (int j = 0; j < ch_; ++j)
            {
                in_[j].at(now) = x[j][i];
                x[j][i] = at < 0 ? 0.0f : same_ ? clean_[j].at(static_cast<std::int64_t>(at)) : down_.read(at, [&](std::int64_t q) { return q < 0 ? 0.0f : clean_[j].at(q); });
            }
        }
    }

private:
    void frame()
    {
        float a[kFrame], b[kFrame];
        speech_ = 0;
        for (int j = 0; j < ch_; ++j)
        {
            for (int i = 0; i < kFrame; ++i)
                a[i] = fast_[j].at(made_ - kFrame + i) * 32768.0f;
            speech_ = std::max(speech_, rnnoise_process_frame(state_[j], b, a));
            for (int i = 0; i < kFrame; ++i) // it gives the frame before
                clean_[j].at(made_ - 2 * kFrame + i) = b[i] * (1.0f / 32768);
        }
    }
    double ratio_;
    int ch_, latency_ = 0;
    bool same_ = true;
    Sinc up_, down_;
    std::int64_t made_ = 0;
    float speech_ = 0;
    DenoiseState* state_[kMaxChannels] = {};
    Ring in_[kMaxChannels], fast_[kMaxChannels], clean_[kMaxChannels];
};

} // namespace

std::unique_ptr<Effect> makeDenoise(double rate, int channels) { return std::make_unique<Denoise>(rate, channels); }

void prepareDenoise()
{
    static bool done = false; // RNNoise fills its tables at the first frame, and that must not happen in two threads at once
    if (done)
        return;
    done = true;
    DenoiseState* s = rnnoise_create(nullptr);
    float a[480] = {}, b[480];
    rnnoise_process_frame(s, b, a);
    rnnoise_destroy(s);
}

} // namespace gmvfx
