// Samples in memory: formats, WAV files, the sample rate, how loud and how high a sound is, and a whole sound through a chain
#pragma once
#include "chain.h"

namespace gmvfx
{

// GameMaker's own numbers (buffer_u8, buffer_s16, buffer_s32, buffer_f32, buffer_f64), and one for WAV files of 24 bits
enum Format : int
{
    U8 = 1, S16 = 4, S32 = 6, F32 = 8, F64 = 9, S24 = 124
};
int formatBytes(int format); // 0 = none of them
// Interleaved samples to channels and back. `first` in frames from p
void readSamples(const unsigned char* p, int format, int channels, std::int64_t first, int n, float* const* out);
void writeSamples(unsigned char* p, int format, int channels, std::int64_t first, int n, const float* const* in);

struct WavInfo
{
    int format = 0, channels = 0, rate = 0;
    double frames = 0, offset = 0;
};
const char* readWav(const unsigned char* p, std::size_t n, WavInfo& w); // nullptr = fine, else what is wrong

// Another rate, format and number of channels. `to` holds convertedFrames(...) frames
double convertedFrames(double frames, double fromRate, double toRate);
void convert(const unsigned char* from, int fromFormat, int fromChannels, double fromRate, std::int64_t frames, unsigned char* to, int toFormat, int toChannels, double toRate);

struct Measure
{
    double seconds = 0, peak = -120, rms = -120, loudness = -120, note = 0, voiced = 0, clipped = 0;
};
Measure measure(const unsigned char* p, int format, int channels, double rate, std::int64_t frames);

// A whole sound through a chain of its own: what the chain delays is cut off at the start, and echoes ring out
class Whole
{
public:
    Whole(const Plan& plan, double rate, int channels, std::vector<unsigned char>&& sound, int format, std::int64_t frames, double speed, double tail, int outFormat);
    bool step(int frames); // true = finished
    double progress() const { return total_ > 0 ? static_cast<double>(done_) / static_cast<double>(total_) : 1.0; }
    std::vector<unsigned char> result;
    std::int64_t frames() const { return total_; }

private:
    Chain chain_;
    std::vector<unsigned char> sound_;
    int format_, out_, skip_ = 0;
    std::int64_t in_ = 0, count_, total_ = 0, done_ = 0, made_ = 0;
    double speed_;
};

} // namespace gmvfx
