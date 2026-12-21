# Notes for developers

## Where things are

E = `source/GMVoiceFX_gml/extensions/GMVoiceFX`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMVoiceFX_API` and most of `E/*.yy` from it |
| `S/src/core` | the sound engine, no GameMaker in it: `chain` (order, crossfades, limiter, settings), `effects`, `pitch` (one voice), `stretch` (Signalsmith), `denoise` (RNNoise), `sound` (formats, rates, whole sounds, measuring), `voices` (the ready ones), `table` (all parameters and their ranges) |
| `S/src/native/GMVoiceFX_native.cpp` | the functions of the spec: checks of arguments, buffers, handles, the thread, callbacks |
| `S/third_party` | [VERSION.txt](../source/GMVoiceFX_gml/extensions/GMVoiceFX/source/third_party/VERSION.txt) says what was changed. `tools/vendor.py` puts it there |
| `tools/web` | the same C++ as WebAssembly: `build_wasm.sh` (needs emsdk), `bridge.js`, `make_web.py` -> `E/GMVoiceFX.js` |
| `scripts/GMVoiceFX_Tools` | optional arguments, WAV files, `VoicefxSound`, `VoicefxPlayer` |
| `scripts/scr_vf_*`, `objects/obj_vf_app` | demo and self-test. `tools/gen_demo_yy.py` makes their .yy files |
| `examples` | scripts for GMMicrophone and UnifiedNet. `tests/examples/make_project.py` makes a project that tries them without a microphone |

## How it works

- **Cells of 32 samples.** A chain works on a fixed grid, whatever the size of the blocks: so blocks of 1 and of 5000 samples give the same result, bit by bit. Values move in a straight line inside each cell.
- **The same bits everywhere:** `-ffp-contract=off` / `/fp:precise`, own sines and exponentials (`dmath.h`), own random numbers. The checksums of every effect and voice are compared on all platforms. Don't call `std::sin` and the like in the engine.
- **Pitch** finds the period of the voice and lays its waves closer together or further apart (TD-PSOLA). Reading each wave faster or slower moves the formants. That sounds better and comes earlier than a spectral method, but only for one voice.
- **Delay** is counted in samples and passed on: a new effect goes over from the old chain to the new one in a crossfade, and a switched-off or mixed effect delays its unchanged part.
- **In the background:** one thread, one job after the other, on a copy of the sound and of the chain. HTML5 has no thread: `gmvf_slice` works 6 ms in each frame.
- **Vocoder:** 26 bands, four at a time with SSE2 on Intel. Visual Studio doesn't do that by itself (77 ms for a second of sound before, see the README for now).

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh` (also puts the HTML5 fixes back) |
| Windows | `tools/windows/vf_build.ps1`; with Igor and the self-test: `vf_task.ps1` |
| Linux | `tools/linux/vf_build.sh` (Ubuntu 22.04 for its older glibc) |
| macOS, with the self-test | `tools/mac/vf_run_mac.sh` |
| Android | `tools/windows/vf_android.ps1`, then `vf_apk.ps1` (`-Android` and `-Runtime` say where the tools are) |
| iOS | `tools/mac/vf_ios_build.sh`, then `vf_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `run_web.sh` |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder.

## Test

- `tools/mac/core_test.sh [parts]`: the C++ alone, by measuring pitch, formants, loudness, clicks and delay. `SAN=1` adds the sanitizers.
- The demo tests itself with `GMVOICEFX_AUTOTEST=1`, `-autotest` or `?autotest=1`, with GameMaker's volume at 0. It writes `gmvoicefx_autotest_log.txt` (last line `RESULT=PASS` or `FAIL`) and a picture of each page.
- `GMVOICEFX_SPEED=1`, `-speed` or `?speed=1`: only the measurements, with 60 rounds.
- The number of checks is in `VF_CHECKS`: a run that leaves something out is no pass.
- After a change of the sound on purpose, take the new checksums from the log of one platform. All others must agree.

## Traps that cost time

- **HTML5 plays 16-bit buffer sounds wrongly** (2024.14.4): `audio_create_buffer_sound` takes `v / 32768 - 1` for the samples, as if they had no sign, so all are moved down and the lower half is cut off. `VoicefxSound.play` looks at the AudioBuffer that GameMaker makes and adds the 1 only when it is missing. Play queues take another way (a WAV in memory) and are right.
- HTML5 gives the same number to two play queues when one is freed before a later one: the tools free the last one first.
- GameMaker still holds a buffer for a moment after its sound was stopped. The tools delete it a second later.
- `VoicefxPlayer` puts at least 50 ms into the queue at once: with many small pieces the sound had dropouts.
- Play queues and buffer sounds stop at 48000 Hz.
- Visual Studio has no arrays of a changing size, which RNNoise uses.
- A header named `limits.h` hides the system's on macOS.
- extgen's C++ writes into buffers without telling GameMaker how much: `buffer_set_used_size` afterwards.
- The UnifiedNet example keeps GMMicrophone's own sending off (`TRANSMIT` 0) and encodes by itself. Taking its packets away and sending others left a moment in which an unchanged one could slip through.
