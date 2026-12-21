// Small parts that the effects are made of
#pragma once
#include "dmath.h"

#include <algorithm>
#include <cstddef>
#include <vector>
#if defined(_M_X64) || defined(__SSE2__)
#include <emmintrin.h>
#endif

namespace gmvfx
{

// Numbers this small are silence, and make processors slow
inline float quiet(float v) { return v > -1e-15f && v < 1e-15f ? 0.0f : v; }

// State variable filter (Zavalishin / Simper): stays stable and smooth while its frequency moves
struct Svf
{
    float a1 = 1, a2 = 0, a3 = 0, k = 1, s1 = 0, s2 = 0;
    void set(double hz, double q, double rate)
    {
        const double g = dtan(kPi * std::min(hz, rate * 0.49) / rate);
        const double kk = 1 / q, a = 1 / (1 + g * (g + kk));
        k = static_cast<float>(kk);
        a1 = static_cast<float>(a);
        a2 = static_cast<float>(g * a);
        a3 = static_cast<float>(g * g * a);
    }
    void reset() { s1 = s2 = 0; }
    struct Out
    {
        float low, band, high;
    };
    Out tick(float x)
    {
        const float v3 = x - s2, v1 = a1 * s1 + a2 * v3, v2 = s2 + a2 * s1 + a3 * v3;
        s1 = quiet(2 * v1 - s1);
        s2 = quiet(2 * v2 - s2);
        return {v2, v1, x - k * v1 - v2};
    }
    float low(float x) { return tick(x).low; }
    float high(float x) { return tick(x).high; }
    float band(float x) { return tick(x).band * k; } // gain 1 at its frequency
};

// Four numbers at once: exactly the results of one after the other
#if defined(_M_X64) || defined(__SSE2__)
struct F4
{
    __m128 v;
    F4() : v(_mm_setzero_ps()) {}
    F4(__m128 x) : v(x) {}
    F4(float x) : v(_mm_set1_ps(x)) {}
    static F4 load(const float* p) { return _mm_loadu_ps(p); }
    void store(float* p) const { _mm_storeu_ps(p, v); }
    friend F4 operator+(F4 a, F4 b) { return _mm_add_ps(a.v, b.v); }
    friend F4 operator-(F4 a, F4 b) { return _mm_sub_ps(a.v, b.v); }
    friend F4 operator*(F4 a, F4 b) { return _mm_mul_ps(a.v, b.v); }
};
inline F4 abs4(F4 a) { return _mm_andnot_ps(_mm_set1_ps(-0.0f), a.v); }
inline F4 quiet4(F4 a) { return _mm_andnot_ps(_mm_cmplt_ps(abs4(a).v, _mm_set1_ps(1e-15f)), a.v); }
inline F4 above4(F4 a, F4 b, F4 yes, F4 no) // a > b ? yes : no
{
    const __m128 m = _mm_cmpgt_ps(a.v, b.v);
    return _mm_or_ps(_mm_and_ps(m, yes.v), _mm_andnot_ps(m, no.v));
}
#else // clang makes it fast by itself
struct F4
{
    float v[4] = {};
    F4() {}
    F4(float x) : v{x, x, x, x} {}
    template <class F> static F4 each(F f)
    {
        F4 r;
        for (int i = 0; i < 4; ++i)
            r.v[i] = f(i);
        return r;
    }
    static F4 load(const float* p) { return each([&](int i) { return p[i]; }); }
    void store(float* p) const { std::copy(v, v + 4, p); }
    friend F4 operator+(const F4& a, const F4& b) { return each([&](int i) { return a.v[i] + b.v[i]; }); }
    friend F4 operator-(const F4& a, const F4& b) { return each([&](int i) { return a.v[i] - b.v[i]; }); }
    friend F4 operator*(const F4& a, const F4& b) { return each([&](int i) { return a.v[i] * b.v[i]; }); }
};
inline F4 abs4(const F4& a) { return F4::each([&](int i) { return std::fabs(a.v[i]); }); }
inline F4 quiet4(const F4& a) { return F4::each([&](int i) { return quiet(a.v[i]); }); }
inline F4 above4(const F4& a, const F4& b, const F4& yes, const F4& no) { return F4::each([&](int i) { return a.v[i] > b.v[i] ? yes.v[i] : no.v[i]; }); }
#endif

// Four band filters beside each other
struct Svf4
{
    float a1[4] = {}, a2[4] = {}, a3[4] = {}, k[4] = {};
    F4 s1, s2;
    void set(int i, double hz, double q, double rate)
    {
        Svf f;
        f.set(hz, q, rate);
        a1[i] = f.a1;
        a2[i] = f.a2;
        a3[i] = f.a3;
        k[i] = f.k;
    }
    F4 band(F4 x)
    {
        const F4 b1 = F4::load(a1), b2 = F4::load(a2), b3 = F4::load(a3), v3 = x - s2, v1 = b1 * s1 + b2 * v3, v2 = s2 + b2 * s1 + b3 * v3;
        s1 = quiet4(F4(2.0f) * v1 - s1);
        s2 = quiet4(F4(2.0f) * v2 - s2);
        return v1 * F4::load(k);
    }
};

struct OnePole
{
    float a = 1, s = 0;
    void hz(double f, double rate) { a = f >= rate * 0.49 ? 1.0f : static_cast<float>(1 - dexp(-2 * kPi * f / rate)); }
    float tick(float x) { return s = quiet(s + a * (x - s)); }
};
// The factor for a one-pole that has covered 63 % after so many milliseconds
inline float timeFactor(double ms, double rate) { return ms <= 0 ? 1.0f : static_cast<float>(1 - dexp(-1000 / (ms * rate))); }

struct Biquad
{
    double b0 = 1, b1 = 0, b2 = 0, a1 = 0, a2 = 0, z1 = 0, z2 = 0;
    double tick(double x)
    {
        const double y = b0 * x + z1;
        z1 = b1 * x - a1 * y + z2;
        z2 = b2 * x - a2 * y;
        if (z1 > -1e-30 && z1 < 1e-30)
            z1 = 0;
        if (z2 > -1e-30 && z2 < 1e-30)
            z2 = 0;
        return y;
    }
};
// The two filters of ITU-R BS.1770 for any sample rate: how loud a sound seems
inline void loudnessFilters(double rate, Biquad& shelf, Biquad& high)
{
    double f0 = 1681.974450955533, G = 3.999843853973347, Q = 0.7071752369554196;
    double K = dtan(kPi * std::min(f0, rate * 0.45) / rate), Vh = fromDb(G), Vb = dexp2(dlog2(Vh) * 0.4996667741545416), a0 = 1 + K / Q + K * K;
    shelf = Biquad();
    shelf.b0 = (Vh + Vb * K / Q + K * K) / a0;
    shelf.b1 = 2 * (K * K - Vh) / a0;
    shelf.b2 = (Vh - Vb * K / Q + K * K) / a0;
    shelf.a1 = 2 * (K * K - 1) / a0;
    shelf.a2 = (1 - K / Q + K * K) / a0;
    f0 = 38.13547087602444;
    Q = 0.5003270373238773;
    K = dtan(kPi * f0 / rate);
    a0 = 1 + K / Q + K * K;
    high = Biquad();
    high.b0 = 1;
    high.b1 = -2;
    high.b2 = 1;
    high.a1 = 2 * (K * K - 1) / a0;
    high.a2 = (1 - K / Q + K * K) / a0;
}

// Ring buffer whose size is a power of two. Positions are counted from the start of the sound
struct Ring
{
    std::vector<float> v;
    std::size_t mask = 0;
    void resize(std::size_t atLeast)
    {
        std::size_t n = 64;
        while (n < atLeast)
            n *= 2;
        v.assign(n, 0.0f);
        mask = n - 1;
    }
    void clear() { std::fill(v.begin(), v.end(), 0.0f); }
    float& at(std::int64_t i) { return v[static_cast<std::size_t>(i) & mask]; }
    float at(std::int64_t i) const { return v[static_cast<std::size_t>(i) & mask]; }
    // Between samples: cubic (Catmull-Rom)
    float cubic(double p) const
    {
        const double f = floorD(p);
        const auto i = static_cast<std::int64_t>(f);
        const float t = static_cast<float>(p - f), a = at(i - 1), b = at(i), c = at(i + 1), d = at(i + 2);
        return b + 0.5f * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)));
    }
};

// A delay whose length can jump: the sound goes over from the old place to the new one
struct Tap
{
    double from = 0, to = 0;
    float x = 1;
    void jump(double d)
    {
        from = to = d;
        x = 1;
    }
    void aim(double d) // at the start of a cell
    {
        if (x >= 1 && std::fabs(d - to) > 0.5)
        {
            from = to;
            to = d;
            x = 0;
        }
    }
    float read(const Ring& r, std::int64_t now, float step)
    {
        const float b = r.cubic(static_cast<double>(now) - to);
        if (x >= 1)
            return b;
        const float a = r.cubic(static_cast<double>(now) - from), y = a + (b - a) * x;
        x += step;
        return y;
    }
};

// Windowed sinc, for changing the sample rate
class Sinc
{
public:
    static constexpr int kHalf = 16, kPhases = 256;
    void make(double cutoff) // 1 = up to half of the input's rate
    {
        table.resize(static_cast<std::size_t>((kPhases + 1) * 2 * kHalf));
        for (int p = 0; p <= kPhases; ++p)
        {
            double sum = 0;
            float* row = &table[static_cast<std::size_t>(p * 2 * kHalf)];
            for (int i = 0; i < 2 * kHalf; ++i)
            {
                const double x = i - kHalf + 1 - static_cast<double>(p) / kPhases;
                const double u = x / kHalf, w = u <= -1 || u >= 1 ? 0 : 0.42 + 0.5 * dcos(kPi * u) + 0.08 * dcos(2 * kPi * u);
                const double y = x * cutoff, h = (y > -1e-9 && y < 1e-9 ? 1 : dsin(kPi * y) / (kPi * y)) * w;
                row[i] = static_cast<float>(h);
                sum += h;
            }
            for (int i = 0; i < 2 * kHalf; ++i)
                row[i] = static_cast<float>(row[i] / sum);
        }
    }
    // The value at a place between samples; get(i) gives sample i. It reads kHalf samples ahead
    template <typename Get> float read(double p, Get&& get) const
    {
        const double f = floorD(p), q = (p - f) * kPhases, qf = floorD(q);
        const auto i0 = static_cast<std::int64_t>(f) - kHalf + 1;
        const float t = static_cast<float>(q - qf);
        const float* a = &table[static_cast<std::size_t>(qf) * 2 * kHalf];
        const float* b = a + 2 * kHalf;
        float s = 0;
        for (int i = 0; i < 2 * kHalf; ++i)
            s += (a[i] + (b[i] - a[i]) * t) * get(i0 + i);
        return s;
    }

private:
    std::vector<float> table;
};

} // namespace gmvfx
