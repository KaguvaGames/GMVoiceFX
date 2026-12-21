#include "chain.h"

namespace gmvfx
{

namespace
{
bool finite(float v) { return v > -1e6f && v < 1e6f; } // also false for NaN
float approach(float v, float to, float step) { return v < to ? std::min(to, v + step) : std::max(to, v - step); }
} // namespace

bool settingRange(int id, float& lo, float& hi)
{
    static const float r[][2] = {{-60, 40}, {-60, 40}, {-30, 0}, {5, 2000}, {0, 10000}};
    if (id < 0 || id >= static_cast<int>(Setting::End))
        return false;
    lo = r[id][0];
    hi = r[id][1];
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// One effect in its place: its parameters on their way to new values, how much of it is heard, and the untouched sound beside it, which
// waits as long as the effect needs. So switching it on and off moves nothing in time
// ---------------------------------------------------------------------------------------------------------------------

struct Chain::Slot
{
    double id = 0;
    SlotPlan plan;
    const EffectDef* def = nullptr;
    std::unique_ptr<Effect> fx; // empty while it is switched off
    int latency = 0;
    double rate = 48000;
    int ch = 1;
    std::int64_t born = 0;      // when fx was made
    std::int64_t since = 0;     // when the slot came
    bool leaving = false, gone = false;
    float wet = 0, late = 0;    // how much of the effect is heard; how much of the untouched sound comes from the delay
    Ring dry[kMaxChannels];
    float now[kMaxParams + 1] = {}, step[kMaxParams + 1] = {}; // on their way, octaves for logarithmic ones
    int left[kMaxParams + 1] = {};
    float p0[kMaxParams + 1] = {}, p1[kMaxParams + 1] = {};

    int fill() const { return born > 0 ? static_cast<int>(rate * 0.01) / kCell * kCell + kCell : 0; }
    bool isLog(int i) const { return i < def->count && def->params[i].log; }
    float inside(int i, float v) const { return isLog(i) ? static_cast<float>(dlog2(v)) : v; }

    void make(const SlotPlan& p, double r, int channels, bool atOnce)
    {
        plan = p;
        rate = r;
        ch = channels;
        def = effectDef(static_cast<int>(p.type));
        fx = makeEffect(p.type, rate, ch);
        latency = fx->latency();
        if (!plan.enabled)
            fx.reset();
        if (latency > 0)
            for (int j = 0; j < ch; ++j)
                dry[j].resize(static_cast<std::size_t>(latency + 2 * kCell));
        for (int i = 0; i <= def->count; ++i)
        {
            now[i] = inside(i, plan.value[i]);
            p0[i] = p1[i] = plan.value[i];
        }
        wet = atOnce && plan.enabled ? 1.0f : 0.0f;
        late = atOnce || latency == 0 ? 1.0f : 0.0f;
    }

    void set(int i, float v, double ms)
    {
        plan.value[i] = v;
        const float aim = inside(i, v);
        const int cells = std::max(1, static_cast<int>(ms * rate / 1000 / kCell + 0.5));
        left[i] = cells;
        step[i] = (aim - now[i]) / static_cast<float>(cells);
    }

    void process(const Cell& outer, float* const* x)
    {
        const float fade = static_cast<float>(kCell / (0.02 * rate)); // 20 ms
        if (outer.k == 0)
        {
            const bool on = plan.enabled && !leaving;
            if (on && !fx)
            {
                fx = makeEffect(plan.type, rate, ch); // a new one: no old echo comes back
                born = outer.pos;
            }
            if (!on && fx && wet <= 0)
                fx.reset();
            for (int i = 0; i <= def->count; ++i)
            {
                p0[i] = p1[i];
                if (left[i] <= 0)
                    continue;
                now[i] = --left[i] == 0 ? inside(i, plan.value[i]) : now[i] + step[i];
                p1[i] = left[i] == 0 ? plan.value[i] : isLog(i) ? static_cast<float>(dexp2(now[i])) : now[i];
            }
            wet0 = wet;
            late0 = late;
            if (leaving)
            {
                wet = approach(wet, 0, fade);
                if (wet0 <= 0)
                    late = latency > 0 ? approach(late, 0, fade) : 0;
                gone = wet0 <= 0 && late0 <= 0;
            }
            else
            {
                if (late < 1 && outer.pos - since > latency)
                    late = approach(late, 1, fade);
                const bool ready = late0 >= 1 && fx && outer.pos - born >= latency + fill();
                wet = approach(wet, on && ready ? 1.0f : 0.0f, fade);
            }
        }
        float save[kMaxChannels][kCell];
        for (int j = 0; j < ch; ++j)
        {
            for (int i = 0; i < outer.n; ++i)
            {
                const float v = x[j][i];
                if (latency == 0)
                {
                    save[j][i] = v;
                    continue;
                }
                const std::int64_t t = outer.pos + i;
                dry[j].at(t) = v;
                const float l = late0 + (late - late0) * (static_cast<float>(outer.k + i + 1) * (1.0f / kCell));
                const float old = t - since >= latency ? dry[j].at(t - latency) : 0.0f;
                save[j][i] = l == 1 ? old : v + (old - v) * l;
            }
        }
        if (fx)
        {
            Cell c = outer;
            c.pos = outer.pos - born;
            // An effect that comes while sound runs hears it fade in: else its echoes would begin with a click
            if (born > 0 && c.pos < fill())
                for (int j = 0; j < ch; ++j)
                    for (int i = 0; i < c.n; ++i)
                        x[j][i] *= std::min(1.0f, static_cast<float>(c.pos + i) / static_cast<float>(fill()));
            c.p0 = p0;
            c.p1 = p1;
            fx->process(c, x);
        }
        const float m0 = wet0 * p0[def->count], m1 = wet * p1[def->count];
        if (m0 == 1 && m1 == 1)
            return;
        for (int j = 0; j < ch; ++j)
            for (int i = 0; i < outer.n; ++i)
            {
                const float m = m0 + (m1 - m0) * (static_cast<float>(outer.k + i + 1) * (1.0f / kCell));
                x[j][i] = save[j][i] + (x[j][i] - save[j][i]) * m;
            }
    }
    float wet0 = 0, late0 = 0;
};

struct Chain::Rack
{
    std::vector<std::unique_ptr<Slot>> slots;
    std::int64_t since = 0;
    int latency() const
    {
        int l = 0;
        for (const auto& s : slots)
            l += s->leaving ? 0 : s->latency;
        return l;
    }
};

// ---------------------------------------------------------------------------------------------------------------------

Chain::Chain(double rate, int channels, const Plan& plan) : rate_(rate), ch_(channels), plan_(plan)
{
    ahead_ = std::max(2, static_cast<int>(rate * 0.002));
    for (int j = 0; j < ch_; ++j)
        wait_[j].resize(static_cast<std::size_t>(ahead_ + 1));
    smooth_.resize(static_cast<std::size_t>(ahead_ + 1));
    const std::vector<SlotPlan> slots = plan_.slots;
    plan_.slots.clear();
    rack_ = build(slots, false);
    reset();
}
Chain::~Chain() = default;

std::unique_ptr<Chain::Rack> Chain::build(const std::vector<SlotPlan>& slots, bool waiting)
{
    auto r = std::make_unique<Rack>();
    for (const SlotPlan& p : slots)
    {
        auto s = std::make_unique<Slot>();
        s->id = nextId_++;
        s->make(p, rate_, ch_, true);
        r->slots.push_back(std::move(s));
    }
    (void)waiting;
    return r;
}

void Chain::reset()
{
    if (next_)
        rack_ = std::move(later_ ? later_ : next_);
    next_.reset();
    later_.reset();
    over_ = 0;
    auto& all = rack_->slots;
    for (std::size_t i = all.size(); i-- > 0;)
    {
        if (all[i]->leaving)
        {
            all.erase(all.begin() + static_cast<std::ptrdiff_t>(i));
            continue;
        }
        auto fresh = std::make_unique<Slot>();
        fresh->id = all[i]->id;
        fresh->make(all[i]->plan, rate_, ch_, true);
        all[i] = std::move(fresh);
    }
    rack_->since = 0;
    pos_ = limitPos_ = 0;
    in0_ = in1_ = static_cast<float>(fromDb(setting(Setting::InputGain)));
    out0_ = out1_ = static_cast<float>(fromDb(setting(Setting::OutputGain)));
    stretch_.reset();
    for (auto& f : fifo_)
        f.clear();
    used_ = Stretch::kStep;
    for (Ring& w : wait_)
        w.clear();
    std::fill(smooth_.v.begin(), smooth_.v.end(), 1.0f);
    least_.clear();
    sum_ = ahead_;
    held_ = 1;
    m_ = Meters();
    mIn_ = mOut_ = 0;
}

Chain::Slot* Chain::find(double id) const
{
    for (const auto& s : newest().slots)
        if (s->id == id && !s->leaving)
            return s.get();
    return nullptr;
}

double Chain::add(Type type, int index, bool enabled)
{
    SlotPlan p;
    p.type = type;
    p.enabled = enabled;
    const EffectDef* d = effectDef(static_cast<int>(type));
    for (int i = 0; i < d->count; ++i)
        p.value[i] = d->params[i].def;
    p.value[d->count] = d->mix;
    Rack& r = newest();
    const bool heard = pos_ > 0 && &r == rack_.get();
    auto s = std::make_unique<Slot>();
    s->id = nextId_++;
    s->make(p, rate_, ch_, !heard);
    // it begins with the next cell
    s->since = s->born = r.since > 0 && !heard ? r.since : (pos_ + kCell - 1) / kCell * kCell;
    const double id = s->id;
    // the index counts only those that stay
    std::size_t at = 0;
    for (int seen = 0; at < r.slots.size(); ++at)
        if (!r.slots[at]->leaving && seen++ == index)
            break;
    r.slots.insert(r.slots.begin() + static_cast<std::ptrdiff_t>(at), std::move(s));
    return id;
}

bool Chain::remove(double id)
{
    Slot* s = find(id);
    if (!s)
        return false;
    Rack& r = newest();
    if (pos_ > 0 && &r == rack_.get())
        s->leaving = true;
    else
        for (std::size_t i = 0; i < r.slots.size(); ++i)
            if (r.slots[i].get() == s)
            {
                r.slots.erase(r.slots.begin() + static_cast<std::ptrdiff_t>(i));
                break;
            }
    return true;
}
void Chain::clear() { load({}); }

void Chain::load(const std::vector<SlotPlan>& slots)
{
    auto r = build(slots, true);
    if (pos_ == 0)
    {
        rack_ = std::move(r);
        return;
    }
    if (next_ && over_ > 0) // in the middle of going over: this one afterwards
    {
        later_ = std::move(r);
        return;
    }
    const std::int64_t begin = (pos_ + kCell - 1) / kCell * kCell;
    r->since = begin;
    for (auto& s : r->slots)
        s->born = s->since = begin;
    next_ = std::move(r);
    over_ = 0;
}

std::vector<double> Chain::ids() const
{
    std::vector<double> v;
    for (const auto& s : newest().slots)
        if (!s->leaving)
            v.push_back(s->id);
    return v;
}
const SlotPlan* Chain::plan(double id) const
{
    const Slot* s = find(id);
    return s ? &s->plan : nullptr;
}
int Chain::latencyOf(double id) const
{
    const Slot* s = find(id);
    return s ? s->latency : -1;
}
float Chain::meterOf(double id) const
{
    const Slot* s = find(id);
    return s && s->fx ? s->fx->meter() : 0.0f;
}
void Chain::enable(double id, bool on)
{
    if (Slot* s = find(id))
    {
        s->plan.enabled = on;
        if (pos_ == 0)
        {
            const SlotPlan p = s->plan;
            const double keep = s->id;
            *s = Slot();
            s->id = keep;
            s->make(p, rate_, ch_, true);
        }
    }
}
void Chain::set(double id, int i, float value, double ms)
{
    Slot* s = find(id);
    if (!s)
        return;
    if (pos_ > 0)
    {
        s->set(i, value, ms < 0 ? setting(Setting::Ramp) : ms);
        return;
    }
    s->plan.value[i] = s->p0[i] = s->p1[i] = value;
    s->now[i] = s->inside(i, value);
    s->left[i] = 0;
}
void Chain::setSetting(Setting s, float v)
{
    plan_.setting[static_cast<int>(s)] = v;
    if (pos_ == 0)
    {
        in0_ = in1_ = static_cast<float>(fromDb(setting(Setting::InputGain)));
        out0_ = out1_ = static_cast<float>(fromDb(setting(Setting::OutputGain)));
    }
}
Plan Chain::whole() const
{
    Plan p = plan_;
    for (const auto& s : newest().slots)
        if (!s->leaving)
            p.slots.push_back(s->plan);
    return p;
}
int Chain::latency(double speed) const { return newest().latency() + ahead_ - 1 + (stretch_ ? stretch_->behind(speed) + Stretch::kStep : 0); }

double Chain::tail() const
{
    double t = 0;
    for (const auto& s : newest().slots)
    {
        if (!s->plan.enabled || s->leaving)
            continue;
        const float* v = s->plan.value;
        if (s->plan.type == Type::Reverb)
            t += v[0] + v[2] / 1000;
        if (s->plan.type == Type::Echo)
            t += v[0] / 1000 * (1 + (v[1] > 0.001f ? std::min(200.0, -60 / toDb(v[1])) : 0));
        if (s->plan.type == Type::Chorus)
            t += 0.1;
    }
    return std::min(t, 30.0);
}

// ---------------------------------------------------------------------------------------------------------------------
// Sound
// ---------------------------------------------------------------------------------------------------------------------

void Chain::startStretch()
{
    if (!stretch_)
        stretch_ = std::make_unique<Stretch>(rate_, ch_);
}

void Chain::process(const float* const* in, int n, float* const* out, int m, bool stretched)
{
    if (stretched)
        startStretch();
    for (int j = 0; j < ch_; ++j)
        for (int i = 0; i < n; ++i)
        {
            const double v = finite(in[j][i]) ? in[j][i] : 0;
            m_.inPeak = std::max(m_.inPeak, std::fabs(v));
            m_.inPower += v * v;
        }
    mIn_ += n;

    int fed = 0;
    for (int done = 0; done < m;)
    {
        Cell c{};
        c.pos = pos_;
        c.k = static_cast<int>(pos_ % kCell);
        c.n = std::min(kCell - c.k, m - done);
        float* x[kMaxChannels];
        for (int j = 0; j < ch_; ++j)
            x[j] = out[j] + done;
        if (stretch_)
        {
            for (int i = 0; i < c.n; ++i)
            {
                const int want = static_cast<int>(static_cast<std::int64_t>(done + i + 1) * n / m);
                for (int j = 0; j < ch_; ++j)
                    for (int q = fed; q < want; ++q)
                        fifo_[j].push_back(finite(in[j][q]) ? in[j][q] : 0.0f);
                fed = want;
                if (used_ == Stretch::kStep)
                {
                    const float* a[kMaxChannels] = {};
                    float* b[kMaxChannels] = {};
                    for (int j = 0; j < ch_; ++j)
                    {
                        a[j] = fifo_[j].data();
                        b[j] = made_[j];
                    }
                    stretch_->step(a, static_cast<int>(fifo_[0].size()), b);
                    for (int j = 0; j < ch_; ++j)
                        fifo_[j].clear();
                    used_ = 0;
                }
                for (int j = 0; j < ch_; ++j)
                    x[j][i] = made_[j][used_];
                ++used_;
            }
        }
        else
            for (int j = 0; j < ch_; ++j)
                for (int i = 0; i < c.n; ++i)
                {
                    const float v = in[j][done + i];
                    x[j][i] = finite(v) ? v : 0.0f;
                }
        cell(c, x);
        limit(x, c.n);
        pos_ += c.n;
        done += c.n;
    }
    for (int j = 0; j < ch_; ++j)
        for (int i = 0; i < m; ++i)
        {
            const double v = out[j][i];
            m_.outPeak = std::max(m_.outPeak, std::fabs(v));
            m_.outPower += v * v;
        }
    mOut_ += m;
}

void Chain::cell(const Cell& c, float* const* x)
{
    if (c.k == 0)
    {
        in0_ = in1_;
        in1_ = static_cast<float>(fromDb(setting(Setting::InputGain)));
        out0_ = out1_;
        out1_ = static_cast<float>(fromDb(setting(Setting::OutputGain)));
        // cells are short: gains need about 5 ms for a jump
        const float k = std::min(1.0f, static_cast<float>(kCell / (0.005 * rate_)));
        in1_ = in0_ + (in1_ - in0_) * k;
        out1_ = out0_ + (out1_ - out0_) * k;

        auto& all = rack_->slots;
        for (std::size_t i = all.size(); i-- > 0;)
            if (all[i]->gone)
                all.erase(all.begin() + static_cast<std::ptrdiff_t>(i));
        if (next_)
        {
            if (over_ >= 1)
            {
                rack_ = std::move(next_);
                over_ = 0;
                if (later_)
                {
                    next_ = std::move(later_);
                    next_->since = c.pos;
                    for (auto& s : next_->slots)
                        s->born = s->since = c.pos;
                }
            }
        }
    }
    const auto g = [&](float a, float b, int i) { return a + (b - a) * (static_cast<float>(c.k + i + 1) * (1.0f / kCell)); };
    for (int j = 0; j < ch_; ++j)
        for (int i = 0; i < c.n; ++i)
            x[j][i] *= g(in0_, in1_, i);

    if (next_ && c.pos >= next_->since)
    {
        float copy[kMaxChannels][kCell];
        float* y[kMaxChannels];
        for (int j = 0; j < ch_; ++j)
        {
            y[j] = copy[j];
            std::copy(x[j], x[j] + c.n, copy[j]);
        }
        // (the slots of a new rack fade their sound in by themselves)
        for (auto& s : next_->slots)
            s->process(c, y);
        for (auto& s : rack_->slots)
            s->process(c, x);
        // The new effects first fill up with sound, then it goes over in 30 ms
        const float step = static_cast<float>(1 / (0.03 * rate_));
        if (over_ > 0 || (c.k == 0 && c.pos - next_->since >= next_->latency() + static_cast<std::int64_t>(rate_ * 0.02)))
            for (int i = 0; i < c.n; ++i)
            {
                over_ = std::min(1.0f, over_ + step);
                for (int j = 0; j < ch_; ++j)
                    x[j][i] += (y[j][i] - x[j][i]) * over_;
            }
    }
    else
        for (auto& s : rack_->slots)
            s->process(c, x);

    for (int j = 0; j < ch_; ++j)
        for (int i = 0; i < c.n; ++i)
        {
            x[j][i] *= g(out0_, out1_, i);
            if (!finite(x[j][i]))
                x[j][i] = 0;
        }
}

// Never louder than the ceiling: it sees each peak 2 ms before it comes out, and turns the sound down evenly until then
void Chain::limit(float* const* x, int n)
{
    const float top = static_cast<float>(fromDb(setting(Setting::Ceiling))) * 0.99999f, back = timeFactor(setting(Setting::LimiterRelease), rate_);
    for (int i = 0; i < n; ++i)
    {
        const std::int64_t t = limitPos_++;
        float peak = std::fabs(x[0][i]);
        if (ch_ > 1)
            peak = std::max(peak, std::fabs(x[1][i]));
        const float need = peak > top ? top / peak : 1.0f;
        while (!least_.empty() && least_.back().second >= need)
            least_.pop_back();
        least_.emplace_back(t, need);
        if (least_.front().first <= t - ahead_)
            least_.pop_front();
        const float low = least_.front().second;
        held_ = low < held_ ? low : held_ + (low - held_) * back;
        if (held_ > 1 - 1e-5f && low >= 1)
            held_ = 1;
        sum_ += static_cast<double>(held_) - static_cast<double>(t >= ahead_ ? smooth_.at(t - ahead_) : 1.0f);
        smooth_.at(t) = held_;
        const float gain = std::min(1.0f, static_cast<float>(sum_ / ahead_));
        m_.reduction = std::min(m_.reduction, gain < 1 ? toDb(gain) : 0.0);
        for (int j = 0; j < ch_; ++j)
        {
            wait_[j].at(t) = x[j][i];
            const float v = t >= ahead_ - 1 ? wait_[j].at(t - ahead_ + 1) * gain : 0.0f;
            x[j][i] = std::min(top, std::max(-top, v));
        }
    }
}

Meters Chain::meters()
{
    Meters r = m_;
    r.inPower = mIn_ > 0 ? r.inPower / static_cast<double>(mIn_ * ch_) : 0;
    r.outPower = mOut_ > 0 ? r.outPower / static_cast<double>(mOut_ * ch_) : 0;
    m_ = Meters();
    mIn_ = mOut_ = 0;
    return r;
}

} // namespace gmvfx
