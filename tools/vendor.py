"""Copies the libraries into third_party and makes the small changes that give the same sound on every platform.

    python -I tools/vendor.py <signalsmith-stretch-1.4.0 folder> <linear-0.6.6 folder> <rnnoise-0.1.1 folder>

Changes in Signalsmith's files: its sines (std::polar) and random numbers come from src/core/dmath.h, because every C++ library rounds
and shuffles in its own way. RNNoise: Visual Studio has no arrays of a
changing size, so five of them get the largest size that denoise.c asks for (gmvoicefx_names.h gives its functions another prefix and our sines)."""
import pathlib
import shutil
import sys

T = pathlib.Path(__file__).resolve().parents[1] / 'source/GMVoiceFX_gml/extensions/GMVoiceFX/source/third_party'
stretch, linear, rnnoise = map(pathlib.Path, sys.argv[1:4])


def put(source, target, changes=()):
    text = source.read_text(encoding='utf-8')
    for old, new, count in changes:
        assert text.count(old) == count, f'{source.name}: {old!r} {text.count(old)} times instead of {count}'
        text = text.replace(old, new)
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(text, encoding='utf-8', newline='\n')


NOTE = '// Changed for GMVoiceFX by tools/vendor.py: sines and random numbers from core/dmath.h\n#include "core/dmath.h"\n'
S = T / 'signalsmith'
put(stretch / 'signalsmith-stretch.h', S / 'signalsmith-stretch.h', [
    ('#include "signalsmith-linear/stft.h"', NOTE + '#include "signalsmith-linear/stft.h"', 1),
    ('std::polar(', 'gmvfx::polar(', 2),
    ('SignalsmithStretch() : randomEngine(std::random_device{}()) {}', 'SignalsmithStretch() : randomEngine(1) {}', 1),
    ('std::uniform_real_distribution<Sample>', 'gmvfx::Uniform<Sample>', 1)])
put(linear / 'fft.h', S / 'signalsmith-linear/fft.h', [
    ('#include <complex>', NOTE + '#include <complex>', 1), ('std::polar(', 'gmvfx::polar(', 6)])
put(linear / 'stft.h', S / 'signalsmith-linear/stft.h')
shutil.copy(stretch / 'LICENSE.txt', S / 'LICENSE.txt')
shutil.copy(linear / 'LICENSE.txt', S / 'signalsmith-linear/LICENSE.txt')
for f in ('_kiss_fft_guts.h arch.h celt_lpc.c celt_lpc.h common.h denoise.c kiss_fft.c kiss_fft.h opus_types.h pitch.c pitch.h rnn.c rnn.h '
          'rnn_data.c rnn_data.h tansig_table.h').split():
    put(rnnoise / 'src' / f, T / 'rnnoise' / f, {
        'celt_lpc.c': [('opus_val16 xx[n];', 'opus_val16 xx[864]; /* GMVoiceFX: was n. Visual Studio has no arrays of a changing size */', 1)],
        'pitch.c': [('opus_val16 x_lp4[len>>2];', 'opus_val16 x_lp4[240]; /* GMVoiceFX: were len>>2, lag>>2 and max_pitch>>1 */', 1),
                    ('opus_val16 y_lp4[lag>>2];', 'opus_val16 y_lp4[387];', 1), ('opus_val32 xcorr[max_pitch>>1];', 'opus_val32 xcorr[294];', 1),
                    ('opus_val32 yy_lookup[maxperiod+1];', 'opus_val32 yy_lookup[385]; /* GMVoiceFX: was maxperiod+1 */', 1)]}.get(f, ()))
put(rnnoise / 'include/rnnoise.h', T / 'rnnoise/rnnoise.h')
shutil.copy(rnnoise / 'COPYING', T / 'rnnoise/COPYING')
print('done')
