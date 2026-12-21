// The smaller effects
#include "effect.h"

namespace gmvfx
{

namespace
{

float loudest(float* const* x, int channels, int i)
{
    float m = std::fabs(x[0][i]);
    if (channels > 1)
        m = std::max(m, std::fabs(x[1][i]));
    return m;
}

// ---------------------------------------------------------------------------------------------------------------------

class Gate : public Effect // Threshold, Range, Attack, Hold, Release
{
public:
    Gate(double rate, int channels) : rate_(rate), ch_(channels) {}
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            open_ = static_cast<float>(fromDb(c.p1[0]));
            close_ = open_ * 0.7f; // 3 dB lower, so that it doesn't chatter
            floor_ = static_cast<float>(fromDb(-c.p1[1]));
            up_ = timeFactor(c.p1[2], rate_);
            hold_ = static_cast<int>(c.p1[3] * rate_ / 1000);
            down_ = timeFactor(c.p1[4], rate_);
            fall_ = timeFactor(10, rate_);
        }
        for (int i = 0; i < c.n; ++i)
        {
            const float m = loudest(x, ch_, i);
            level_ = m > level_ ? m : quiet(level_ + fall_ * (m - level_));
            if (level_ >= open_)
            {
                on_ = true;
                left_ = hold_;
            }
            else if (on_ && level_ < close_ && --left_ < 0)
                on_ = false;
            const float aim = on_ ? 1.0f : floor_;
            gain_ += (aim > gain_ ? up_ : down_) * (aim - gain_);
            for (int j = 0; j < ch_; ++j)
                x[j][i] *= gain_;
        }
    }
    float meter() const override { return static_cast<float>(toDb(gain_)); }

private:
    double rate_;
    int ch_, hold_ = 0, left_ = 0;
    bool on_ = false;
    float open_ = 0, close_ = 0, floor_ = 0, up_ = 1, down_ = 1, fall_ = 1, level_ = 0, gain_ = 1e-4f;
};

// ---------------------------------------------------------------------------------------------------------------------

class Eq : public Effect // LowCut, HighCut, Low, Peak, PeakHz, PeakWidth, High
{
public:
    Eq(double rate, int channels) : rate_(rate), ch_(channels) {}
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            bool same = made_;
            for (int i = 0; i < 7; ++i)
            {
                same = same && last_[i] == c.p1[i];
                last_[i] = c.p1[i];
            }
            for (int i = 0; i < 5; ++i)
                w0_[i] = w1_[i];
            if (!same)
            {
                // The cut at the end of its range is off: as the corner moves there, the filter fades out
                w1_[0] = std::min(1.0f, std::max(0.0f, (c.p1[0] - 10) / 10));
                const float top = static_cast<float>(std::min(rate_ * 0.45, 24000.0));
                w1_[1] = std::min(1.0f, std::max(0.0f, (top - c.p1[1]) / (top * 0.1f)));
                w1_[2] = static_cast<float>(fromDb(c.p1[2])) - 1;
                w1_[3] = static_cast<float>(fromDb(c.p1[3])) - 1;
                w1_[4] = static_cast<float>(fromDb(c.p1[6])) - 1;
                if (!made_)
                    for (int i = 0; i < 5; ++i)
                        w0_[i] = w1_[i];
                made_ = true;
                const double wide = dexp2(c.p1[5] / 2), q = 1 / (wide - 1 / wide);
                for (int j = 0; j < ch_; ++j)
                {
                    f_[j][0].set(c.p1[0], 0.541196100146197, rate_); // Butterworth, 24 dB an octave
                    f_[j][1].set(c.p1[0], 1.306562964876377, rate_);
                    f_[j][2].set(c.p1[1], 0.541196100146197, rate_);
                    f_[j][3].set(c.p1[1], 1.306562964876377, rate_);
                    f_[j][4].set(250, 0.7, rate_);
                    f_[j][5].set(c.p1[4], q, rate_);
                    f_[j][6].set(3500, 0.7, rate_);
                }
            }
        }
        for (int i = 0; i < c.n; ++i)
        {
            const float t = static_cast<float>(c.k + i + 1) * (1.0f / kCell);
            float w[5];
            for (int q = 0; q < 5; ++q)
                w[q] = w0_[q] + (w1_[q] - w0_[q]) * t;
            for (int j = 0; j < ch_; ++j)
            {
                Svf* f = f_[j];
                float v = x[j][i];
                v += w[0] * (f[1].high(f[0].high(v)) - v);
                v += w[1] * (f[3].low(f[2].low(v)) - v);
                v += w[2] * f[4].low(v);
                v += w[3] * f[5].band(v);
                v += w[4] * f[6].high(v);
                x[j][i] = v;
            }
        }
    }

private:
    double rate_;
    int ch_;
    bool made_ = false;
    float last_[7] = {}, w0_[5] = {}, w1_[5] = {};
    Svf f_[kMaxChannels][7];
};

// ---------------------------------------------------------------------------------------------------------------------

class Compressor : public Effect // Threshold, Ratio, Attack, Release, Gain
{
public:
    Compressor(double rate, int channels) : rate_(rate), ch_(channels) {}
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            up_ = timeFactor(c.p1[2], rate_);
            down_ = timeFactor(c.p1[3], rate_);
            fall_ = timeFactor(8, rate_);
            // The gain is worked out once per cell from the level, and moves evenly
            from_ = to_;
            const double over = toDb(level_ + 1e-9) - c.p1[0], knee = 6;
            const double bend = over <= -knee ? 0 : over >= knee ? over : (over + knee) * (over + knee) / (4 * knee);
            reduce_ = static_cast<float>(bend * (1 / static_cast<double>(c.p1[1]) - 1));
            to_ = static_cast<float>(fromDb(reduce_ + c.p1[4]));
            if (!started_)
                from_ = to_;
            started_ = true;
        }
        for (int i = 0; i < c.n; ++i)
        {
            const float m = loudest(x, ch_, i);
            peak_ = m > peak_ ? m : quiet(peak_ + fall_ * (m - peak_));
            level_ = quiet(level_ + (peak_ > level_ ? up_ : down_) * (peak_ - level_));
            const float g = from_ + (to_ - from_) * (static_cast<float>(c.k + i + 1) * (1.0f / kCell));
            for (int j = 0; j < ch_; ++j)
                x[j][i] *= g;
        }
    }
    float meter() const override { return reduce_; }

private:
    double rate_;
    int ch_;
    bool started_ = false;
    float up_ = 1, down_ = 1, fall_ = 1, peak_ = 0, level_ = 0, from_ = 1, to_ = 1, reduce_ = 0;
};

// ---------------------------------------------------------------------------------------------------------------------

class Leveller : public Effect // Target, MostGain, Seconds, Threshold
{
public:
    Leveller(double rate, int channels) : rate_(rate), ch_(channels)
    {
        for (int j = 0; j < ch_; ++j)
            loudnessFilters(rate, a_[j], b_[j]);
        fast_ = timeFactor(300, rate);
    }
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            from_ = to_;
            const double now = -0.691 + 10 * dlog10(power_ + 1e-12);
            // Only while somebody speaks: pauses and noise don't pull the gain up
            if (now > c.p1[3])
            {
                const double aim = std::min<double>(c.p1[0] - now, c.p1[1]), t = c.p1[2];
                const double way = kCell / rate_ / (aim < db_ ? t * 0.4 : t); // down faster than up
                db_ += (aim - db_) * (1 - dexp(-way));
            }
            db_ = std::min<double>(db_, c.p1[1]);
            to_ = static_cast<float>(fromDb(db_));
        }
        for (int i = 0; i < c.n; ++i)
        {
            double sum = 0;
            for (int j = 0; j < ch_; ++j)
            {
                const double v = b_[j].tick(a_[j].tick(x[j][i]));
                sum += v * v;
            }
            power_ += fast_ * (sum - power_);
            if (power_ < 1e-20)
                power_ = 0;
            const float g = from_ + (to_ - from_) * (static_cast<float>(c.k + i + 1) * (1.0f / kCell));
            for (int j = 0; j < ch_; ++j)
                x[j][i] *= g;
        }
    }
    float meter() const override { return static_cast<float>(db_); }

private:
    double rate_;
    int ch_;
    Biquad a_[kMaxChannels], b_[kMaxChannels];
    double power_ = 0, db_ = 0;
    float fast_ = 1, from_ = 1, to_ = 1;
};

// ---------------------------------------------------------------------------------------------------------------------

class Distortion : public Effect // Drive, Hardness, Bias, HighCut, Gain
{
public:
    Distortion(double rate, int channels) : rate_(rate), ch_(channels) {}
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            pre0_ = pre1_;
            pre1_ = static_cast<float>(fromDb(c.p1[0]));
            post0_ = post1_;
            post1_ = static_cast<float>(fromDb(c.p1[4] - c.p1[0] * 0.5));
            if (!started_)
            {
                pre0_ = pre1_;
                post0_ = post1_;
                started_ = true;
            }
            for (int j = 0; j < ch_; ++j)
            {
                tone_[j].set(c.p1[3], 0.7071, rate_);
                dc_[j].set(20, 0.7071, rate_);
            }
        }
        for (int i = 0; i < c.n; ++i)
        {
            const float t = static_cast<float>(c.k + i + 1) * (1.0f / kCell);
            const float pre = pre0_ + (pre1_ - pre0_) * t, post = post0_ + (post1_ - post0_) * t;
            const float hard = c.at(1, i), bias = c.at(2, i) * 0.8f, rest = bend(bias, hard);
            for (int j = 0; j < ch_; ++j)
            {
                const float in = x[j][i] * pre + bias;
                // Between two samples as well, and the mean of both: less of the harsh mirror tones
                const float y = 0.5f * (bend((in + last_[j]) * 0.5f, hard) + bend(in, hard)) - rest;
                last_[j] = in;
                x[j][i] = dc_[j].high(tone_[j].low(y)) * post;
            }
        }
    }

private:
    static float bend(float v, float hard)
    {
        const float soft = v / std::sqrt(1 + v * v), clip = std::min(1.0f, std::max(-1.0f, v));
        return soft + (clip - soft) * hard;
    }
    double rate_;
    int ch_;
    bool started_ = false;
    float pre0_ = 1, pre1_ = 1, post0_ = 1, post1_ = 1, last_[kMaxChannels] = {};
    Svf tone_[kMaxChannels], dc_[kMaxChannels];
};

// ---------------------------------------------------------------------------------------------------------------------

class Crusher : public Effect // Bits, Rate
{
public:
    Crusher(double rate, int channels) : rate_(rate), ch_(channels) {}
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            step_ = static_cast<float>(dexp2(1 - c.p1[0]));
            pace_ = std::min(1.0f, static_cast<float>(c.p1[1] / rate_));
        }
        for (int i = 0; i < c.n; ++i)
        {
            phase_ += pace_;
            const bool take = phase_ >= 1;
            if (take)
                phase_ -= 1;
            for (int j = 0; j < ch_; ++j)
            {
                if (take)
                    held_[j] = static_cast<float>(floorD(x[j][i] / step_ + 0.5)) * step_;
                x[j][i] = held_[j];
            }
        }
    }

private:
    double rate_;
    int ch_;
    float step_ = 1, pace_ = 1, phase_ = 0, held_[kMaxChannels] = {};
};

// ---------------------------------------------------------------------------------------------------------------------

class RingMod : public Effect // Hz
{
public:
    RingMod(double rate, int channels) : rate_(rate), ch_(channels) {}
    void process(const Cell& c, float* const* x) override
    {
        for (int i = 0; i < c.n; ++i)
        {
            phase_ += c.at(0, i) / rate_;
            phase_ -= floorD(phase_);
            const float g = static_cast<float>(dsin(2 * kPi * phase_)) * 1.4142f; // as loud as before
            for (int j = 0; j < ch_; ++j)
                x[j][i] *= g;
        }
    }

private:
    double rate_, phase_ = 0;
    int ch_;
};

// ---------------------------------------------------------------------------------------------------------------------

class Vocoder : public Effect // Note, Noise, Formant, Release, Gain
{
public:
    static constexpr int kBands = 26, kFours = (kBands + 3) / 4;
    Vocoder(double rate, int channels) : rate_(rate), ch_(channels), noise_(77)
    {
        const double top = std::min(9000.0, rate * 0.42), low = 110;
        // Even on the scale of the ear (equivalent rectangular bandwidth)
        const double e0 = 21.4 * dlog10(1 + 0.00437 * low), e1 = 21.4 * dlog10(1 + 0.00437 * top);
        for (int b = 0; b < kBands; ++b)
            hz_[b] = (dexp2((e0 + (e1 - e0) * b / (kBands - 1)) / 21.4 * 3.321928094887362) - 1) / 0.00437;
        for (int b = 0; b < kBands; ++b)
        {
            const double lo = b > 0 ? hz_[b - 1] : hz_[0] * 0.8, hi = b + 1 < kBands ? hz_[b + 1] : hz_[b] * 1.12;
            q_[b] = hz_[b] / (hi - lo) * 1.4;
            for (int s = 0; s < 2; ++s)
                in_[b / 4][s].set(b % 4, hz_[b], q_[b], rate);
            airy_[b] = 0.6f * static_cast<float>(std::min(1.0, std::max(0.0, (hz_[b] - 3000) / 3000)));
            boost_[b] = 1 + 0.10f * static_cast<float>(b); // a saw wave gets weaker towards the top
        }
        attack_ = timeFactor(1.5, rate);
    }
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            release_ = timeFactor(c.p1[3], rate_);
            gain_ = static_cast<float>(fromDb(c.p1[4] + 20));
            const double up = semitones(c.p1[2]);
            if (up != shift_)
            {
                shift_ = up;
                for (int b = 0; b < kBands; ++b)
                    for (int s = 0; s < 2; ++s)
                        out_[b / 4][s].set(b % 4, hz_[b] * up, q_[b], rate_);
            }
        }
        for (int i = 0; i < c.n; ++i)
        {
            const float mono = ch_ > 1 ? 0.5f * (x[0][i] + x[1][i]) : x[0][i];
            const float step = c.at(0, i) / static_cast<float>(rate_);
            phase_ += step;
            if (phase_ >= 1)
                phase_ -= 1;
            phase2_ += step * 1.005f; // two saw waves a little apart sound fuller than one
            if (phase2_ >= 1)
                phase2_ -= 1;
            const float saw = (wave(phase_, step) + 0.6f * wave(phase2_, step)) * 0.9f, hiss = noise_.bipolar() * 1.5f;
            const float w = c.at(1, i), tone = 1 - w;
            float sum = 0;
            float each[4 * kFours];
            for (int f = 0; f < kFours; ++f)
            {
                const F4 v = abs4(in_[f][1].band(in_[f][0].band(F4(mono))));
                env_[f] = quiet4(env_[f] + above4(v, env_[f], F4(attack_), F4(release_)) * (v - env_[f]));
                const F4 a = F4::load(airy_ + 4 * f), carrier = F4(saw * tone) * (F4(1.0f) - a) + F4(hiss) * (F4(w) + F4(tone) * a);
                (out_[f][1].band(out_[f][0].band(carrier * env_[f])) * F4::load(boost_ + 4 * f)).store(each + 4 * f);
            }
            for (int b = 0; b < kBands; ++b)
                sum += each[b];
            sum *= gain_;
            for (int j = 0; j < ch_; ++j)
                x[j][i] = sum;
        }
    }

private:
    static float wave(float p, float step) // a saw without the harsh step (polyBLEP)
    {
        float v = 2 * p - 1;
        if (p < step)
        {
            const float t = p / step;
            v -= t + t - t * t - 1;
        }
        else if (p > 1 - step)
        {
            const float t = (p - 1) / step;
            v -= t * t + t + t + 1;
        }
        return v;
    }
    double rate_, shift_ = 0;
    int ch_;
    double hz_[kBands] = {}, q_[kBands] = {};
    Svf4 in_[kFours][2], out_[kFours][2];
    F4 env_[kFours];
    float airy_[4 * kFours] = {}, boost_[4 * kFours] = {};
    float attack_ = 1, release_ = 1, gain_ = 1, phase_ = 0, phase2_ = 0.37f;
    Random noise_;
};

// ---------------------------------------------------------------------------------------------------------------------

class Chorus : public Effect // Speed, Depth, Delay, Feedback, Voices
{
public:
    Chorus(double rate, int channels) : rate_(rate), ch_(channels)
    {
        for (int j = 0; j < ch_; ++j)
            ring_[j].resize(static_cast<std::size_t>(rate * 0.1) + 64);
    }
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            // A delay that moves changes the pitch while it does: at most by a quarter
            const float most = static_cast<float>(0.25 * 1000 * kCell / rate_);
            for (int q = 0; q < 2; ++q)
            {
                d0_[q] = c.pos < kCell ? c.p1[1 + q] : d1_[q];
                d1_[q] = d0_[q] + std::min(most, std::max(-most, c.p1[1 + q] - d0_[q]));
            }
        }
        for (int i = 0; i < c.n; ++i)
        {
            const std::int64_t now = c.pos + i;
            phase_ += c.at(0, i) / rate_;
            phase_ -= floorD(phase_);
            const float part = static_cast<float>(c.k + i + 1) * (1.0f / kCell);
            const float depth = d0_[0] + (d1_[0] - d0_[0]) * part, delay = d0_[1] + (d1_[1] - d0_[1]) * part, back = c.at(3, i), voices = c.at(4, i);
            const float w1 = std::min(1.0f, std::max(0.0f, voices - 1)), w2 = std::min(1.0f, std::max(0.0f, voices - 2));
            const float even = 1 / (1 + w1 + w2), louder = 1 + 0.3f * w1 + 0.12f * w2; // voices that are apart don't add up fully
            for (int j = 0; j < ch_; ++j)
            {
                float y = 0;
                for (int v = 0; v < 3; ++v)
                {
                    const float w = v == 0 ? 1.0f : v == 1 ? w1 : w2;
                    if (w <= 0)
                        continue;
                    const double sway = 0.5 + 0.5 * dsin(2 * kPi * (phase_ + v / 3.0 + j * 0.25));
                    y += w * ring_[j].cubic(static_cast<double>(now) - std::max(3.0, (delay * (1 + 0.27 * v) + depth * sway) * rate_ / 1000));
                }
                y *= even;
                ring_[j].at(now) = quiet(x[j][i] + back * y);
                x[j][i] = y * louder * (1 - 0.5f * std::fabs(back)); // (louder stays out of the feedback, which would grow for ever)
            }
        }
    }

private:
    double rate_, phase_ = 0;
    float d0_[2] = {}, d1_[2] = {}; // Depth and Delay on their way
    int ch_;
    Ring ring_[kMaxChannels];
};

// ---------------------------------------------------------------------------------------------------------------------

class Tremolo : public Effect // Speed, Depth
{
public:
    Tremolo(double rate, int channels) : rate_(rate), ch_(channels) {}
    void process(const Cell& c, float* const* x) override
    {
        for (int i = 0; i < c.n; ++i)
        {
            phase_ += c.at(0, i) / rate_;
            phase_ -= floorD(phase_);
            const float g = 1 - c.at(1, i) * static_cast<float>(0.5 - 0.5 * dcos(2 * kPi * phase_));
            for (int j = 0; j < ch_; ++j)
                x[j][i] *= g;
        }
    }

private:
    double rate_, phase_ = 0;
    int ch_;
};

// ---------------------------------------------------------------------------------------------------------------------

class Echo : public Effect // Delay, Feedback, HighCut, LowCut, Width
{
public:
    Echo(double rate, int channels) : rate_(rate), ch_(channels), step_(static_cast<float>(1 / (0.03 * rate)))
    {
        for (int j = 0; j < ch_; ++j)
            ring_[j].resize(static_cast<std::size_t>(rate * 2.01) + 64);
    }
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            const double d = std::max(3.0, static_cast<double>(c.p1[0]) * rate_ / 1000);
            for (int j = 0; j < ch_; ++j)
            {
                if (started_)
                    tap_[j].aim(d);
                else
                    tap_[j].jump(d);
                high_[j].set(c.p1[2], 0.6, rate_);
                low_[j].set(c.p1[3], 0.6, rate_);
            }
            started_ = true;
        }
        for (int i = 0; i < c.n; ++i)
        {
            const std::int64_t now = c.pos + i;
            const float back = c.at(1, i), wide = c.at(4, i);
            float y[kMaxChannels] = {};
            for (int j = 0; j < ch_; ++j)
                y[j] = low_[j].high(high_[j].low(tap_[j].read(ring_[j], now, step_)));
            for (int j = 0; j < ch_; ++j)
            {
                const int o = ch_ - 1 - j; // Width: the repeats jump from side to side
                const float in = j == 0 ? x[j][i] : x[j][i] * (1 - wide);
                ring_[j].at(now) = quiet(in + back * (y[j] + (y[o] - y[j]) * wide));
            }
            for (int j = 0; j < ch_; ++j)
                x[j][i] = y[j];
        }
    }

private:
    double rate_;
    int ch_;
    float step_;
    bool started_ = false;
    Ring ring_[kMaxChannels];
    Tap tap_[kMaxChannels];
    Svf high_[kMaxChannels], low_[kMaxChannels];
};

// ---------------------------------------------------------------------------------------------------------------------

class Reverb : public Effect // Seconds, Size, Delay, HighCut, LowCut, Width
{
public:
    static constexpr int kLines = 8;
    Reverb(double rate, int channels) : rate_(rate), ch_(channels), step_(static_cast<float>(1 / (0.05 * rate)))
    {
        in_.resize(static_cast<std::size_t>(rate * 0.21) + 64);
        for (int a = 0; a < 4; ++a)
            mix_[a].resize(static_cast<std::size_t>(rate * 0.015) + 64);
        for (int l = 0; l < kLines; ++l)
            line_[l].resize(static_cast<std::size_t>(rate * 0.16) + 64);
    }
    void process(const Cell& c, float* const* x) override
    {
        static const double kMs[kLines] = {29.7, 33.1, 37.7, 41.9, 47.3, 53.9, 61.7, 71.3};
        static const double kSpread[4] = {4.77, 3.59, 12.73, 9.31};
        if (c.k == 0)
        {
            const double size = 0.25 + 1.7 * c.p1[1], before = std::max(3.0, c.p1[2] * rate_ / 1000);
            for (int l = 0; l < kLines; ++l)
            {
                const double d = std::max(8.0, floorD(kMs[l] * size * rate_ / 1000));
                if (started_)
                    tap_[l].aim(d);
                else
                    tap_[l].jump(d);
                fade0_[l] = fade1_[l];
                fade1_[l] = static_cast<float>(dexp2(-9.965784284662087 * tap_[l].to / (c.p1[0] * rate_))); // -60 dB after so many seconds
                if (!started_)
                    fade0_[l] = fade1_[l];
                damp_[l].hz(c.p1[3], rate_);
            }
            if (started_)
                pre_.aim(before);
            else
                pre_.jump(before);
            low_.set(c.p1[4], 0.7071, rate_);
            const float f = fade1_[3];
            level0_ = level1_;
            level1_ = std::sqrt(1 - f * f) * 0.65f; // as loud for short and long times
            if (!started_)
                level0_ = level1_;
            started_ = true;
        }
        for (int i = 0; i < c.n; ++i)
        {
            const std::int64_t now = c.pos + i;
            const float t = static_cast<float>(c.k + i + 1) * (1.0f / kCell);
            in_.at(now) = low_.high(ch_ > 1 ? 0.5f * (x[0][i] + x[1][i]) : x[0][i]);
            float v = pre_.read(in_, now, step_);
            for (int a = 0; a < 4; ++a)
            {
                const auto d = static_cast<std::int64_t>(kSpread[a] * rate_ / 1000);
                const float old = mix_[a].at(now - d), in = v - 0.62f * old;
                mix_[a].at(now) = quiet(in);
                v = old + 0.62f * in;
            }
            float y[kLines], sum = 0;
            for (int l = 0; l < kLines; ++l)
            {
                y[l] = damp_[l].tick(tap_[l].read(line_[l], now, step_)) * (fade0_[l] + (fade1_[l] - fade0_[l]) * t);
                sum += y[l];
            }
            sum *= 2.0f / kLines;
            for (int l = 0; l < kLines; ++l)
                line_[l].at(now) = quiet((l & 1 ? -v : v) + y[l] - sum); // everything comes back spread over all lines
            const float g = level0_ + (level1_ - level0_) * t;
            const float a = (y[0] - y[1] + y[4] - y[5]) * g, b = (y[2] - y[3] + y[6] - y[7]) * g;
            if (ch_ > 1)
            {
                const float wide = c.at(5, i), mid = (a + b) * 0.7071f, w = 1 - wide;
                x[0][i] = mid * w + a * wide;
                x[1][i] = mid * w + b * wide;
            }
            else
                x[0][i] = (a + b) * 0.7071f;
        }
    }

private:
    double rate_;
    int ch_;
    float step_;
    bool started_ = false;
    Ring in_, mix_[4], line_[kLines];
    Tap pre_, tap_[kLines];
    OnePole damp_[kLines];
    Svf low_;
    float fade0_[kLines] = {}, fade1_[kLines] = {}, level0_ = 0, level1_ = 0;
};

// ---------------------------------------------------------------------------------------------------------------------

class Gain : public Effect // Gain
{
public:
    explicit Gain(int channels) : ch_(channels) {}
    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
        {
            from_ = static_cast<float>(fromDb(c.p0[0]));
            to_ = static_cast<float>(fromDb(c.p1[0]));
        }
        for (int i = 0; i < c.n; ++i)
        {
            const float g = from_ + (to_ - from_) * (static_cast<float>(c.k + i + 1) * (1.0f / kCell));
            for (int j = 0; j < ch_; ++j)
                x[j][i] *= g;
        }
    }

private:
    int ch_;
    float from_ = 1, to_ = 1;
};

} // namespace

std::unique_ptr<Effect> makeEffect(Type type, double rate, int channels)
{
    switch (type)
    {
    case Type::Pitch: return makePitch(rate, channels);
    case Type::PitchHq: return makePitchHq(rate, channels);
    case Type::Gate: return std::make_unique<Gate>(rate, channels);
    case Type::Denoise: return makeDenoise(rate, channels);
    case Type::Eq: return std::make_unique<Eq>(rate, channels);
    case Type::Compressor: return std::make_unique<Compressor>(rate, channels);
    case Type::Leveller: return std::make_unique<Leveller>(rate, channels);
    case Type::Distortion: return std::make_unique<Distortion>(rate, channels);
    case Type::Crusher: return std::make_unique<Crusher>(rate, channels);
    case Type::Ring: return std::make_unique<RingMod>(rate, channels);
    case Type::Vocoder: return std::make_unique<Vocoder>(rate, channels);
    case Type::Chorus: return std::make_unique<Chorus>(rate, channels);
    case Type::Tremolo: return std::make_unique<Tremolo>(rate, channels);
    case Type::Echo: return std::make_unique<Echo>(rate, channels);
    case Type::Reverb: return std::make_unique<Reverb>(rate, channels);
    case Type::Gain: return std::make_unique<Gain>(channels);
    case Type::End: break;
    }
    return nullptr;
}

} // namespace gmvfx
