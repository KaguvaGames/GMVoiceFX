// GMVoiceFX extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMVoiceFX_native.h"

#include "sound.h"
#include "web.h"

#include <atomic>
#include <chrono>
#include <deque>
#include <map>
#include <memory>
#include <new>
#include <optional>
#include <stdexcept>

#if !defined(__EMSCRIPTEN__)
#include <condition_variable>
#include <mutex>
#include <thread>
#endif

using namespace gmvfx;
using gm::wire::GMBuffer;
using gm::wire::GMFunction;

#define GMVOICEFX_VERSION "1.0.0"

namespace
{

enum Code : int
{
    Ok = 0, InvalidHandle = -1, InvalidArgument = -2, OutOfMemory = -3, BufferTooSmall = -4, InvalidData = -5, Cancelled = -6, NotReady = -7
};

struct Job
{
    double id = 0;
    std::unique_ptr<Whole> work;
    std::optional<GMFunction> callback;
    std::atomic<bool> stop{false};
    std::atomic<double> progress{0};
    std::atomic<bool> done{false}; // set last, after everything below
    int code = Ok;
    std::string message;
    double frames = 0;
    std::vector<unsigned char> result;
};
using JobPtr = std::shared_ptr<Job>;

// Only the game's thread touches these
int gErrorCode = Ok;
std::string gError;
std::map<double, std::unique_ptr<Chain>> gChains;
std::map<double, JobPtr> gJobs;
double gNext = 1;
std::vector<float> gIn[kMaxChannels], gOut[kMaxChannels];

int bad(int code, std::string message)
{
    gErrorCode = code;
    gError = std::move(message);
    return code;
}
int good()
{
    gErrorCode = Ok;
    gError.clear();
    return Ok;
}
double good(double value)
{
    good();
    return value;
}

// Runs f; memory that runs out becomes an error
template <typename F> double careful(F&& f)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        return static_cast<double>(f());
    }
    catch (const std::bad_alloc&)
    {
        return bad(OutOfMemory, "not enough memory");
    }
    catch (const std::length_error&)
    {
        return bad(OutOfMemory, "not enough memory");
    }
#else
    return static_cast<double>(f());
#endif
}

// ---------------------------------------------------------------------------------------------------------------------
// Whole sounds: now, or one after the other in one thread (HTML5 has none: a part in each frame)
// ---------------------------------------------------------------------------------------------------------------------

constexpr int kStep = 4096; // frames between two looks at `stop`

void finish(Job& j, int code, const char* message)
{
    j.code = code;
    j.message = message;
    if (code == Ok)
    {
        j.frames = static_cast<double>(j.work->frames());
        j.result = std::move(j.work->result);
        j.progress = 1;
    }
    j.work.reset();
    j.done = true;
}
// One step; true = the job is over, in whatever way
bool step(Job& j)
{
    if (j.stop)
    {
        finish(j, Cancelled, "the job was stopped");
        return true;
    }
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
#endif
        const bool over = j.work->step(kStep);
        j.progress = j.work->progress();
        if (over)
            finish(j, Ok, "");
        return over;
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    }
    catch (const std::exception&)
    {
        finish(j, OutOfMemory, "not enough memory");
        return true;
    }
#endif
}
void tell(const Job& j)
{
    if (j.callback)
        j.callback->call(j.id, j.code == Ok ? j.frames : static_cast<double>(j.code), j.message);
}

std::deque<JobPtr> gWaiting; // with threads: under gMutex
#if !defined(__EMSCRIPTEN__)
std::mutex gMutex;
std::condition_variable gWake;
bool gQuit = false;
std::thread gThread;

void threadMain()
{
    for (;;)
    {
        JobPtr j;
        {
            std::unique_lock<std::mutex> lock(gMutex);
            gWake.wait(lock, [] { return gQuit || !gWaiting.empty(); });
            if (gQuit)
                return;
            j = gWaiting.front();
            gWaiting.pop_front();
        }
        while (!step(*j)) {}
        tell(*j);
    }
}
#endif

void submit(const JobPtr& j)
{
#if defined(__EMSCRIPTEN__)
    gWaiting.push_back(j);
#else
    std::lock_guard<std::mutex> lock(gMutex);
    if (!gThread.joinable())
    {
        gQuit = false;
        gThread = std::thread(threadMain);
    }
    gWaiting.push_back(j);
    gWake.notify_one();
#endif
}

// ---------------------------------------------------------------------------------------------------------------------
// Arguments
// ---------------------------------------------------------------------------------------------------------------------

int whole(double v) { return v >= -2147483647.0 && v <= 2147483647.0 ? static_cast<int>(v) : -2147483647; }

Chain* chainOf(double v)
{
    const auto it = gChains.find(v);
    if (it != gChains.end())
        return it->second.get();
    bad(InvalidHandle, "no such chain");
    return nullptr;
}
const SlotPlan* effectOf(const Chain* c, double effect)
{
    const SlotPlan* p = c ? c->plan(effect) : nullptr;
    if (c && !p)
        bad(InvalidHandle, "this chain has no such effect");
    return p;
}
const EffectDef* typeOf(double type)
{
    const EffectDef* d = effectDef(whole(type));
    if (!d)
        bad(InvalidArgument, "no such effect: use a value of VoicefxEffect");
    return d;
}
// Which value of the effect it is; -1 = none
int slotOf(const EffectDef& d, double param)
{
    const int p = whole(param);
    if (p == static_cast<int>(Param::Mix))
        return d.count;
    for (int i = 0; i < d.count; ++i)
        if (static_cast<int>(d.params[i].id) == p)
            return i;
    const std::string name = paramName(p);
    bad(InvalidArgument, name.empty() ? "no such value: use a value of VoicefxParam" : std::string("the effect ") + d.name + " has no value " + name);
    return -1;
}
JobPtr jobOf(double v)
{
    const auto it = gJobs.find(v);
    if (it != gJobs.end())
        return it->second;
    bad(InvalidHandle, "no such job");
    return nullptr;
}
bool rateOk(double rate)
{
    return (rate >= 8000 && rate <= 96000) || bad(InvalidArgument, "the rate must be 8000 to 96000 Hz") == Ok;
}
bool channelsOk(double channels)
{
    return channels == 1 || channels == 2 || bad(InvalidArgument, "there must be 1 or 2 channels") == Ok;
}

struct Sound
{
    unsigned char* p = nullptr;
    int format = 0;
    std::int64_t frames = 0;
    std::size_t bytes = 0;
};
// Samples in a buffer; frames < 0 = up to its end
bool soundOf(const GMBuffer& b, double offset, double frames, double format, int channels, Sound& s, const char* what)
{
    const auto total = static_cast<double>(b.length());
    s.format = whole(format);
    const int size = formatBytes(s.format) * channels;
    if (size <= 0)
        return bad(InvalidArgument, std::string("the format of the ") + what + " must be a value of VoicefxFormat") == Ok;
    if (!(offset >= 0) || offset > total)
        return bad(InvalidArgument, std::string("the offset is outside the buffer of the ") + what) == Ok;
    offset = static_cast<double>(static_cast<std::int64_t>(offset));
    const double room = static_cast<double>(static_cast<std::int64_t>((total - offset) / size));
    if (frames != frames || frames > 2147483647.0)
        return bad(InvalidArgument, "impossible number of frames") == Ok;
    if (frames > room)
        return bad(BufferTooSmall, std::string("the buffer of the ") + what + " has room for " + std::to_string(static_cast<std::int64_t>(room)) + " frames") == Ok;
    s.frames = static_cast<std::int64_t>(frames < 0 ? room : frames);
    s.bytes = static_cast<std::size_t>(s.frames) * static_cast<std::size_t>(size);
    s.p = reinterpret_cast<unsigned char*>(const_cast<std::byte*>(reinterpret_cast<const std::byte*>(b.data()))) + static_cast<std::size_t>(offset);
    return true;
}

double keep(std::unique_ptr<Chain> c)
{
    const double id = gNext++;
    gChains[id] = std::move(c);
    return good(id);
}

// The job with its copy of the sound; nullptr = an argument is wrong
JobPtr makeJob(double chain, double rate, double channels, const GMBuffer& source, double offset, double frames, double format, double speed, double tail, double resultFormat)
{
    Plan plan;
    if (chain != 0)
    {
        const Chain* c = chainOf(chain);
        if (!c)
            return nullptr;
        plan = c->whole();
    }
    Sound s;
    if (!rateOk(rate) || !channelsOk(channels) || !soundOf(source, offset, frames, format, whole(channels), s, "sound"))
        return nullptr;
    if (formatBytes(whole(resultFormat)) == 0)
        return bad(InvalidArgument, "the format of the result must be a value of VoicefxFormat"), nullptr;
    if (!(speed >= 0.25 && speed <= 4))
        return bad(InvalidArgument, "the speed must be 0.25 to 4"), nullptr;
    if (tail != tail || tail > 60)
        return bad(InvalidArgument, "the tail must be 0 to 60 seconds, or -1"), nullptr;
    webReading(s.p, s.bytes);
    prepareDenoise();
    auto j = std::make_shared<Job>();
    j->id = gNext++;
    j->work = std::make_unique<Whole>(plan, rate, whole(channels), std::vector<unsigned char>(s.p, s.p + s.bytes), s.format, s.frames, speed, tail, whole(resultFormat));
    return j;
}

double decibel(double factor) { return factor > 1e-6 ? toDb(factor) : -120.0; }

} // namespace

#if defined(__EMSCRIPTEN__)
// Once in every frame, before the callbacks are fetched: some milliseconds of work
extern "C" void gmvf_slice()
{
    const auto start = std::chrono::steady_clock::now();
    while (!gWaiting.empty() && std::chrono::steady_clock::now() - start < std::chrono::milliseconds(6))
    {
        const JobPtr j = gWaiting.front();
        if (!step(*j))
            continue;
        gWaiting.pop_front();
        tell(*j);
    }
}
#endif

// =====================================================================================================================
// General
// =====================================================================================================================

std::string voicefx_get_version() { return "GMVoiceFX " GMVOICEFX_VERSION; }
bool voicefx_is_ready() { return true; }
std::int32_t voicefx_last_error_code() { return gErrorCode; }
std::string voicefx_last_error() { return gError; }
std::int32_t voicefx_get_chain_count() { return static_cast<std::int32_t>(gChains.size()); }

void voicefx_shutdown()
{
    for (const auto& j : gJobs)
        j.second->stop = true;
#if !defined(__EMSCRIPTEN__)
    {
        std::lock_guard<std::mutex> lock(gMutex);
        gQuit = true;
        gWake.notify_one();
    }
    if (gThread.joinable())
        gThread.join();
#endif
    gWaiting.clear();
    gJobs.clear();
    gChains.clear();
    for (int j = 0; j < kMaxChannels; ++j)
    {
        std::vector<float>().swap(gIn[j]);
        std::vector<float>().swap(gOut[j]);
    }
    good();
}

// =====================================================================================================================
// Chains
// =====================================================================================================================

double voicefx_chain_create(double rate, double channels)
{
    return careful([&]() -> double {
        if (!rateOk(rate) || !channelsOk(channels))
            return gErrorCode;
        prepareDenoise();
        return keep(std::make_unique<Chain>(rate, whole(channels)));
    });
}
bool voicefx_chain_exists(double chain) { return gChains.count(chain) != 0; }
std::int32_t voicefx_chain_destroy(double chain) { return gChains.erase(chain) ? good() : bad(InvalidHandle, "no such chain"); }

double voicefx_chain_copy(double chain)
{
    return careful([&]() -> double {
        const Chain* c = chainOf(chain);
        return c ? keep(std::make_unique<Chain>(c->rate(), c->channels(), c->whole())) : static_cast<double>(gErrorCode);
    });
}
std::int32_t voicefx_chain_clear(double chain)
{
    return static_cast<std::int32_t>(careful([&] {
        Chain* c = chainOf(chain);
        if (!c)
            return gErrorCode;
        c->clear();
        return good();
    }));
}
std::int32_t voicefx_chain_reset(double chain)
{
    return static_cast<std::int32_t>(careful([&] {
        Chain* c = chainOf(chain);
        if (!c)
            return gErrorCode;
        c->reset();
        return good();
    }));
}
std::int32_t voicefx_chain_set_voice(double chain, double voice)
{
    return static_cast<std::int32_t>(careful([&] {
        Chain* c = chainOf(chain);
        std::vector<SlotPlan> plan;
        if (!c)
            return gErrorCode;
        if (!voicePlan(whole(voice), plan))
            return bad(InvalidArgument, "no such voice: use a value of VoicefxVoice");
        c->load(plan);
        return good();
    }));
}

std::int32_t voicefx_chain_set_setting(double chain, double setting, double value)
{
    Chain* c = chainOf(chain);
    float lo = 0, hi = 0;
    if (!c)
        return gErrorCode;
    if (!settingRange(whole(setting), lo, hi))
        return bad(InvalidArgument, "no such setting: use a value of VoicefxSetting");
    if (value != value)
        return bad(InvalidArgument, "the value is not a number");
    c->setSetting(static_cast<Setting>(whole(setting)), static_cast<float>(std::min<double>(hi, std::max<double>(lo, value))));
    return good();
}
double voicefx_chain_get_setting(double chain, double setting)
{
    const Chain* c = chainOf(chain);
    float lo = 0, hi = 0;
    if (!c)
        return 0;
    if (!settingRange(whole(setting), lo, hi))
        return bad(InvalidArgument, "no such setting: use a value of VoicefxSetting"), 0;
    return good(static_cast<double>(c->setting(static_cast<Setting>(whole(setting)))));
}
double voicefx_chain_get_delay(double chain)
{
    const Chain* c = chainOf(chain);
    return c ? good(1000.0 * c->latency() / c->rate()) : 0;
}
double voicefx_chain_get_tail(double chain)
{
    const Chain* c = chainOf(chain);
    return c ? good(c->tail()) : 0;
}

std::optional<gm_structs::VoicefxState> voicefx_chain_get_state(double chain)
{
    Chain* c = chainOf(chain);
    if (!c)
        return std::nullopt;
    const Meters m = c->meters();
    gm_structs::VoicefxState r;
    r.in_peak = decibel(m.inPeak);
    r.in_level = decibel(std::sqrt(m.inPower));
    r.out_peak = decibel(m.outPeak);
    r.out_level = decibel(std::sqrt(m.outPower));
    r.reduction = m.reduction;
    r.delay = 1000.0 * c->latency() / c->rate();
    good();
    return r;
}
std::vector<double> voicefx_chain_get_effects(double chain)
{
    const Chain* c = chainOf(chain);
    if (!c)
        return {};
    good();
    return c->ids();
}

// =====================================================================================================================
// Effects
// =====================================================================================================================

double __voicefx_effect_add(double chain, double type, double index, bool enabled)
{
    return careful([&]() -> double {
        Chain* c = chainOf(chain);
        const EffectDef* d = c ? typeOf(type) : nullptr;
        if (!d)
            return gErrorCode;
        if (c->ids().size() >= 32)
            return bad(InvalidArgument, "a chain has room for 32 effects");
        return good(c->add(d->type, index >= 0 ? whole(index) : -1, enabled));
    });
}
std::int32_t voicefx_effect_remove(double chain, double effect)
{
    Chain* c = chainOf(chain);
    if (!effectOf(c, effect))
        return gErrorCode;
    c->remove(effect);
    return good();
}
std::int32_t voicefx_effect_enable(double chain, double effect, bool on)
{
    return static_cast<std::int32_t>(careful([&] {
        Chain* c = chainOf(chain);
        if (!effectOf(c, effect))
            return gErrorCode;
        c->enable(effect, on);
        return good();
    }));
}
bool voicefx_effect_is_enabled(double chain, double effect)
{
    const SlotPlan* p = effectOf(chainOf(chain), effect);
    if (!p)
        return false;
    good();
    return p->enabled;
}
std::int32_t voicefx_effect_get_type(double chain, double effect)
{
    const SlotPlan* p = effectOf(chainOf(chain), effect);
    if (!p)
        return gErrorCode;
    good();
    return static_cast<std::int32_t>(p->type);
}
std::int32_t __voicefx_effect_set(double chain, double effect, double param, double value, double ramp)
{
    Chain* c = chainOf(chain);
    const SlotPlan* p = effectOf(c, effect);
    if (!p)
        return gErrorCode;
    const EffectDef* d = effectDef(static_cast<int>(p->type));
    const int i = slotOf(*d, param);
    if (i < 0)
        return gErrorCode;
    if (value != value || ramp != ramp)
        return bad(InvalidArgument, "the value is not a number");
    const double lo = i == d->count ? 0 : static_cast<double>(d->params[i].lo), hi = i == d->count ? 1 : static_cast<double>(d->params[i].hi);
    c->set(effect, i, static_cast<float>(std::min(hi, std::max(lo, value))), std::min(ramp, 60000.0));
    return good();
}
double voicefx_effect_get(double chain, double effect, double param)
{
    const SlotPlan* p = effectOf(chainOf(chain), effect);
    const int i = p ? slotOf(*effectDef(static_cast<int>(p->type)), param) : -1;
    return i < 0 ? 0 : good(static_cast<double>(p->value[i]));
}
double voicefx_effect_get_delay(double chain, double effect)
{
    const Chain* c = chainOf(chain);
    return effectOf(c, effect) ? good(1000.0 * c->latencyOf(effect) / c->rate()) : 0;
}
double voicefx_effect_get_meter(double chain, double effect)
{
    const Chain* c = chainOf(chain);
    return effectOf(c, effect) ? good(static_cast<double>(c->meterOf(effect))) : 0;
}

// =====================================================================================================================
// What there is
// =====================================================================================================================

std::int32_t voicefx_voice_count() { return voiceCount(); }
std::string voicefx_voice_name(double voice)
{
    const char* n = voiceName(whole(voice));
    if (!n)
        bad(InvalidArgument, "no such voice: use a value of VoicefxVoice");
    else
        good();
    return n ? n : "";
}
std::int32_t voicefx_effect_count() { return static_cast<std::int32_t>(Type::End) - 1; }
std::string voicefx_effect_name(double type)
{
    const EffectDef* d = typeOf(type);
    if (d)
        good();
    return d ? d->name : "";
}
std::vector<double> voicefx_effect_params(double type)
{
    const EffectDef* d = typeOf(type);
    if (!d)
        return {};
    std::vector<double> r;
    for (int i = 0; i < d->count; ++i)
        r.push_back(static_cast<double>(d->params[i].id));
    r.push_back(0); // Mix
    good();
    return r;
}
std::optional<gm_structs::VoicefxParamInfo> voicefx_param_info(double type, double param)
{
    const EffectDef* d = typeOf(type);
    const int i = d ? slotOf(*d, param) : -1;
    if (i < 0)
        return std::nullopt;
    gm_structs::VoicefxParamInfo r;
    const int id = i == d->count ? 0 : static_cast<int>(d->params[i].id);
    r.param = id;
    r.name = paramName(id);
    r.unit = paramUnit(id);
    r.lowest = i == d->count ? 0 : static_cast<double>(d->params[i].lo);
    r.highest = i == d->count ? 1 : static_cast<double>(d->params[i].hi);
    r.normal = static_cast<double>(i == d->count ? d->mix : d->params[i].def);
    r.logarithmic = i < d->count && d->params[i].log;
    good();
    return r;
}

// =====================================================================================================================
// Sound
// =====================================================================================================================

double __voicefx_process(double chain, GMBuffer source, double source_offset, double source_frames, double source_format, GMBuffer destination, double destination_offset, double destination_frames, double destination_format, bool stretched)
{
    return careful([&]() -> double {
        Chain* c = chainOf(chain);
        Sound in, out;
        if (!c || !soundOf(source, source_offset, source_frames, source_format, c->channels(), in, "source") ||
            !soundOf(destination, destination_offset, stretched ? destination_frames : static_cast<double>(in.frames), destination_format, c->channels(), out, "destination"))
            return gErrorCode;
        webReading(in.p, in.bytes);
        const float* a[kMaxChannels] = {};
        float *w[kMaxChannels] = {}, *b[kMaxChannels] = {};
        for (int j = 0; j < c->channels(); ++j)
        {
            gIn[j].resize(static_cast<std::size_t>(in.frames) + 1);
            gOut[j].resize(static_cast<std::size_t>(out.frames) + 1);
            a[j] = w[j] = gIn[j].data();
            b[j] = gOut[j].data();
        }
        // First everything out of the source: it may be the same buffer
        readSamples(in.p, in.format, c->channels(), 0, static_cast<int>(in.frames), w);
        c->process(a, static_cast<int>(in.frames), b, static_cast<int>(out.frames), stretched);
        writeSamples(out.p, out.format, c->channels(), 0, static_cast<int>(out.frames), b);
        webWritten(out.p, out.bytes);
        return good(static_cast<double>(out.frames));
    });
}

double __voicefx_job_now(double chain, double rate, double channels, GMBuffer source, double offset, double frames, double format, double speed, double tail, double result_format)
{
    return careful([&]() -> double {
        const JobPtr j = makeJob(chain, rate, channels, source, offset, frames, format, speed, tail, result_format);
        if (!j)
            return gErrorCode;
        while (!step(*j)) {}
        if (j->code != Ok)
            return bad(j->code, j->message);
        gJobs[j->id] = j;
        return good(j->id);
    });
}
double __voicefx_job_start(double chain, double rate, double channels, GMBuffer source, double offset, double frames, double format, double speed, double tail, double result_format, const GMFunction& callback)
{
    return careful([&]() -> double {
        const JobPtr j = makeJob(chain, rate, channels, source, offset, frames, format, speed, tail, result_format);
        if (!j)
            return gErrorCode;
        j->callback = callback;
        gJobs[j->id] = j;
        submit(j);
        return good(j->id);
    });
}
std::int32_t __voicefx_job_cancel(double job)
{
    const JobPtr j = jobOf(job);
    if (!j)
        return gErrorCode;
    j->stop = true; // its callback comes with Cancelled, or with the result when it was just finished
    return good();
}
double __voicefx_job_progress(double job)
{
    const JobPtr j = jobOf(job);
    return j ? good(j->progress.load()) : static_cast<double>(gErrorCode);
}
double __voicefx_job_size(double job)
{
    const JobPtr j = jobOf(job);
    if (!j)
        return gErrorCode;
    if (!j->done)
        return bad(NotReady, "the job is still running: wait for its callback");
    if (j->code != Ok)
    {
        gJobs.erase(job); // nothing to fetch
        return bad(j->code, j->message);
    }
    return good(static_cast<double>(j->result.size()));
}
std::int32_t __voicefx_job_read(double job, GMBuffer destination, double offset)
{
    const double size = __voicefx_job_size(job);
    if (size < 0)
        return gErrorCode;
    const JobPtr j = jobOf(job);
    const auto total = static_cast<double>(destination.length());
    if (!(offset >= 0) || offset + size > total)
        return bad(BufferTooSmall, "the buffer is too small for the result");
    unsigned char* p = reinterpret_cast<unsigned char*>(const_cast<std::byte*>(reinterpret_cast<const std::byte*>(destination.data()))) + static_cast<std::size_t>(offset);
    if (!j->result.empty())
        std::memcpy(p, j->result.data(), j->result.size());
    webWritten(p, j->result.size());
    gJobs.erase(job);
    return good();
}

std::optional<gm_structs::VoicefxMeasure> __voicefx_measure(GMBuffer source, double offset, double frames, double format, double channels, double rate)
{
    std::optional<gm_structs::VoicefxMeasure> r;
    careful([&]() -> int {
        Sound s;
        if (!rateOk(rate) || !channelsOk(channels) || !soundOf(source, offset, frames, format, whole(channels), s, "sound"))
            return gErrorCode;
        webReading(s.p, s.bytes);
        const Measure m = measure(s.p, s.format, whole(channels), rate, s.frames);
        r.emplace();
        r->seconds = m.seconds;
        r->peak = m.peak;
        r->level = m.rms;
        r->loudness = m.loudness;
        r->note = m.note;
        r->voiced = m.voiced;
        r->clipped = m.clipped;
        return good();
    });
    return r;
}

std::int32_t __voicefx_web_sound(bool begin, double first)
{
    good();
    return webSound(begin, first);
}

double __voicefx_converted_frames(double frames, double rate, double destination_rate)
{
    return rate > 0 && destination_rate > 0 && frames >= 0 ? convertedFrames(frames, rate, destination_rate) : 0;
}
double __voicefx_convert(GMBuffer source, double offset, double frames, double format, double channels, double rate, GMBuffer destination, double destination_offset, double destination_format, double destination_channels, double destination_rate)
{
    return careful([&]() -> double {
        Sound in, out;
        if (!(rate >= 1000 && rate <= 384000 && destination_rate >= 1000 && destination_rate <= 384000))
            return bad(InvalidArgument, "the rates must be 1000 to 384000 Hz");
        if (!channelsOk(channels) || !channelsOk(destination_channels) || !soundOf(source, offset, frames, format, whole(channels), in, "source") ||
            !soundOf(destination, destination_offset, convertedFrames(static_cast<double>(in.frames), rate, destination_rate), destination_format, whole(destination_channels), out, "destination"))
            return gErrorCode;
        if (source.data() == destination.data() && in.p < out.p + out.bytes && out.p < in.p + in.bytes)
            return bad(InvalidArgument, "source and destination must not overlap");
        webReading(in.p, in.bytes);
        convert(in.p, in.format, whole(channels), rate, in.frames, out.p, out.format, whole(destination_channels), destination_rate);
        webWritten(out.p, out.bytes);
        return good(static_cast<double>(out.frames));
    });
}

std::optional<gm_structs::VoicefxWav> __voicefx_wav_info(GMBuffer source, double offset, double size)
{
    const auto total = static_cast<double>(source.length());
    if (!(offset >= 0) || offset > total || size != size || size > total - offset)
        return bad(InvalidArgument, "the file is not inside the buffer"), std::nullopt;
    const unsigned char* p = reinterpret_cast<const unsigned char*>(source.data()) + static_cast<std::size_t>(offset);
    const auto n = static_cast<std::size_t>(size < 0 ? total - offset : size);
    webReading(p, n);
    WavInfo w;
    if (const char* why = readWav(p, n, w))
        return bad(InvalidData, why), std::nullopt;
    gm_structs::VoicefxWav r;
    r.format = w.format;
    r.channels = w.channels;
    r.rate = w.rate;
    r.frames = w.frames;
    r.offset = w.offset + static_cast<double>(static_cast<std::size_t>(offset));
    good();
    return r;
}
