// Speed without pitch, and pitch for any sound: Signalsmith Stretch, always fed in the same small steps
#pragma once
#include "effect.h"

namespace gmvfx
{

class Stretch
{
public:
    Stretch(double rate, int channels);
    ~Stretch();
    static constexpr int kStep = 64;              // samples that come out of one step
    void set(double pitch, double formant);       // factors
    void step(const float* const* in, int n, float* const* out); // n samples in, kStep out
    int behind(double speed) const;               // samples of the output
    int before() const;                           // samples that it holds of the input
    int after() const;                            // and of the output

private:
    struct Inside;
    std::unique_ptr<Inside> in_;
};

} // namespace gmvfx
