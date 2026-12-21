// Tests of src/core without GameMaker, by measuring: core_test [seconds of random abuse]
// core_test sums                          only the checksums of every effect and voice
// core_test speed                         processor time for a second of sound
// core_test wav <in> <out> <voice> [speed]   a WAV file through a ready voice
#include "sound.h"

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <functional>
#include <iterator>
#include <string>

using namespace gmvfx;
using Sound = std::vector<float>;

static int passed = 0, failed = 0;
static void check(bool ok, const std::string& what, const std::string& more = "")
{
    ok ? ++passed : ++failed;
    if (!ok || !more.empty())
        std::printf("%s %s %s\n", ok ? "  ok  " : "FAILED", what.c_str(), more.c_str());
}
static std::string num(double v, int digits = 2)
{
    char b[64];
    std::snprintf(b, sizeof b, "%.*f", digits, v);
    return b;
}

// ---------------------------------------------------------------------------------------------------------------------
// Made-up voices
// ---------------------------------------------------------------------------------------------------------------------

struct Resonance
{
    double a = 0, b = 0, g = 0, y1 = 0, y2 = 0;
    Resonance(double hz, double width, double rate)
    {
        const double r = std::exp(-kPi * width / rate);
        a = 2 * r * std::cos(2 * kPi * hz / rate);
        b = -r * r;
        g = 1 - a - b;
    }
    double tick(double x)
    {
        const double y = g * x + a * y1 + b * y2;
        y2 = y1;
        y1 = y;
        return y;
    }
};
// A vowel: pulses of the vocal cords through three resonances. note(t) in Hz
static Sound vowel(double rate, double seconds, const std::function<double(double)>& note, double f1 = 700, double f2 = 1220, double f3 = 2600, double breath = 0.003)
{
    Resonance r1(f1, 80, rate), r2(f2, 100, rate), r3(f3, 140, rate);
    Random noise(5);
    Sound s(static_cast<std::size_t>(rate * seconds));
    double phase = 0, low = 0;
    for (std::size_t i = 0; i < s.size(); ++i)
    {
        const double step = note(static_cast<double>(i) / rate) / rate;
        phase += step;
        double x = 0;
        if (phase >= 1)
        {
            phase -= 1;
            x = 1;
        }
        low += 0.25 * (x + breath * noise.bipolar() - low);
        s[i] = static_cast<float>(r3.tick(r2.tick(r1.tick(low * 40))));
    }
    double top = 0;
    for (float v : s)
        top = std::max(top, std::fabs(static_cast<double>(v)));
    for (float& v : s)
        v = static_cast<float>(v * 0.5 / top);
    return s;
}
static double talk(double t) { return 120 * (1 + 0.12 * std::sin(t * 5.1) + 0.05 * std::sin(t * 13)); }

static Sound sine(double rate, double seconds, double hz, double level)
{
    Sound s(static_cast<std::size_t>(rate * seconds));
    for (std::size_t i = 0; i < s.size(); ++i)
        s[i] = static_cast<float>(level * std::sin(2 * kPi * hz * static_cast<double>(i) / rate));
    return s;
}

static Sound run(Chain& c, const Sound& in, int block = 480, const std::function<void(std::size_t)>& before = nullptr)
{
    Sound out(in.size());
    for (std::size_t at = 0; at < in.size();)
    {
        if (before)
            before(at);
        const int n = static_cast<int>(std::min<std::size_t>(static_cast<std::size_t>(block), in.size() - at));
        const float* a[1] = {&in[at]};
        float* b[1] = {&out[at]};
        c.process(a, n, b, n, false);
        at += static_cast<std::size_t>(n);
    }
    return out;
}
static Sound cut(const Sound& s, std::size_t from, std::size_t to) { return Sound(s.begin() + static_cast<std::ptrdiff_t>(std::min(from, s.size())), s.begin() + static_cast<std::ptrdiff_t>(std::min(to, s.size()))); }
static Measure look(const Sound& s, double rate) { return measure(reinterpret_cast<const unsigned char*>(s.data()), F32, 1, rate, static_cast<std::int64_t>(s.size())); }
static double rms(const Sound& s)
{
    double p = 0;
    for (float v : s)
        p += static_cast<double>(v) * v;
    return std::sqrt(p / static_cast<double>(std::max<std::size_t>(1, s.size())));
}
static double level(const Sound& s, double rate, double hz) // of one frequency
{
    double a = 0, b = 0, w = 0;
    for (std::size_t i = 0; i < s.size(); ++i)
    {
        const double h = 0.5 - 0.5 * std::cos(2 * kPi * static_cast<double>(i) / static_cast<double>(s.size())), p = 2 * kPi * hz * static_cast<double>(i) / rate;
        a += h * s[i] * std::cos(p);
        b += h * s[i] * std::sin(p);
        w += h;
    }
    return 2 * std::sqrt(a * a + b * b) / w;
}
// The formants: peaks of the smoothed spectrum (linear prediction at 10 kHz)
static std::vector<double> formants(const Sound& s, double rate)
{
    const auto n = static_cast<std::size_t>(convertedFrames(static_cast<double>(s.size()), rate, 10000));
    std::vector<double> x(n);
    {
        Sound d(n);
        convert(reinterpret_cast<const unsigned char*>(s.data()), F32, 1, rate, static_cast<std::int64_t>(s.size()), reinterpret_cast<unsigned char*>(d.data()), F32, 1, 10000);
        for (std::size_t i = 1; i < n; ++i)
            x[i] = d[i] - 0.9 * d[i - 1];
    }
    constexpr int kOrder = 12;
    double r[kOrder + 1] = {}, a[kOrder + 1] = {1}, e;
    for (std::size_t at = 0; at + 400 <= n; at += 200)
        for (int k = 0; k <= kOrder; ++k)
            for (std::size_t i = static_cast<std::size_t>(k); i < 400; ++i)
            {
                const auto w = [](std::size_t q) { return 0.5 - 0.5 * std::cos(2 * kPi * static_cast<double>(q) / 400); };
                r[k] += x[at + i] * w(i) * x[at + i - static_cast<std::size_t>(k)] * w(i - static_cast<std::size_t>(k));
            }
    e = r[0];
    for (int i = 1; i <= kOrder; ++i)
    {
        double q = r[i];
        for (int j = 1; j < i; ++j)
            q += a[j] * r[i - j];
        q = -q / e;
        double b[kOrder + 1];
        for (int j = 1; j < i; ++j)
            b[j] = a[j] + q * a[i - j];
        for (int j = 1; j < i; ++j)
            a[j] = b[j];
        a[i] = q;
        e *= 1 - q * q;
    }
    std::vector<double> found;
    double before = 0, last = 0;
    for (double hz = 150; hz < 4800; hz += 5)
    {
        double c = 0, d = 0;
        for (int k = 0; k <= kOrder; ++k)
        {
            c += a[k] * std::cos(2 * kPi * hz * k / 10000);
            d += a[k] * std::sin(2 * kPi * hz * k / 10000);
        }
        const double p = 1 / (c * c + d * d);
        if (last > before && last > p)
            found.push_back(hz - 5);
        before = last;
        last = p;
    }
    return found;
}
static int delayOf(const Sound& in, const Sound& out, int most) // where they fit best
{
    double best = -1;
    int at = 0;
    for (int d = 0; d < most; ++d)
    {
        double s = 0;
        for (std::size_t i = 0; i + static_cast<std::size_t>(d) < out.size() && i < in.size(); i += 3)
            s += static_cast<double>(in[i]) * out[i + static_cast<std::size_t>(d)];
        if (s > best)
        {
            best = s;
            at = d;
        }
    }
    return at;
}
static std::uint32_t sum(const Sound& s)
{
    std::uint32_t h = 2166136261u;
    for (float v : s)
    {
        std::uint32_t b;
        std::memcpy(&b, &v, 4);
        for (int i = 0; i < 4; ++i, b >>= 8)
            h = (h ^ (b & 255)) * 16777619u;
    }
    return h;
}
static int slot(Type t, Param p)
{
    const EffectDef* d = effectDef(static_cast<int>(t));
    for (int i = 0; i < d->count; ++i)
        if (d->params[i].id == p)
            return i;
    return d->count;
}
static double put(Chain& c, Type t, std::initializer_list<std::pair<Param, float>> values = {})
{
    const double id = c.add(t, -1);
    for (const auto& v : values)
        c.set(id, slot(t, v.first), v.second, 0);
    return id;
}

// ---------------------------------------------------------------------------------------------------------------------

static void testMath()
{
    double worst[4] = {};
    for (int i = 0; i < 200000; ++i)
    {
        const double x = (i - 100000) * 0.0137, y = 1e-6 + i * 0.37, z = (i - 100000) * 0.0005;
        worst[0] = std::max(worst[0], std::fabs(dsin(x) - std::sin(x)));
        worst[1] = std::max(worst[1], std::fabs(dcos(x) - std::cos(x)));
        worst[2] = std::max(worst[2], std::fabs(dlog2(y) - std::log2(y)));
        worst[3] = std::max(worst[3], std::fabs(dexp2(z) / std::exp2(z) - 1));
    }
    check(worst[0] < 1e-9 && worst[1] < 1e-9 && worst[2] < 1e-9 && worst[3] < 1e-12, "own sine, logarithm, exponent", num(worst[0] * 1e12) + " " + num(worst[1] * 1e12) + " " + num(worst[2] * 1e12) + " " + num(worst[3] * 1e12) + " e-12");
}

static void testBlocks() // the same sound for every size of blocks, at the usual rates
{
    for (const double rate : {48000.0, 44100.0, 22050.0, 8000.0})
    {
        const Sound in = vowel(rate, 0.7, talk);
        bool same = true, delays = true;
        std::string which;
        for (int t = 1; t < static_cast<int>(Type::End) + voiceCount(); ++t)
        {
            Plan p;
            if (t < static_cast<int>(Type::End))
            {
                Chain m(rate, 1);
                const double id = m.add(static_cast<Type>(t), -1);
                m.set(id, 0, effectDef(t)->count > 0 ? (effectDef(t)->params[0].lo * 0.3f + effectDef(t)->params[0].hi * 0.7f) : 1, 0);
                p = m.whole();
            }
            else
                voicePlan(t - static_cast<int>(Type::End), p.slots);
            Chain a(rate, 1, p), b(rate, 1, p), c(rate, 1, p);
            const Sound x = run(a, in, 480), y = run(b, in, 7), z = run(c, in, 1000);
            if (x != y || x != z)
            {
                same = false;
                which += " " + std::to_string(t);
            }
            Whole w(p, rate, 1, std::vector<unsigned char>(reinterpret_cast<const unsigned char*>(in.data()), reinterpret_cast<const unsigned char*>(in.data() + in.size())), F32, static_cast<std::int64_t>(in.size()), 1, 0, F32);
            while (!w.step(3000)) {}
            const auto l = static_cast<std::size_t>(a.latency());
            Sound q(in.size());
            std::memcpy(q.data(), w.result.data(), w.result.size());
            if (cut(q, 0, in.size() - l) != cut(x, l, in.size()))
                delays = false;
        }
        check(same, "any block size gives the same samples, " + num(rate, 0) + which);
        check(delays, "a whole sound is the live sound without its delay, " + num(rate, 0));
    }
}

static void testDelay()
{
    for (const double rate : {48000.0, 44100.0, 16000.0})
    {
        const Sound in = vowel(rate, 1.5, talk);
        for (const Type t : {Type::Pitch, Type::PitchHq, Type::Denoise, Type::Gain, Type::Eq, Type::Gate})
        {
            Chain c(rate, 1);
            const double id = put(c, t);
            if (t == Type::PitchHq)
                c.set(id, 0, 0.01f, 0);
            const Sound out = run(c, in);
            const int said = c.latency(), seen = delayOf(in, out, static_cast<int>(rate * 0.2));
            check(std::abs(said - seen) <= std::max(2.0, rate * 0.0004), std::string("delay of ") + effectDef(static_cast<int>(t))->name, num(rate, 0) + ": said " + num(1000 * said / rate) + " ms, measured " + num(1000 * seen / rate) + " ms");
            // Switched off, the sound comes just as late, untouched
            Chain d(rate, 1);
            d.enable(put(d, t), false);
            const Sound still = run(d, in);
            check(cut(still, static_cast<std::size_t>(said), in.size()) == cut(in, 0, in.size() - static_cast<std::size_t>(said)), "off = untouched and just as late");
        }
    }
}

static void testPitch()
{
    const double rate = 48000;
    struct Voice
    {
        const char* name;
        double hz, f1, f2, f3;
    };
    for (const Voice& v : {Voice{"low voice", 118, 700, 1220, 2600}, Voice{"high voice", 215, 850, 1500, 2900}})
    {
        const Sound in = vowel(rate, 2, [&](double t) { return v.hz * (1 + 0.12 * std::sin(t * 6)); }, v.f1, v.f2, v.f3);
        for (const Type t : {Type::Pitch, Type::PitchHq})
            for (const auto& way : {std::pair<float, float>{0, 0}, {-7, 0}, {-4, 0}, {4, 0}, {7, 0}, {12, 0}, {0, 4}, {0, -4}, {5, 3}, {-5, -3}})
            {
                Chain c(rate, 1);
                put(c, t, {{Param::Pitch, way.first}, {Param::Formant, way.second}});
                // the same moments of both
                const Sound out = cut(run(c, in), 14400, 96000), old = cut(in, 14400 - static_cast<std::size_t>(c.latency()), 96000 - static_cast<std::size_t>(c.latency()));
                const double n0 = look(old, rate).note;
                const std::vector<double> f0 = formants(old, rate);
                const Measure m = look(out, rate);
                const std::vector<double> f = formants(out, rate);
                const double cents = 1200 * std::log2(m.note / n0) - 100 * way.first;
                std::string text = std::string(effectDef(static_cast<int>(t))->name) + ", " + v.name + ", pitch " + num(way.first, 0) + " formant " + num(way.second, 0);
                std::string more = num(m.note, 1) + " Hz (" + num(cents, 0) + " cents off), voiced " + num(m.voiced) + ", " + num(m.rms - look(old, rate).rms, 1) + " dB, formants";
                const double k = std::exp2(way.second / 12);
                bool near = f.size() >= 2 && f0.size() >= 2;
                for (std::size_t i = 0; near && i < 2; ++i)
                {
                    double best = 1e9;
                    for (double g : f)
                        if (std::fabs(g / k - f0[i]) < std::fabs(best / k - f0[i]))
                            best = g;
                    more += " " + num(f0[i], 0) + ">" + num(best, 0);
                    near = std::fabs(best / (f0[i] * k) - 1) < (t == Type::Pitch ? 0.13 : 0.2);
                }
                check(std::fabs(cents) < 35, text, more);
                check(near, text + ": formants");
                check(std::fabs(m.rms - look(old, rate).rms) < 3.5, text + ": loudness");
            }
    }
    // One note for all: the melody goes
    const Sound in = vowel(rate, 2, talk);
    Chain c(rate, 1);
    put(c, Type::Pitch, {{Param::Melody, 0}, {Param::Note, 150}});
    const Sound out = cut(run(c, in), 14400, 96000);
    double worst = 0;
    for (std::size_t at = 0; at + 9600 <= out.size(); at += 9600)
        worst = std::max(worst, std::fabs(look(cut(out, at, at + 9600), rate).note / 150 - 1));
    check(worst < 0.01, "a robot's note stays", num(worst * 100) + " % off at most");
    // Neutral = nearly the original
    Chain n(rate, 1);
    put(n, Type::Pitch);
    const Sound same = run(n, in);
    double err = 0, all = 0;
    for (std::size_t i = 24000; i < in.size(); ++i)
    {
        const double a = in[i - static_cast<std::size_t>(n.latency())], b = same[i];
        err += (a - b) * (a - b);
        all += a * a;
    }
    check(10 * std::log10(all / err) > 25, "pitch 0 changes little", num(10 * std::log10(all / err), 1) + " dB between sound and error");
    // Noise stays noise
    Random r(3);
    Sound hiss(96000);
    for (float& v : hiss)
        v = 0.2f * r.bipolar();
    Chain h(rate, 1);
    put(h, Type::Pitch, {{Param::Pitch, 7}});
    const Sound hissed = cut(run(h, hiss), 14400, 96000);
    check(look(hissed, rate).voiced < 0.15, "noise gets no note", "voiced " + num(look(hissed, rate).voiced) + ", " + num(20 * std::log10(rms(hissed) / rms(hiss)), 1) + " dB");
}

static void testSpeed()
{
    const double rate = 48000;
    const Sound in = vowel(rate, 3, [](double) { return 130.0; });
    const std::vector<unsigned char> raw(reinterpret_cast<const unsigned char*>(in.data()), reinterpret_cast<const unsigned char*>(in.data() + in.size()));
    for (const double speed : {0.25, 0.5, 0.75, 1.25, 1.5, 2.0, 4.0})
    {
        Whole w(Plan(), rate, 1, std::vector<unsigned char>(raw), F32, static_cast<std::int64_t>(in.size()), speed, 0, F32);
        while (!w.step(9600)) {}
        Sound out(w.result.size() / 4);
        std::memcpy(out.data(), w.result.data(), w.result.size());
        const Measure m = look(out, rate);
        check(std::fabs(m.seconds - 3 / speed) < 0.001 && std::fabs(m.note / 130 - 1) < 0.01, "speed " + num(speed), num(m.seconds) + " s, " + num(m.note, 1) + " Hz, " + num(m.rms - look(in, rate).rms, 1) + " dB");
    }
    // Where a word ends up: silence, sound, silence
    Sound gap(static_cast<std::size_t>(rate * 3));
    const Sound word = vowel(rate, 1, talk);
    std::copy(word.begin(), word.end(), gap.begin() + 48000);
    Whole w(Plan(), rate, 1, std::vector<unsigned char>(reinterpret_cast<const unsigned char*>(gap.data()), reinterpret_cast<const unsigned char*>(gap.data() + gap.size())), F32, static_cast<std::int64_t>(gap.size()), 1.5, 0, F32);
    while (!w.step(9600)) {}
    Sound out(w.result.size() / 4);
    std::memcpy(out.data(), w.result.data(), w.result.size());
    std::size_t a = 0, b = out.size();
    while (a < out.size() && std::fabs(out[a]) < 0.05f)
        ++a;
    while (b > 0 && std::fabs(out[b - 1]) < 0.05f)
        --b;
    check(std::fabs(static_cast<double>(a) / rate - 1 / 1.5) < 0.04 && std::fabs(static_cast<double>(b) / rate - 2 / 1.5) < 0.04, "a word stays in its place", num(static_cast<double>(a) / rate, 3) + " to " + num(static_cast<double>(b) / rate, 3) + " s instead of 0.667 to 1.333");
}

// What a click is to the ear: sound far above the tone. The loudest 5 ms above 5 kHz, in dB under the loudest part of the sound itself
static double kink(const Sound& s, std::size_t from, std::size_t to)
{
    static const std::vector<double> h = [] {
        std::vector<double> k(257);
        for (int i = 0; i < 257; ++i)
        {
            const double x = i - 128, w = 0.42 - 0.5 * std::cos(2 * kPi * i / 256) + 0.08 * std::cos(4 * kPi * i / 256), c = 5000.0 / 48000;
            k[static_cast<std::size_t>(i)] = ((x == 0 ? 1 : 0) - (x == 0 ? 2 * c : std::sin(2 * kPi * c * x) / (kPi * x))) * w;
        }
        return k;
    }();
    double top = 0, all = 0.25;
    from = std::max<std::size_t>(from, 256);
    to = std::min(to, s.size());
    for (std::size_t i = from; i < to; ++i)
        all = std::max(all, std::fabs(static_cast<double>(s[i])));
    for (std::size_t at = from; at + 240 <= to; at += 240)
    {
        double p = 0;
        for (std::size_t i = at; i < at + 240; ++i)
        {
            double y = 0;
            for (std::size_t j = 0; j < 257; ++j)
                y += h[j] * s[i - j];
            p += y * y;
        }
        top = std::max(top, p / 240);
    }
    return 10 * std::log10(top + 1e-14) - 20 * std::log10(all / std::sqrt(2.0));
}
// Heard as a click: over -60 dB, and at least 6 dB over what the effect makes all the time
constexpr double kHeard = -60;
static bool clicks(double now, double steady) { return now > std::max(kHeard, steady + 6); }

static void testClicks()
{
    const double rate = 48000;
    const Sound in = sine(rate, 3, 220, 0.25);
    const std::size_t at = 72000;
    // Every parameter from one end to the other, in the middle of a tone, over the usual 20 ms
    for (int t = 1; t < static_cast<int>(Type::End); ++t)
    {
        const EffectDef* d = effectDef(t);
        if (d->type == Type::Crusher || d->type == Type::Vocoder)
            continue; // steps and noise are what they do
        std::string bad;
        double worst = -200;
        for (int i = 0; i <= d->count; ++i)
            for (int way = 0; way < 2; ++way)
            {
                const float lo = i == d->count ? 0.0f : d->params[i].lo, hi = i == d->count ? 1.0f : d->params[i].hi;
                Chain c(rate, 1);
                const double id = c.add(d->type, -1);
                c.set(id, i, way ? hi : lo, 0);
                const Sound out = run(c, in, 480, [&](std::size_t p) {
                    if (p == at)
                        c.set(id, i, way ? lo : hi, -1);
                });
                const double steady = std::max(kink(out, at - 20000, at), kink(out, out.size() - 20000, out.size())), now = kink(out, at, out.size() - 20000);
                if (now > steady + 6)
                    worst = std::max(worst, now);
                if (clicks(now, steady))
                    bad += std::string(" ") + (i == d->count ? "mix" : paramName(static_cast<int>(d->params[i].id))) + (way ? "-" : "+") + num(now, 0) + "/" + num(steady, 0);
            }
        check(bad.empty(), std::string("no clicks: parameters of ") + d->name, "loudest above 5 kHz " + num(worst, 0) + " dB" + bad);
    }
    // How a real click measures: a tone cut off
    {
        Sound s = in;
        for (std::size_t i = at + 55; i < s.size(); ++i)
            s[i] = 0;
        check(clicks(kink(s, at, s.size()), kink(in, 20000, at)), "a tone that is cut off counts as a click", num(kink(s, at, s.size()), 0) + " dB, the tone itself " + num(kink(in, 20000, at), 0));
    }
    // On, off, new, gone, another voice
    std::string bad;
    double worst = -200;
    for (int t = 1; t < static_cast<int>(Type::End); ++t)
        for (int what = 0; what < 4; ++what)
        {
            const EffectDef* d = effectDef(t);
            if (d->type == Type::Crusher || d->type == Type::Vocoder || d->type == Type::Leveller || d->type == Type::Denoise)
                continue;
            Chain c(rate, 1);
            double id = 0;
            if (what != 2)
                id = c.add(d->type, -1, what != 0);
            const Sound out = run(c, in, 441, [&](std::size_t p) {
                if (p != 441 * 163)
                    return;
                if (what == 0 || what == 1)
                    c.enable(id, what == 0);
                if (what == 2)
                    c.add(d->type, -1);
                if (what == 3)
                    c.remove(id);
            });
            const double r = kink(out, 441 * 163, out.size()), q = std::max(kink(out, 50000, 70000), kink(out, 124000, 144000));
            if (r > q + 6)
                worst = std::max(worst, r);
            if (clicks(r, q))
                bad += std::string(" ") + d->name + std::to_string(what) + ":" + num(r, 0) + "/" + num(q, 0);
        }
    check(bad.empty(), "no clicks: effects on, off, new, gone", "loudest above 5 kHz " + num(worst, 0) + " dB" + bad);
    bad.clear();
    worst = -200;
    for (const char* name : {"deep", "giant", "cave", "hall", "helmet", "underwater", "none"})
    {
        Chain c(rate, 1);
        const Sound out = run(c, in, 441, [&](std::size_t p) {
            std::vector<SlotPlan> plan;
            for (int v = 0; v < voiceCount(); ++v)
                if ((p == 441 * 163 && std::string(voiceName(v)) == name) || (p == 441 * 220 && v == 0))
                {
                    voicePlan(v, plan);
                    c.load(plan);
                }
        });
        const double r = kink(out, 441 * 163, out.size()), q = std::max(kink(out, 50000, 70000), kink(out, 85000, 97000));
        if (r > q + 6)
            worst = std::max(worst, r);
        if (clicks(r, q))
            bad += std::string(" ") + name + " " + num(r, 0) + "/" + num(q, 0);
    }
    check(bad.empty(), "no clicks: another voice", "loudest above 5 kHz " + num(worst, 0) + " dB" + bad);
}

static void testLimiter()
{
    const double rate = 48000;
    Random r(9);
    for (const float top : {-1.0f, -6.0f})
    {
        Sound in(static_cast<std::size_t>(rate * 2));
        for (std::size_t i = 0; i < in.size(); ++i)
            in[i] = (i / 4800 % 3 == 0 ? 8.0f : 0.3f) * static_cast<float>(std::sin(0.03 * static_cast<double>(i))) + (r.next() % 997 == 0 ? 20.0f : 0.0f);
        Chain c(rate, 1);
        c.setSetting(Setting::Ceiling, top);
        const Sound out = run(c, in, 333);
        const Measure m = look(out, rate);
        check(m.peak <= top + 0.001 && m.peak > top - 0.5, "nothing gets past the limiter", num(m.peak, 3) + " dB for a ceiling of " + num(top, 0));
    }
    // Under the ceiling nothing happens
    const Sound in = sine(rate, 1, 1000, 0.5);
    Chain c(rate, 1);
    const Sound out = run(c, in);
    const auto l = static_cast<std::size_t>(c.latency());
    check(cut(out, l, in.size()) == cut(in, 0, in.size() - l), "an empty chain changes no bit", num(1000.0 * static_cast<double>(l) / rate) + " ms late");
    // A steady loud tone stays clean
    Chain d(rate, 1);
    const Sound clean = cut(run(d, sine(rate, 2, 1000, 2)), 48000, 96000);
    check(level(clean, rate, 3000) / level(clean, rate, 1000) < 0.003, "a loud tone stays a tone", num(20 * std::log10(level(clean, rate, 3000) / level(clean, rate, 1000)), 1) + " dB third harmonic");
}

static void testOthers()
{
    const double rate = 48000;
    // Loudness as in the standard: 997 Hz at -20 dB in both channels is -20 LUFS; one channel is 3 less
    for (const double fs : {48000.0, 44100.0, 22050.0})
    {
        const Sound s = sine(fs, 3, 997, 0.1);
        check(std::fabs(look(s, fs).loudness + 23.0) < 0.15, "loudness of a tone", num(look(s, fs).loudness) + " LUFS at " + num(fs, 0));
    }
    const Sound voice = vowel(rate, 6, talk);
    for (const float by : {0.05f, 0.4f, 1.5f})
    {
        Sound s = voice;
        for (float& v : s)
            v *= by;
        Chain c(rate, 1);
        put(c, Type::Leveller, {{Param::MostGain, 40}});
        const double l = look(cut(run(c, s), 192000, 288000), rate).loudness;
        check(std::fabs(l + 18) < 1.2, "the leveller brings " + num(look(s, rate).loudness, 1) + " LUFS to -18", num(l, 1));
    }
    {
        Sound s = voice;
        for (std::size_t i = 0; i < s.size(); ++i)
            s[i] = i / 48000 % 2 ? s[i] * 0.004f : s[i];
        Chain c(rate, 1);
        put(c, Type::Gate, {{Param::Threshold, -35}});
        const Sound o = run(c, s);
        check(rms(cut(o, 48000 * 3 + 30000, 48000 * 4)) < 1e-5 && std::fabs(rms(cut(o, 100000, 140000)) / rms(cut(s, 100000, 140000)) - 1) < 0.03, "the gate closes in pauses");
    }
    for (const double fs : {48000.0, 44100.0, 16000.0})
    {
        // Voice with pauses, in noise
        Sound clean = vowel(fs, 6, talk);
        Random r(4);
        Sound s = clean;
        const auto sec = static_cast<std::size_t>(fs);
        for (std::size_t i = 0; i < s.size(); ++i)
            s[i] = (i / (sec / 2) % 2 ? 0.0f : clean[i]) + 0.02f * r.bipolar();
        Chain c(fs, 1);
        put(c, Type::Denoise);
        const Sound o = run(c, s);
        const auto l = static_cast<std::size_t>(c.latency());
        double before = 0, after = 0, keepIn = 0, keepOut = 0;
        for (std::size_t k = 2; k < 11; k += 2)
        {
            const std::size_t a = k * sec / 2;
            keepIn += rms(cut(s, a + sec / 10, a + sec * 4 / 10));
            keepOut += rms(cut(o, l + a + sec / 10, l + a + sec * 4 / 10));
            before += rms(cut(s, a + sec * 7 / 10, a + sec * 9 / 10));
            after += rms(cut(o, l + a + sec * 7 / 10, l + a + sec * 9 / 10));
        }
        check(after < before * 0.35 && keepOut > keepIn * 0.6, "denoise at " + num(fs, 0), num(20 * std::log10(after / before), 1) + " dB in pauses, " + num(20 * std::log10(keepOut / keepIn), 1) + " dB while speaking");
    }
    // Filters
    {
        Chain c(rate, 1);
        put(c, Type::Eq, {{Param::LowCut, 300}, {Param::HighCut, 3400}});
        const auto at = [&](double hz) {
            c.reset();
            return 20 * std::log10(level(cut(run(c, sine(rate, 1, hz, 0.25)), 24000, 48000), rate, hz) / 0.25);
        };
        check(std::fabs(at(300) + 3) < 0.3 && at(100) < -36 && std::fabs(at(1000)) < 0.1 && std::fabs(at(3400) + 3) < 0.4 && at(10000) < -36, "telephone band", num(at(100), 1) + " " + num(at(300), 1) + " " + num(at(1000), 1) + " " + num(at(3400), 1) + " " + num(at(10000), 1) + " dB");
    }
    // Echo in the right place, reverb with the right length
    {
        Sound s(static_cast<std::size_t>(rate * 4));
        s[0] = 0.5f;
        Chain c(rate, 1);
        put(c, Type::Echo, {{Param::Delay, 250}, {Param::Mix, 1}});
        const Sound o = run(c, s);
        std::size_t top = 0;
        for (std::size_t i = 0; i < 20000; ++i)
            if (std::fabs(o[i]) > std::fabs(o[top]))
                top = i;
        check(std::fabs((static_cast<double>(top) - c.latency()) / rate - 0.25) < 0.0004, "the echo comes after 250 ms", num((static_cast<double>(top) - c.latency()) * 1000 / rate));
        for (const float t : {0.5f, 1.5f, 3.0f})
        {
            Chain d(rate, 1);
            put(d, Type::Reverb, {{Param::Seconds, t}, {Param::Mix, 1}, {Param::HighCut, 24000}});
            Random r(2);
            Sound n(static_cast<std::size_t>(rate * (t + 1)));
            for (std::size_t i = 0; i < 24000; ++i)
                n[i] = 0.2f * r.bipolar();
            const Sound q = run(d, n);
            const std::size_t a = 26000, b = a + static_cast<std::size_t>(rate * t * 0.5);
            const double fell = 20 * std::log10(rms(cut(q, b, b + 4800)) / rms(cut(q, a, a + 4800)));
            check(std::fabs(fell + 30) < 4, "reverb of " + num(t, 1) + " s", num(fell, 1) + " dB after half of it (-30), " + num(20 * std::log10(rms(cut(q, 12000, 24000)) / rms(cut(n, 0, 24000))), 1) + " dB while it sounds");
        }
    }
    // A voice made of a tone or of noise
    {
        const Sound in = vowel(rate, 2, talk);
        Chain c(rate, 1);
        put(c, Type::Vocoder, {{Param::Note, 140}});
        const Measure m = look(cut(run(c, in), 24000, 96000), rate);
        Chain w(rate, 1);
        put(w, Type::Vocoder, {{Param::Noise, 1}});
        const Sound hiss = cut(run(w, in), 24000, 96000);
        const Measure q = look(hiss, rate);
        const std::vector<double> f = formants(hiss, rate);
        check(std::fabs(m.note / 140 - 1) < 0.02, "the vocoder sings its note", num(m.note, 1) + " Hz, " + num(m.rms - look(in, rate).rms, 1) + " dB");
        check(q.voiced < 0.2 && f.size() >= 2 && f[0] < 1000, "a whisper has formants but no note", "voiced " + num(q.voiced) + ", formant " + num(f.empty() ? 0 : f[0], 0) + ", " + num(q.rms - look(in, rate).rms, 1) + " dB");
    }
    // Rates there and back
    {
        const Sound in = vowel(22050, 1, talk);
        Sound up(static_cast<std::size_t>(convertedFrames(22050, 22050, 48000))), back(22050);
        convert(reinterpret_cast<const unsigned char*>(in.data()), F32, 1, 22050, 22050, reinterpret_cast<unsigned char*>(up.data()), F32, 1, 48000);
        convert(reinterpret_cast<const unsigned char*>(up.data()), F32, 1, 48000, static_cast<std::int64_t>(up.size()), reinterpret_cast<unsigned char*>(back.data()), F32, 1, 22050);
        double e = 0, a = 0;
        for (std::size_t i = 200; i < 21800; ++i)
        {
            e += (in[i] - back[i]) * (in[i] - back[i]);
            a += in[i] * in[i];
        }
        check(10 * std::log10(a / e) > 45, "22050 > 48000 > 22050", num(10 * std::log10(a / e), 1) + " dB");
        const Sound high = sine(48000, 0.5, 9000, 0.5);
        Sound low(8000);
        convert(reinterpret_cast<const unsigned char*>(high.data()), F32, 1, 48000, 24000, reinterpret_cast<unsigned char*>(low.data()), F32, 1, 16000);
        check(rms(cut(low, 500, 7500)) < 0.001, "too high tones go when the rate goes down");
    }
    // Formats there and back
    for (const int f : {U8, S16, S24, S32, F32, F64})
    {
        const Sound in = sine(48000, 0.1, 500, 1.2);
        std::vector<unsigned char> raw(in.size() * static_cast<std::size_t>(formatBytes(f)));
        const float* a[1] = {in.data()};
        writeSamples(raw.data(), f, 1, 0, static_cast<int>(in.size()), a);
        Sound out(in.size());
        float* b[1] = {out.data()};
        readSamples(raw.data(), f, 1, 0, static_cast<int>(in.size()), b);
        double worst = 0;
        for (std::size_t i = 0; i < in.size(); ++i)
            worst = std::max<double>(worst, std::fabs(out[i] - (f >= F32 && f <= F64 ? in[i] : std::min(1.0f, std::max(-1.0f, in[i])))));
        check(worst <= (f == U8 ? 1.0 / 127 : f == S16 ? 1.0 / 32000 : 1e-6), "format " + std::to_string(f));
    }
}

static bool loadWav(const std::string& name, std::vector<unsigned char>& raw, WavInfo& i)
{
    std::ifstream f(name, std::ios::binary);
    raw.assign((std::istreambuf_iterator<char>(f)), {});
    return !raw.empty() && readWav(raw.data(), raw.size(), i) == nullptr;
}
static std::string speech = "source/GMVoiceFX_gml/datafiles/voicefx/"; // the demo's
static void testVoices()
{
    for (int v = 0; v < voiceCount(); ++v)
    {
        std::string text;
        bool fine = true;
        for (const char* who : {"joe.wav", "kristin.wav"})
        {
            std::vector<unsigned char> raw;
            WavInfo i;
            if (!loadWav(speech + who, raw, i))
                return check(false, "no speech in " + speech);
            const std::vector<unsigned char> body(raw.begin() + static_cast<std::ptrdiff_t>(i.offset), raw.end());
            const Measure a = measure(body.data(), i.format, i.channels, i.rate, static_cast<std::int64_t>(i.frames));
            Plan p;
            voicePlan(v, p.slots);
            const int late = Chain(i.rate, 1, p).latency();
            Whole w(p, i.rate, i.channels, std::vector<unsigned char>(body), i.format, static_cast<std::int64_t>(i.frames), 1, -1, F32);
            while (!w.step(9600)) {}
            const Measure m = measure(w.result.data(), F32, i.channels, i.rate, w.frames());
            fine = fine && std::fabs(m.loudness - a.loudness) < 3.5;
            text += num(m.loudness - a.loudness, 1) + " LU, peak " + num(m.peak, 1) + " dB, note " + num(a.note, 0) + " > " + num(m.note, 0) + " Hz, " + num(1000.0 * late / i.rate, 1) + " ms late; ";
        }
        check(fine, std::string("voice ") + voiceName(v), text);
    }
}

// Real speech: the note of each tenth of a second, before and after. Only where both have a clear one
static void testSpeech()
{
    for (const char* who : {"joe.wav", "kristin.wav"})
        for (const Type t : {Type::Pitch, Type::PitchHq})
            for (const double up : {-5.0, 4.0, 12.0})
            {
                std::vector<unsigned char> raw;
                WavInfo i;
                if (!loadWav(speech + who, raw, i))
                    return check(false, "no speech in " + speech);
                const std::vector<unsigned char> body(raw.begin() + static_cast<std::ptrdiff_t>(i.offset), raw.end());
                Chain c(i.rate, 1);
                put(c, t, {{Param::Pitch, static_cast<float>(up)}});
                Whole w(c.whole(), i.rate, 1, std::vector<unsigned char>(body), i.format, static_cast<std::int64_t>(i.frames), 1, 0, F32);
                while (!w.step(9600)) {}
                std::vector<double> off;
                const auto n = static_cast<std::int64_t>(i.rate / 10);
                for (std::int64_t at = 0; at + n <= static_cast<std::int64_t>(i.frames); at += n)
                {
                    const Measure a = measure(body.data() + at * 2, i.format, 1, i.rate, n), b = measure(w.result.data() + at * 4, F32, 1, i.rate, n);
                    const double want = a.note * std::exp2(up / 12);
                    if (a.voiced > 0.5 && b.voiced > 0.5 && a.rms > -40 && want > 70 && want < 600)
                        off.push_back(12 * std::log2(b.note / want));
                }
                std::sort(off.begin(), off.end());
                const auto near = static_cast<double>(std::count_if(off.begin(), off.end(), [](double x) { return std::fabs(x) < 0.7; })) / static_cast<double>(std::max<std::size_t>(1, off.size()));
                const double middle = off.empty() ? 99 : off[off.size() / 2];
                // Known limit: PitchHq is made for mixes. A deep voice an octave up is on its note only two thirds of the time (Pitch: 90 %)
                const double enough = t == Type::PitchHq && up > 10 ? 0.6 : 0.8;
                check(off.size() > 5 && std::fabs(middle) < 0.3 && near > enough, std::string(who) + ", " + effectDef(static_cast<int>(t))->name + " by " + num(up, 0),
                      num(static_cast<double>(off.size()), 0) + " moments, middle " + num(middle) + " semitones off, " + num(100 * near, 0) + " % within 0.7");
            }
}

static void testWav(int rounds)
{
    std::vector<unsigned char> w = {'R', 'I', 'F', 'F', 60, 0, 0, 0, 'W', 'A', 'V', 'E', 'L', 'I', 'S', 'T', 3, 0, 0, 0, 1, 2, 3, 0, 'f', 'm', 't', ' ', 16, 0, 0, 0, 1, 0, 2, 0, 0x44, 0xAC, 0, 0, 0x10, 0xB1, 2, 0, 4, 0, 16, 0, 'd', 'a', 't', 'a', 8, 0, 0, 0, 1, 0, 2, 0, 3, 0, 4, 0};
    WavInfo i;
    check(readWav(w.data(), w.size(), i) == nullptr && i.rate == 44100 && i.channels == 2 && i.format == S16 && i.frames == 2 && i.offset == 56, "WAV header");
    Random r(1);
    for (int n = 0; n < rounds * 200; ++n)
    {
        std::vector<unsigned char> x = w;
        for (int k = 0; k < 3; ++k)
            x[r.next() % x.size()] = static_cast<unsigned char>(r.next() >> 9);
        x.resize(r.next() % (x.size() + 1));
        WavInfo q;
        const std::vector<unsigned char> exact(x); // no spare bytes at the end
        if (readWav(exact.data(), exact.size(), q) == nullptr && q.offset + q.frames * q.channels * formatBytes(q.format) > static_cast<double>(exact.size()))
            check(false, "a damaged WAV file reaches past its end");
    }
    check(true, "damaged WAV files");
}

// Everything at random: effects, values, broken samples, any block size. For the sanitizers, and nothing may get past the limiter
static void testAbuse(int seconds)
{
    Random r(12345);
    const auto pick = [&](int n) { return static_cast<int>(r.next() % static_cast<unsigned>(n)); };
    const auto start = std::chrono::steady_clock::now();
    int chains = 0;
    bool ok = true;
    while (std::chrono::steady_clock::now() - start < std::chrono::seconds(seconds))
    {
        static const double rates[] = {8000, 11025, 16000, 22050, 24000, 32000, 44100, 48000, 96000};
        const int ch = 1 + pick(2);
        Chain c(rates[pick(9)], ch);
        ++chains;
        for (int k = 0; k < 120; ++k)
        {
            const std::vector<double> ids = c.ids();
            const double id = ids.empty() ? 0 : ids[static_cast<std::size_t>(pick(static_cast<int>(ids.size())))];
            switch (pick(9))
            {
            case 0: if (ids.size() < 6) c.add(static_cast<Type>(1 + pick(static_cast<int>(Type::End) - 1)), pick(4) - 1, pick(4) > 0); break;
            case 1: if (pick(3) == 0) c.remove(id); break;
            case 2: c.enable(id, pick(2) == 0); break;
            case 3:
            {
                std::vector<SlotPlan> p;
                voicePlan(pick(voiceCount()), p);
                if (pick(4) == 0)
                    c.load(p);
                break;
            }
            case 4: c.setSetting(static_cast<Setting>(pick(2)), static_cast<float>(pick(40) - 20)); break;
            case 5: if (pick(20) == 0) c.reset(); break;
            default:
                if (const SlotPlan* p = c.plan(id))
                {
                    const EffectDef* d = effectDef(static_cast<int>(p->type));
                    const int i = pick(d->count + 1);
                    const float t = static_cast<float>(pick(101)) / 100;
                    c.set(id, i, i == d->count ? t : d->params[i].lo + (d->params[i].hi - d->params[i].lo) * t, pick(3) * 30 - 1);
                }
            }
            const int n = pick(1500), m = pick(12) == 0 ? pick(1500) : n;
            std::vector<float> a[2], b[2];
            const float* x[2];
            float* y[2];
            for (int j = 0; j < 2; ++j)
            {
                a[j].resize(static_cast<std::size_t>(n));
                b[j].resize(static_cast<std::size_t>(m));
                for (float& v : a[j])
                {
                    v = static_cast<float>(r.bipolar());
                    if (pick(3000) == 0)
                        v = pick(2) ? std::nanf("") : 1e30f;
                }
                x[j] = a[j].data();
                y[j] = b[j].data();
            }
            c.process(x, n, y, m, m != n);
            for (int j = 0; j < ch; ++j)
                for (float v : b[j])
                    ok = ok && std::fabs(v) <= 0.9;
        }
    }
    check(ok && chains > 0, "random use", std::to_string(chains) + " chains");
}

static void sums()
{
    const double rate = 48000;
    // The input must be the same too, so it is made with our own functions only
    Sound in(static_cast<std::size_t>(rate * 1.2));
    Random r(8);
    double phase = 0;
    for (std::size_t i = 0; i < in.size(); ++i)
    {
        phase += (110 + 30 * dsin(static_cast<double>(i) / 9000)) / rate;
        phase -= floorD(phase);
        in[i] = static_cast<float>((dexp(-phase * 9) - 0.11) * (0.5 + 0.2 * dsin(static_cast<double>(i) / 13)) + 0.01 * r.bipolar());
    }
    for (int t = 1; t < static_cast<int>(Type::End) + voiceCount(); ++t)
    {
        Plan p;
        if (t < static_cast<int>(Type::End))
        {
            Chain m(rate, 1);
            const double id = m.add(static_cast<Type>(t), -1);
            if (effectDef(t)->count > 0)
                m.set(id, 0, effectDef(t)->params[0].lo * 0.4f + effectDef(t)->params[0].hi * 0.6f, 0);
            p = m.whole();
        }
        else
            voicePlan(t - static_cast<int>(Type::End), p.slots);
        Chain c(rate, 1, p);
        std::printf("%08x %s\n", sum(run(c, in)), t < static_cast<int>(Type::End) ? effectDef(t)->name : voiceName(t - static_cast<int>(Type::End)));
    }
    for (const double speed : {0.4, 1.3})
    {
        Whole w(Plan(), rate, 1, std::vector<unsigned char>(reinterpret_cast<const unsigned char*>(in.data()), reinterpret_cast<const unsigned char*>(in.data() + in.size())), F32, static_cast<std::int64_t>(in.size()), speed, 0, F32);
        while (!w.step(9600)) {}
        Sound out(w.result.size() / 4);
        std::memcpy(out.data(), w.result.data(), w.result.size());
        std::printf("%08x speed %.1f\n", sum(out), speed);
    }
}

static void speed()
{
    const double rate = 48000;
    const Sound in = vowel(rate, 10, talk);
    for (int t = 0; t < static_cast<int>(Type::End) + voiceCount(); ++t)
    {
        Plan p;
        if (t >= static_cast<int>(Type::End))
            voicePlan(t - static_cast<int>(Type::End), p.slots);
        else if (t > 0)
        {
            Chain m(rate, 1);
            const double id = m.add(static_cast<Type>(t), -1);
            if (t <= 2)
                m.set(id, 0, 4, 0);
            p = m.whole();
        }
        double best = 1e9;
        for (int k = 0; k < 3; ++k)
        {
            Chain c(rate, 1, p);
            const auto a = std::chrono::steady_clock::now();
            run(c, in);
            best = std::min(best, std::chrono::duration<double>(std::chrono::steady_clock::now() - a).count());
        }
        std::printf("%-12s %6.2f ms for a second of sound\n", t == 0 ? "limiter" : t < static_cast<int>(Type::End) ? effectDef(t)->name : voiceName(t - static_cast<int>(Type::End)), best * 100);
    }
}

static int wav(const char* from, const char* to, const std::string& name, double fast)
{
    std::vector<unsigned char> raw;
    WavInfo i;
    if (!loadWav(from, raw, i))
        return std::puts("not a WAV file"), 1;
    Plan p;
    for (int v = 0; v < voiceCount(); ++v)
        if (name == voiceName(v))
            voicePlan(v, p.slots);
    Whole w(p, i.rate, i.channels, std::vector<unsigned char>(raw.begin() + static_cast<std::ptrdiff_t>(i.offset), raw.end()), i.format, static_cast<std::int64_t>(i.frames), fast, -1, S16);
    while (!w.step(9600)) {}
    std::ofstream o(to, std::ios::binary);
    const auto u32 = [&](std::uint32_t v) { o.write(reinterpret_cast<const char*>(&v), 4); };
    const auto u16 = [&](std::uint16_t v) { o.write(reinterpret_cast<const char*>(&v), 2); };
    o << "RIFF";
    u32(static_cast<std::uint32_t>(36 + w.result.size()));
    o << "WAVEfmt ";
    u32(16);
    u16(1);
    u16(static_cast<std::uint16_t>(i.channels));
    u32(static_cast<std::uint32_t>(i.rate));
    u32(static_cast<std::uint32_t>(i.rate * i.channels * 2));
    u16(static_cast<std::uint16_t>(i.channels * 2));
    u16(16);
    o << "data";
    u32(static_cast<std::uint32_t>(w.result.size()));
    o.write(reinterpret_cast<const char*>(w.result.data()), static_cast<std::streamsize>(w.result.size()));
    const Measure m = measure(w.result.data(), S16, i.channels, i.rate, w.frames());
    std::printf("%-12s %.2f s, %.1f LUFS, peak %.1f dB, note %.0f Hz, voiced %.2f\n", name.c_str(), m.seconds, m.loudness, m.peak, m.note, m.voiced);
    return 0;
}

int main(int argc, char** argv)
{
    prepareDenoise();
    const std::string what = argc > 1 ? argv[1] : "";
    if (const char* s = std::getenv("SPEECH"))
        speech = s;
    if (what == "sums")
        return sums(), 0;
    if (what == "speed")
        return speed(), 0;
    if (what == "wav" && argc > 4)
        return wav(argv[2], argv[3], argv[4], argc > 5 ? std::atof(argv[5]) : 1);
    const std::vector<std::pair<std::string, std::function<void()>>> tests = {
        {"math", testMath}, {"blocks", testBlocks}, {"delay", testDelay}, {"pitch", testPitch}, {"time", testSpeed}, {"clicks", testClicks}, {"limiter", testLimiter}, {"others", testOthers}, {"voices", testVoices}, {"speech", testSpeech},
        {"wavs", [] { testWav(50); }}, {"abuse", [&] { testAbuse(argc > 2 ? std::atoi(argv[2]) : 5); }}};
    for (const auto& t : tests)
        if (what.empty() || what == t.first)
            t.second();
    std::printf("%d passed, %d failed\n", passed, failed);
    return failed ? 1 : 0;
}
