#include "sound.h"

namespace gmvfx
{

int formatBytes(int format)
{
    switch (format)
    {
    case U8: return 1;
    case S16: return 2;
    case S24: return 3;
    case S32: case F32: return 4;
    case F64: return 8;
    default: return 0;
    }
}

void readSamples(const unsigned char* p, int format, int channels, std::int64_t first, int n, float* const* out)
{
    const int size = formatBytes(format);
    p += first * channels * size;
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < channels; ++j, p += size)
        {
            float v = 0;
            switch (format)
            {
            case U8: v = static_cast<float>(*p - 128) * (1.0f / 128); break;
            case S16:
            {
                std::int16_t s;
                std::memcpy(&s, p, 2);
                v = static_cast<float>(s) * (1.0f / 32768);
                break;
            }
            case S24: v = static_cast<float>(static_cast<std::int32_t>((static_cast<std::uint32_t>(p[0]) << 8) | (static_cast<std::uint32_t>(p[1]) << 16) | (static_cast<std::uint32_t>(p[2]) << 24))) * (1.0f / 2147483648.0f); break;
            case S32:
            {
                std::int32_t s;
                std::memcpy(&s, p, 4);
                v = static_cast<float>(s) * (1.0f / 2147483648.0f);
                break;
            }
            case F32: std::memcpy(&v, p, 4); break;
            case F64:
            {
                double d;
                std::memcpy(&d, p, 8);
                v = d > -1e6 && d < 1e6 ? static_cast<float>(d) : 0.0f;
                break;
            }
            default: break;
            }
            out[j][i] = v > -1e6f && v < 1e6f ? v : 0.0f; // no NaN, no infinity
        }
}

namespace
{
// Rounded to the nearest step, and never past the end of the range
double whole(float v, double scale)
{
    const double x = floorD(static_cast<double>(v) * scale + 0.5);
    return std::min(scale - 1, std::max(-scale, x));
}
} // namespace

void writeSamples(unsigned char* p, int format, int channels, std::int64_t first, int n, const float* const* in)
{
    const int size = formatBytes(format);
    p += first * channels * size;
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < channels; ++j, p += size)
        {
            const float v = in[j][i];
            switch (format)
            {
            case U8: *p = static_cast<unsigned char>(whole(v, 128) + 128); break;
            case S16:
            {
                const auto s = static_cast<std::int16_t>(whole(v, 32768));
                std::memcpy(p, &s, 2);
                break;
            }
            case S24:
            {
                const auto s = static_cast<std::uint32_t>(static_cast<std::int32_t>(whole(v, 8388608)));
                p[0] = static_cast<unsigned char>(s & 255);
                p[1] = static_cast<unsigned char>((s >> 8) & 255);
                p[2] = static_cast<unsigned char>((s >> 16) & 255);
                break;
            }
            case S32:
            {
                const auto s = static_cast<std::int32_t>(whole(v, 2147483648.0));
                std::memcpy(p, &s, 4);
                break;
            }
            case F32: std::memcpy(p, &v, 4); break;
            case F64:
            {
                const double d = v;
                std::memcpy(p, &d, 8);
                break;
            }
            default: break;
            }
        }
}

const char* readWav(const unsigned char* p, std::size_t n, WavInfo& w)
{
    const auto u16 = [p](std::size_t at) { return static_cast<unsigned>(p[at] | (p[at + 1] << 8)); };
    const auto u32 = [p](std::size_t at) { return static_cast<std::uint32_t>(p[at]) | (static_cast<std::uint32_t>(p[at + 1]) << 8) | (static_cast<std::uint32_t>(p[at + 2]) << 16) | (static_cast<std::uint32_t>(p[at + 3]) << 24); };
    if (n < 12 || std::memcmp(p, "RIFF", 4) != 0 || std::memcmp(p + 8, "WAVE", 4) != 0)
        return "this is not a WAV file";
    unsigned align = 0;
    for (std::size_t at = 12; at + 8 <= n;)
    {
        const std::size_t size = u32(at + 4), body = at + 8, room = n - body;
        if (std::memcmp(p + at, "fmt ", 4) == 0)
        {
            if (size < 16 || room < 16)
                return "the WAV file is damaged";
            unsigned kind = u16(body);
            const unsigned bits = u16(body + 14);
            if (kind == 0xFFFE && size >= 26 && room >= 26)
                kind = u16(body + 24);
            w.channels = static_cast<int>(u16(body + 2));
            const std::uint32_t rate = u32(body + 4);
            w.rate = rate <= 1000000 ? static_cast<int>(rate) : 0;
            w.format = kind == 1 ? (bits == 8 ? U8 : bits == 16 ? S16 : bits == 24 ? S24 : bits == 32 ? S32 : 0) : kind == 3 ? (bits == 32 ? F32 : bits == 64 ? F64 : 0) : 0;
            if (w.format == 0)
                return "WAV files must hold plain samples (PCM of 8, 16, 24 or 32 bits, or floats)";
            align = static_cast<unsigned>(w.channels * formatBytes(w.format));
            if (w.channels < 1 || w.channels > 64 || w.rate < 1)
                return "the WAV file is damaged";
        }
        else if (std::memcmp(p + at, "data", 4) == 0)
        {
            if (align == 0)
                return "the WAV file is damaged";
            w.offset = static_cast<double>(body);
            w.frames = static_cast<double>(std::min(size, room) / align); // files that were cut short keep what they have
            return nullptr;
        }
        if (size >= room)
            break;
        at = body + size + (size & 1);
    }
    return "the WAV file holds no sound";
}

// ---------------------------------------------------------------------------------------------------------------------

double convertedFrames(double frames, double fromRate, double toRate) { return fromRate == toRate ? frames : floorD(frames * toRate / fromRate + 0.5); }

namespace
{
// channels of a sound -> `to` channels, block by block
struct Reader
{
    const unsigned char* p;
    int format, channels, to;
    std::int64_t frames;
    float a[2][256];
    std::int64_t at = -1;
    float get(int j, std::int64_t i)
    {
        if (i < 0 || i >= frames)
            return 0;
        const std::int64_t block = i / 256;
        if (block != at)
        {
            at = block;
            float *x[2] = {a[0], a[1]};
            const int n = static_cast<int>(std::min<std::int64_t>(256, frames - block * 256));
            if (channels <= 2)
                readSamples(p, format, channels, block * 256, n, x);
            else // the first two of many
                for (int k = 0; k < n; ++k)
                {
                    const unsigned char* q = p + (block * 256 + k) * channels * formatBytes(format);
                    float *y[2] = {&a[0][k], &a[1][k]};
                    readSamples(q, format, 2, 0, 1, y);
                }
            if (channels == 1)
                std::copy(a[0], a[0] + n, a[1]);
            else if (to == 1)
                for (int k = 0; k < n; ++k)
                    a[0][k] = 0.5f * (a[0][k] + a[1][k]);
        }
        return a[j][i & 255];
    }
};
} // namespace

void convert(const unsigned char* from, int fromFormat, int fromChannels, double fromRate, std::int64_t frames, unsigned char* to, int toFormat, int toChannels, double toRate)
{
    Reader r[2] = {{from, fromFormat, fromChannels, toChannels, frames, {}, -1}, {from, fromFormat, fromChannels, toChannels, frames, {}, -1}};
    const double ratio = fromRate / toRate;
    const auto total = static_cast<std::int64_t>(convertedFrames(static_cast<double>(frames), fromRate, toRate));
    Sinc s;
    const double wide = std::max(1.0, ratio); // going down: the filter gets longer
    if (ratio != 1)
        s.make(ratio > 1 ? 0.95 : 0.95);
    for (std::int64_t i = 0; i < total; ++i)
    {
        float v[2] = {};
        const float* x[2] = {&v[0], &v[1]};
        for (int j = 0; j < toChannels; ++j)
        {
            if (ratio == 1)
                v[j] = r[j].get(j, i);
            else if (ratio < 1)
                v[j] = s.read(static_cast<double>(i) * ratio, [&](std::int64_t k) { return r[j].get(j, k); });
            else
            {
                // The windowed sinc, stretched over more samples
                const double at = static_cast<double>(i) * ratio;
                const auto a = static_cast<std::int64_t>(floorD(at - Sinc::kHalf * wide)) + 1, b = static_cast<std::int64_t>(floorD(at + Sinc::kHalf * wide));
                double sum = 0, weight = 0;
                for (std::int64_t k = a; k <= b; ++k)
                {
                    const double u = (static_cast<double>(k) - at) / wide, w = u / Sinc::kHalf, y = u * 0.95;
                    const double h = (0.42 + 0.5 * dcos(kPi * w) + 0.08 * dcos(2 * kPi * w)) * (y > -1e-9 && y < 1e-9 ? 1 : dsin(kPi * y) / (kPi * y));
                    sum += h * r[j].get(j, k);
                    weight += h;
                }
                v[j] = static_cast<float>(sum / weight);
            }
        }
        writeSamples(to, toFormat, toChannels, i, 1, x);
    }
}

// ---------------------------------------------------------------------------------------------------------------------

Measure measure(const unsigned char* p, int format, int channels, double rate, std::int64_t frames)
{
    Measure m;
    m.seconds = static_cast<double>(frames) / rate;
    float a[2][256], mono[256];
    float *x[2] = {a[0], a[1]};
    Biquad f[2], g[2];
    for (int j = 0; j < channels; ++j)
        loudnessFilters(rate, f[j], g[j]);
    NoteFinder note;
    note.prepare(rate);
    std::vector<double> parts; // power of each 100 ms, weighted
    std::vector<float> notes;
    double peak = 0, power = 0, part = 0;
    const auto tenth = std::max<std::int64_t>(1, static_cast<std::int64_t>(rate / 10));
    std::int64_t inPart = 0, looks = 0;
    for (std::int64_t at = 0; at < frames; at += 256)
    {
        const int n = static_cast<int>(std::min<std::int64_t>(256, frames - at));
        readSamples(p, format, channels, at, n, x);
        for (int i = 0; i < n; ++i)
        {
            mono[i] = channels > 1 ? 0.5f * (a[0][i] + a[1][i]) : a[0][i];
            for (int j = 0; j < channels; ++j)
            {
                const double v = a[j][i], w = g[j].tick(f[j].tick(v));
                peak = std::max(peak, std::fabs(v));
                m.clipped += std::fabs(v) >= 0.99996 ? 1 : 0;
                power += v * v;
                part += w * w;
            }
            if (++inPart == tenth)
            {
                parts.push_back(part / static_cast<double>(tenth));
                part = 0;
                inPart = 0;
            }
        }
        note.push(mono, n);
        const double period = note.find();
        ++looks;
        if (period > 0)
            notes.push_back(static_cast<float>(rate / period));
    }
    if (frames <= 0)
        return m;
    m.peak = std::max(-120.0, toDb(peak));
    m.rms = std::max(-120.0, 0.5 * toDb(power / static_cast<double>(frames * channels)));
    // ITU-R BS.1770-4: blocks of 400 ms, without the silent ones
    std::vector<double> blocks;
    for (std::size_t i = 0; i + 4 <= parts.size(); ++i)
        blocks.push_back((parts[i] + parts[i + 1] + parts[i + 2] + parts[i + 3]) / 4);
    if (blocks.empty()) // too short: all of it
    {
        for (const double q : parts)
            part += q * static_cast<double>(tenth);
        blocks.push_back(part / static_cast<double>(frames));
    }
    const auto lufs = [](double z) { return -0.691 + 10 * dlog10(z); };
    double gate = -70;
    for (int round = 0; round < 2; ++round)
    {
        double sum = 0;
        int n = 0;
        for (const double z : blocks)
            if (z > 0 && lufs(z) > gate)
            {
                sum += z;
                ++n;
            }
        if (n == 0)
            break;
        m.loudness = std::max(-120.0, lufs(sum / n));
        gate = std::max(-70.0, m.loudness - 10);
    }
    m.voiced = static_cast<double>(notes.size()) / static_cast<double>(std::max<std::int64_t>(1, looks));
    if (!notes.empty())
    {
        std::nth_element(notes.begin(), notes.begin() + static_cast<std::ptrdiff_t>(notes.size() / 2), notes.end());
        m.note = notes[notes.size() / 2];
    }
    return m;
}

// ---------------------------------------------------------------------------------------------------------------------

Whole::Whole(const Plan& plan, double rate, int channels, std::vector<unsigned char>&& sound, int format, std::int64_t frames, double speed, double tail, int outFormat)
    : chain_(rate, channels, plan), sound_(std::move(sound)), format_(format), out_(outFormat), count_(frames), speed_(speed)
{
    total_ = static_cast<std::int64_t>(floorD(static_cast<double>(frames) / speed + 0.5)) + static_cast<std::int64_t>((tail < 0 ? chain_.tail() : tail) * rate);
    result.resize(static_cast<std::size_t>(total_ * channels * formatBytes(outFormat)));
}

bool Whole::step(int frames)
{
    constexpr int kBlock = 256;
    const int ch = chain_.channels();
    std::vector<float> in[kMaxChannels];
    float out[kMaxChannels][kBlock];
    while (frames > 0 && done_ < total_)
    {
        const std::int64_t to = static_cast<std::int64_t>(floorD(static_cast<double>(made_ + kBlock) * speed_ + 0.5));
        const int n = static_cast<int>(to - in_);
        const float* x[kMaxChannels] = {};
        float *z[kMaxChannels] = {}, *y[kMaxChannels] = {};
        for (int j = 0; j < ch; ++j)
        {
            in[j].assign(static_cast<std::size_t>(n) + 1, 0.0f);
            z[j] = in[j].data();
            x[j] = z[j];
            y[j] = out[j];
        }
        const int real = static_cast<int>(std::max<std::int64_t>(0, std::min<std::int64_t>(n, count_ - in_)));
        if (real > 0)
            readSamples(sound_.data(), format_, ch, in_, real, z);
        chain_.process(x, n, y, kBlock, speed_ != 1);
        if (made_ == 0)
            skip_ = chain_.latency(speed_);
        in_ = to;
        const std::int64_t first = made_ - skip_; // where this block belongs
        made_ += kBlock;
        const int a = static_cast<int>(std::max<std::int64_t>(0, std::min<std::int64_t>(kBlock, -first))), b = static_cast<int>(std::min<std::int64_t>(kBlock, total_ - first));
        if (b > a)
        {
            for (int j = 0; j < ch; ++j)
                y[j] = out[j] + a;
            writeSamples(result.data(), out_, ch, first + a, b - a, y);
            done_ = first + b;
        }
        frames -= kBlock;
    }
    return done_ >= total_;
}

} // namespace gmvfx
