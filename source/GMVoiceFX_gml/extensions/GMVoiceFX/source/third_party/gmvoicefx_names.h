/* Included before every C file of RNNoise.
 * - Its outer names get a prefix, so that another extension with its own RNNoise (GMMicrophone has one) cannot clash with ours in one
 *   program (iOS).
 * - Its sines and logarithms come from src/core/dmath.h, so that its tables are the same on every platform. */
#ifndef GMVOICEFX_NAMES_H
#define GMVOICEFX_NAMES_H
#include <math.h>
#ifdef __cplusplus
extern "C" {
#endif
double gmvfx_sin(double x);
double gmvfx_cos(double x);
double gmvfx_log10(double x);
#ifdef __cplusplus
}
#endif
#ifndef GMVOICEFX_NAMES_ONLY
#undef sin
#undef cos
#undef log10
#define sin gmvfx_sin
#define cos gmvfx_cos
#define log10 gmvfx_log10
#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif
#endif
#define RNNOISE_EXPORT
#define compute_dense gmvfx_compute_dense
#define compute_gru gmvfx_compute_gru
#define compute_rnn gmvfx_compute_rnn
#define rnn_autocorr gmvfx_rnn_autocorr
#define rnn_fft_alloc gmvfx_rnn_fft_alloc
#define rnn_fft_alloc_arch_c gmvfx_rnn_fft_alloc_arch_c
#define rnn_fft_alloc_twiddles gmvfx_rnn_fft_alloc_twiddles
#define rnn_fft_c gmvfx_rnn_fft_c
#define rnn_fft_free gmvfx_rnn_fft_free
#define rnn_fft_free_arch_c gmvfx_rnn_fft_free_arch_c
#define rnn_fft_impl gmvfx_rnn_fft_impl
#define rnn_ifft_c gmvfx_rnn_ifft_c
#define rnn_lpc gmvfx_rnn_lpc
#define rnn_pitch_downsample gmvfx_rnn_pitch_downsample
#define rnn_pitch_search gmvfx_rnn_pitch_search
#define rnn_pitch_xcorr gmvfx_rnn_pitch_xcorr
#define rnn_remove_doubling gmvfx_rnn_remove_doubling
#define remove_doubling gmvfx_remove_doubling
#define rnnoise_model_orig gmvfx_rnnoise_model_orig
#define rnnoise_get_size gmvfx_rnnoise_get_size
#define rnnoise_get_frame_size gmvfx_rnnoise_get_frame_size
#define rnnoise_init gmvfx_rnnoise_init
#define rnnoise_create gmvfx_rnnoise_create
#define rnnoise_destroy gmvfx_rnnoise_destroy
#define rnnoise_process_frame gmvfx_rnnoise_process_frame
#endif
