// Sine, exponent and logarithm that give the same bits on every platform (the C libraries' own differ in the last ones), so a sound comes
// out the same everywhere. Only + - * / and sqrt, which IEEE 754 defines exactly; everything is compiled without fused multiply-add.
#pragma once
#include <cmath>
#include <complex>
#include <cstdint>
#include <cstring>

namespace gmvfx
{

constexpr double kPi = 3.14159265358979323846;

inline double floorD(double x)
{
    const double t = static_cast<double>(static_cast<std::int64_t>(x));
    return t > x ? t - 1 : t;
}

// |r| <= pi/4
inline double sinCore(double r)
{
    const double z = r * r;
    return r * (1 + z * (-1.0 / 6 + z * (1.0 / 120 + z * (-1.0 / 5040 + z * (1.0 / 362880 + z * (-1.0 / 39916800 + z * (1.0 / 6227020800.0)))))));
}
inline double cosCore(double r)
{
    const double z = r * r;
    return 1 + z * (-0.5 + z * (1.0 / 24 + z * (-1.0 / 720 + z * (1.0 / 40320 + z * (-1.0 / 3628800 + z * (1.0 / 479001600.0 + z * (-1.0 / 87178291200.0)))))));
}
inline void sinCos(double x, double& s, double& c)
{
    const double q = floorD(x * (2 / kPi) + 0.5);
    const double r = (x - q * 1.5707963267341256) - q * 6.077100506506192e-11; // pi/2 in two parts
    const double a = sinCore(r), b = cosCore(r);
    switch (static_cast<int>(static_cast<std::int64_t>(q) & 3))
    {
    case 0: s = a; c = b; break;
    case 1: s = b; c = -a; break;
    case 2: s = -a; c = -b; break;
    default: s = -b; c = a; break;
    }
}
inline double dsin(double x)
{
    double s, c;
    sinCos(x, s, c);
    return s;
}
inline double dcos(double x)
{
    double s, c;
    sinCos(x, s, c);
    return c;
}
inline double dtan(double x)
{
    double s, c;
    sinCos(x, s, c);
    return s / c;
}

inline double dexp2(double x)
{
    if (!(x > -1000))
        return 0;
    if (x > 1000)
        x = 1000;
    const double n = floorD(x + 0.5), f = (x - n) * 0.6931471805599453;
    double t = 1;
    for (int i = 13; i > 0; --i)
        t = 1 + t * f / i;
    const std::uint64_t bits = static_cast<std::uint64_t>(static_cast<std::int64_t>(n) + 1023) << 52;
    double p;
    std::memcpy(&p, &bits, 8);
    return t * p;
}
inline double dlog2(double x)
{
    if (!(x > 1e-300))
        return -1000;
    std::uint64_t bits;
    std::memcpy(&bits, &x, 8);
    int e = static_cast<int>(bits >> 52) - 1023;
    bits = (bits & 0xFFFFFFFFFFFFFULL) | (1023ULL << 52);
    double m;
    std::memcpy(&m, &bits, 8);
    if (m > 1.4142135623730951)
    {
        m *= 0.5;
        ++e;
    }
    const double y = (m - 1) / (m + 1), z = y * y;
    double t = 0;
    for (int i = 19; i > 0; i -= 2)
        t = t * z + 1.0 / i;
    return e + 2 * y * t * 1.4426950408889634;
}
inline double dexp(double x) { return dexp2(x * 1.4426950408889634); }
inline double dlog10(double x) { return dlog2(x) * 0.30102999566398120; }
inline double fromDb(double db) { return dexp2(db * 0.16609640474436813); }
inline double toDb(double gain) { return dlog2(gain) * 6.020599913279624; }
inline double semitones(double st) { return dexp2(st / 12); }

// For Signalsmith Stretch
template <typename T> inline std::complex<T> polar(T magnitude, T phase)
{
    if (!(phase > T(-1e9) && phase < T(1e9))) // it also makes a table for size 0, before it knows the real size
        return {T(0), T(0)};
    double s, c;
    sinCos(static_cast<double>(phase), s, c);
    return {static_cast<T>(magnitude * c), static_cast<T>(magnitude * s)};
}

// Random numbers that are the same everywhere
struct Random
{
    std::uint32_t state = 0x9E3779B9u;
    explicit Random(long seed = 1) : state(static_cast<std::uint32_t>(seed) * 2654435761u + 0x9E3779B9u) {}
    std::uint32_t next()
    {
        state ^= state << 13;
        state ^= state >> 17;
        state ^= state << 5;
        return state;
    }
    float bipolar() { return static_cast<float>(static_cast<std::int32_t>(next())) * (1.0f / 2147483648.0f); } // -1 to 1
};
template <typename T> struct Uniform
{
    T lo, hi;
    Uniform(T a, T b) : lo(a), hi(b) {}
    template <typename R> T operator()(R& r) { return lo + (hi - lo) * (static_cast<T>(r.next() >> 8) * static_cast<T>(1.0 / 16777216)); }
};

} // namespace gmvfx
