// The quick pitch effect, for one voice: pitch and formants (the colour that makes a voice big or small) on their own, about 35 ms late.
//
// A voice is a row of pulses, one for each swing of the vocal cords, and each pulse rings with the formants of the mouth. The effect finds
// the pulses, cuts out a piece around each (two periods, faded at both ends), and puts the pieces down again in another rhythm: that is the
// new pitch, with the old formants. Playing each piece faster or slower moves the formants. Noise ("s", "f") keeps its rhythm.
// The method is known as TD-PSOLA (Moulines and Charpentier, 1990) and Lent's algorithm (1989).
#include "effect.h"

namespace gmvfx
{

// ---------------------------------------------------------------------------------------------------------------------
// The note of a voice
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
constexpr double kLowest = 65, kHighest = 620; // Hz
}

void NoteFinder::prepare(double rate)
{
    rate_ = rate;
    step_ = std::max(1, static_cast<int>(rate / 8000 + 0.2));
    longest_ = rate / kLowest;
    const int half = step_ * 2;
    kernel_.assign(static_cast<std::size_t>(2 * half + 1), 0.0f);
    double sum = 0;
    for (int i = -half; i <= half; ++i)
    {
        const double u = static_cast<double>(i) / (half + 1), y = i * 0.8 / step_;
        const double h = (0.5 + 0.5 * dcos(kPi * u)) * (i == 0 ? 1 : dsin(kPi * y) / (kPi * y));
        kernel_[static_cast<std::size_t>(i + half)] = static_cast<float>(h);
        sum += h;
    }
    for (float& k : kernel_)
        k = static_cast<float>(k / sum);
    full_.resize(kernel_.size() + 64);
    low_.resize(static_cast<std::size_t>(lowRate() * 0.2) + 64);
    score_.assign(static_cast<std::size_t>(lowRate() / kLowest) + 4, 0.0f);
    in_ = count_ = 0;
    wait_ = 0;
    last_ = 0;
}

void NoteFinder::push(const float* mono, int n)
{
    const auto size = static_cast<std::int64_t>(kernel_.size());
    for (int i = 0; i < n; ++i)
    {
        full_.at(in_) = mono[i];
        if (wait_ == 0)
        {
            float s = 0;
            for (std::int64_t k = 0; k < size; ++k)
                s += kernel_[static_cast<std::size_t>(k)] * (in_ - k >= 0 ? full_.at(in_ - k) : 0.0f);
            low_.at(count_++) = s;
        }
        wait_ = wait_ + 1 == step_ ? 0 : wait_ + 1;
        ++in_;
    }
}

double NoteFinder::find()
{
    const double fs = lowRate();
    const int shortest = std::max(3, static_cast<int>(fs / kHighest)), longest = static_cast<int>(fs / kLowest) + 1;
    const int window = static_cast<int>(fs * 0.015);
    if (count_ < window + longest + 2)
        return last_ = 0;
    const std::int64_t end = count_;
    float energy = 0;
    for (std::int64_t i = end - window; i < end; ++i)
        energy += low_.at(i) * low_.at(i);
    if (energy < static_cast<float>(window) * 1e-8f) // under -80 dB
        return last_ = 0;
    // How alike the newest part and the part before are, for each period: 1 = the same
    float back = energy, best = 0;
    for (int lag = 1; lag <= longest + 1; ++lag)
    {
        const float in = low_.at(end - window - lag), out = low_.at(end - lag);
        back += in * in - out * out;
        if (lag < shortest - 1)
            continue;
        float s = 0;
        for (std::int64_t i = end - window; i < end; ++i)
            s += low_.at(i) * low_.at(i - lag);
        const float r = 2 * s / (energy + std::max(back, 0.0f) + 1e-12f);
        score_[static_cast<std::size_t>(lag)] = r;
        if (lag >= shortest && lag <= longest)
            best = std::max(best, r);
    }
    if (best < (last_ > 0 ? 0.45f : 0.6f))
        return last_ = 0;
    // The shortest period that is nearly as good as the best: two periods look alike too. The note of a moment ago gets a small bonus
    const float need = best * 0.88f;
    for (int lag = shortest; lag <= longest; ++lag)
    {
        const float a = score_[static_cast<std::size_t>(lag - 1)], b = score_[static_cast<std::size_t>(lag)], c = score_[static_cast<std::size_t>(lag + 1)];
        if (b < a || b < c)
            continue;
        const bool near = last_ > 0 && std::fabs(lag * step_ - last_) < last_ * 0.15;
        if (b < (near ? best * 0.8f : need))
            continue;
        const float bend = a - 2 * b + c;
        const double top = lag + (bend < -1e-9f ? 0.5 * static_cast<double>((a - c) / bend) : 0.0);
        return last_ = top * step_;
    }
    return last_ = 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// The effect: Pitch, Formant, Melody, Note
// ---------------------------------------------------------------------------------------------------------------------

namespace
{

class Pitch : public Effect
{
public:
    Pitch(double rate, int channels) : rate_(rate), ch_(channels)
    {
        note_.prepare(rate);
        noise_ = rate * 0.005;
        longest_ = note_.longest() * 1.02;
        latency_ = static_cast<int>(longest_ * 2.05 + note_.delay() + 2 * kCell);
        for (int j = 0; j < ch_; ++j)
        {
            in_[j].resize(static_cast<std::size_t>(latency_ + longest_ * 6) + 256);
            out_[j].resize(static_cast<std::size_t>(longest_ * 8) + 256);
        }
        mark_ = {0, noise_, noise_, false};
        for (Mark& m : marks_)
            m = mark_;
        window_.resize(kWindow + 2);
        for (int i = 0; i < kWindow + 2; ++i)
            window_[static_cast<std::size_t>(i)] = static_cast<float>(0.5 + 0.5 * dcos(kPi * std::min(1.0, static_cast<double>(i) / kWindow)));
        look_ = std::max<std::int64_t>(1, static_cast<std::int64_t>(rate * 0.004 / kCell));
    }
    int latency() const override { return latency_; }
    float meter() const override { return period_ > 0 ? static_cast<float>(rate_ / period_) : 0.0f; }

    void process(const Cell& c, float* const* x) override
    {
        if (c.k == 0)
            prepareCell(c);
        for (int i = 0; i < c.n; ++i)
        {
            const std::int64_t now = c.pos + i;
            mono_[c.k + i] = ch_ > 1 ? 0.5f * (x[0][i] + x[1][i]) : x[0][i];
            for (int j = 0; j < ch_; ++j)
            {
                in_[j].at(now) = x[j][i];
                float& o = out_[j].at(now);
                x[j][i] = o;
                o = 0;
            }
        }
    }

private:
    struct Mark
    {
        double at, before, after; // samples; how far its piece reaches
        bool voiced;
    };
    static constexpr int kMarks = 64, kWindow = 1024;

    // Everything for the next kCell samples, with the sound up to here. So the size of the game's blocks changes nothing
    void prepareCell(const Cell& c)
    {
        const std::int64_t t = c.pos;
        if (t > start_)
            note_.push(mono_, kCell);
        else
            start_ = t;
        if ((t / kCell) % look_ == 0)
            period_ = note_.find();

        while (mark_.at + (period_ > 0 ? period_ : noise_) * 1.12 + (period_ > 0 ? period_ : noise_) <= static_cast<double>(t - note_.delay() - note_.step()))
            nextMark();

        const float up = c.p1[0], formant = c.p1[1], melody = c.p1[2], middle = c.p1[3];
        const double read = semitones(formant);
        for (;;)
        {
            // The mark that belongs to the next pulse
            const double source = next_ - latency_;
            const Mark* m = &marks_[static_cast<std::size_t>(count_ > 0 ? (count_ - 1) % kMarks : 0)];
            for (std::int64_t i = count_ - 1; i > 0 && i > count_ - kMarks; --i)
            {
                const Mark& before = marks_[static_cast<std::size_t>((i - 1) % kMarks)];
                if (std::fabs(before.at - source) > std::fabs(m->at - source))
                    break;
                m = &before;
            }
            // Pitch untouched: every pulse goes back exactly where it was
            const bool still = up == 0 && (melody == 1 || !m->voiced);
            if (still && std::fabs(m->at - source) < m->after * 0.3)
                next_ = m->at + latency_;
            const double most = latency_ - m->after - 2 * kCell; // no piece may begin in the past
            const double left = std::min(m->before / read, std::max(most, 32.0)), right = std::min(m->after / read, longest_ * 3);
            if (next_ - left >= static_cast<double>(t + kCell))
                return;
            double step = m->after;
            if (m->voiced)
            {
                double hz = rate_ / m->after;
                if (melody != 1)
                    hz = middle * dexp2(melody * dlog2(hz / middle));
                hz *= semitones(up);
                step = rate_ / std::min(std::max(hz, 25.0), 2400.0);
            }
            put(*m, left, right, read, static_cast<float>(std::sqrt(std::min(4.0, std::max(0.1, step * read / m->after)))), t);
            next_ += step;
        }
    }

    void nextMark()
    {
        Mark m;
        m.voiced = period_ > 0;
        const double step = m.voiced ? period_ : noise_;
        m.at = mark_.at + step;
        if (m.voiced)
        {
            const double thin = note_.step();
            const auto low = [&](double at) { return (at + note_.delay()) / thin; }; // place in the thinned-out sound
            const int half = std::max(4, static_cast<int>(period_ / thin * 0.5));
            const std::int64_t centre = static_cast<std::int64_t>(floorD(low(m.at) + 0.5));
            const std::int64_t last = note_.thin() - 1;
            if (!mark_.voiced)
            {
                // The voice begins: start on the strongest swing, where the vocal cords close
                std::int64_t top = centre;
                for (std::int64_t i = centre - half; i <= std::min(centre + half, last); ++i)
                    if (std::fabs(note_.at(i)) > std::fabs(note_.at(top)))
                        top = i;
                m.at = std::max(mark_.at + step * 0.5, static_cast<double>(top) * thin - note_.delay());
            }
            else
            {
                // The place that looks most like the last mark, with a slight pull to the strongest swing
                const std::int64_t old = static_cast<std::int64_t>(floorD(low(mark_.at) + 0.5));
                const int room = std::max(1, half / 5);
                float strongest = 1e-6f, score[64];
                for (std::int64_t i = centre - half; i <= std::min(centre + half, last); ++i)
                    strongest = std::max(strongest, std::fabs(note_.at(i)));
                int best = 0;
                float top = -10;
                for (int d = -room - 1; d <= room + 1 && d + room + 1 < 64; ++d)
                {
                    float s = 0, a = 1e-9f, b = 1e-9f;
                    for (int i = -half; i <= half; ++i)
                    {
                        const std::int64_t q = std::min(centre + d + i, last);
                        const float u = note_.at(old + i), v = note_.at(q);
                        s += u * v;
                        a += u * u;
                        b += v * v;
                    }
                    const float r = s / std::sqrt(a * b) + 0.08f * std::fabs(note_.at(std::min(centre + d, last))) / strongest;
                    score[d + room + 1] = r;
                    if (r > top && d >= -room && d <= room)
                    {
                        top = r;
                        best = d;
                    }
                }
                const float a = score[best + room], b = score[best + room + 1], e = score[best + room + 2], bend = a - 2 * b + e;
                const double part = bend < -1e-6f ? std::min(0.5, std::max(-0.5, 0.5 * static_cast<double>((a - e) / bend))) : 0.0;
                const double seen = (static_cast<double>(centre + best - old) + part) * thin;
                m.at = mark_.at + std::min(step * 1.12, std::max(step * 0.88, seen));
            }
        }
        m.before = m.at - mark_.at;
        m.after = step;
        if (count_ > 0) // now it is known how far the last one really reached
            marks_[static_cast<std::size_t>((count_ - 1) % kMarks)].after = m.before;
        mark_ = m;
        marks_[static_cast<std::size_t>(count_++ % kMarks)] = m;
    }

    void put(const Mark& m, double left, double right, double read, float gain, std::int64_t t)
    {
        const auto first = std::max(static_cast<std::int64_t>(floorD(next_ - left)) + 1, t), last = static_cast<std::int64_t>(floorD(next_ + right));
        for (std::int64_t i = first; i <= last; ++i)
        {
            const double d = static_cast<double>(i) - next_, part = (d < 0 ? -d / left : d / right) * kWindow;
            const auto w = static_cast<std::size_t>(part);
            const float f = static_cast<float>(part - static_cast<double>(w));
            const float g = (window_[w] + (window_[w + 1] - window_[w]) * f) * gain;
            const double from = m.at + d * read;
            if (from < static_cast<double>(start_))
                continue;
            for (int j = 0; j < ch_; ++j)
                out_[j].at(i) += in_[j].cubic(from) * g;
        }
    }

    double rate_, noise_ = 0, longest_ = 0, period_ = 0, next_ = 0;
    int ch_, latency_ = 0;
    std::int64_t look_ = 1, start_ = 0, count_ = 0;
    NoteFinder note_;
    Ring in_[kMaxChannels], out_[kMaxChannels];
    std::vector<float> window_;
    Mark mark_{}, marks_[kMarks];
    float mono_[kCell] = {};
};

} // namespace

std::unique_ptr<Effect> makePitch(double rate, int channels) { return std::make_unique<Pitch>(rate, channels); }

} // namespace gmvfx
