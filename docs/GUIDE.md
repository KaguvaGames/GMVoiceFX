# GMVoiceFX guide

- [Chains](#chains)
- [Play a sound with effects](#play-a-sound-with-effects)
- [Change a whole sound](#change-a-whole-sound)
- [Live sound, block by block](#live-sound-block-by-block)
- [Microphones and multiplayer games](#microphones-and-multiplayer-games)
- [Ready voices](#ready-voices)
- [The effects](#the-effects)
- [The limiter and other settings](#the-limiter-and-other-settings)
- [Sounds and WAV files](#sounds-and-wav-files)
- [Delay](#delay)
- [Errors](#errors)
- [All functions](#all-functions)

## Chains

A chain is a number. Sound goes through its effects from the first to the last, then through a limiter, which is always there.

```gml
chain = voicefx_chain_create(48000, 1);              // rate and channels of the sound
voicefx_chain_set_voice(chain, VoicefxVoice.Monster); // a ready voice,

pitch = voicefx_effect_add(chain, VoicefxEffect.Pitch, [VoicefxParam.Pitch, -5, VoicefxParam.Formant, -2]); // or your own
voicefx_effect_add(chain, VoicefxEffect.Reverb, [VoicefxParam.Seconds, 2, VoicefxParam.Mix, 0.2]);

voicefx_effect_set(chain, pitch, VoicefxParam.Pitch, -9);  // at any time, also while sound runs: no click
voicefx_effect_enable(chain, pitch, false);                // off and on: no click either

voicefx_chain_destroy(chain);                              // Clean Up
```

- **Values** take 20 ms to reach a new one (`VoicefxSetting.Ramp`, or the last argument of `voicefx_effect_set`: 2000 makes a slow slide). A value outside its range is moved into it.
- **Order matters.** What usually works: Denoise, Gate, Eq, Leveller, Compressor, then Pitch and the strange ones, then Echo and Reverb.
- **Adding, removing and `voicefx_chain_set_voice`** also go over smoothly while sound runs. A chain whose [delay](#delay) changes by it repeats or skips that much.
- `voicefx_chain_save` gives a text with everything a chain is set to: for voices that players make. `voicefx_chain_load` takes it.
- One chain is for one sound at a time, because it remembers what went through it. For two speakers, use `voicefx_chain_copy`. Between two sounds that have nothing to do with each other, call `voicefx_chain_reset`.

## Play a sound with effects

`VoicefxPlayer` sends a sound through a chain while it plays, so everything can change meanwhile.

```gml
// Create
sound = voicefx_wav_load("guard.wav");
player = new VoicefxPlayer(sound, { voice: VoicefxVoice.Radio, loop: true });
player.play();
// any time
player.set_voice(VoicefxVoice.Helmet);
player.set_speed(1.5);                     // faster, same pitch
voicefx_effect_add(player.chain, VoicefxEffect.Echo);
// Clean Up
player.destroy();
sound.destroy();
```

| Option | | At first |
|---|---|---:|
| `voice` | a `VoicefxVoice` | none |
| `chain` | your own chain, with the sound's rate and channels (at most 48000 Hz). It stays yours | made for you |
| `loop` | the echo of the end goes on over the start | `false` |
| `speed` | 0.25 to 4 | 1 |
| `gain` | GameMaker's volume for it | 1 |
| `ahead` | seconds of sound that wait in the queue | 0.12 |
| `ahead_most` | it grows up to this when frames are slow | 1 |
| `priority`, `emitter` | as for `audio_play_sound` and `audio_play_sound_on` | 100, none |

`play()`, `stop()`, `pause(true or false)`, `is_playing()`, `is_paused()`, `seek(seconds)`, `position()`, `set_voice(voice)`, `set_speed(speed)`, `destroy()`. You can read and change `gain` and `loop`. `waiting` says how many seconds lie in the queue, `gaps` how often it ran empty.

You hear a change after about 0.15 seconds, and on HTML5 after 0.5 to 0.8. When nothing has to change, `voicefx_sound_change` and `play()` of the result start at once and cost nothing while they play.

It plays WAV files and your own buffers. GameMaker doesn't give out the samples of sound assets: put the WAV file into the included files.

## Change a whole sound

```gml
voicefx_sound_change_async(sound, chain, function(_new, _message)
{
    if (_new == undefined) { show_debug_message(_message); return; }
    voice = _new;             // a VoicefxSound
    voice.play();
});
```

The chain's delay is taken off, and its echo is kept after the end (`_tail` says how much). `_speed` makes it faster or slower with the same pitch. `voicefx_sound_change` does the same at once, and the game waits: fine for a second of sound.

On desktops and phones another thread works, one job after the other. In browsers it does a little in every frame, so long sounds take several times as long as elsewhere.

## Live sound, block by block

```gml
voicefx_process(chain, buffer, 0, 960);     // 960 samples of buffer_s16, changed in place
```

Blocks can have any size, and a different one each time: the result is the same. Other formats, places and a second buffer: see the arguments. With two channels, the samples lie left, right, left, right.

`voicefx_process_stretched` takes more or fewer samples in than out, which changes the speed. `voicefx_chain_get_state` tells how loud it was and what the limiter did.

A silent block still has to go through: that is how echoes and the delayed end of a word come out.

## Microphones and multiplayer games

Both use the extension GMMicrophone by Kaguva Games. Copy the script from `examples` into your project.

- [examples/microphone_voice.gml](../examples/microphone_voice.gml): your own voice, changed, in blocks of 20 ms, with a small recorder.
- [examples/network_voice.gml](../examples/network_voice.gml): changed voices in a multiplayer game, over your own connection. The voice is changed **before** it is sent, so nobody can get the real one, and nothing changes on the server or for the listeners.

GMMicrophone already takes echo and noise out and levels the voice, so leave Denoise and `VoicefxVoice.Clean` out there.

**Let players hear themselves before they rely on it.** These effects are for play. They don't hide who somebody is: words, accent and rhythm stay, and a pitch change can be undone.

## Ready voices

`VoicefxVoice`: None, Clean, Deep, High, Giant, Monster, Demon, Chipmunk, Robot, Cyborg, Alien, Ghost, Whisper, Radio, Telephone, Megaphone, OldRadio, Helmet, Underwater, Cave, Hall, Dream.

They are chains of the effects below: after `voicefx_chain_set_voice`, `voicefx_chain_get_effects` gives the parts, and each can be changed. They suit adult voices. Children's and very low ones may need another `Pitch` or `Note`.

`Clean` is for microphones: noise away, even loudness. It isn't meant for music.

Chipmunk, Dream, Demon and Underwater can be hard to understand. Show the words too when they matter.

## The effects

`voicefx_effect_params` and `voicefx_param_info` give the same tables to your code, for sliders. `Mix` 0 is the sound as it came, 1 only the effect.

### VoicefxEffect.Pitch

Higher or lower, bigger or smaller, for **one voice** at a time. Formants and pitch move on their own. `Melody` 0 speaks everything on one `Note`, 2 makes it twice as lively. A place without a pitch (s, f, noise) keeps its sound.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Pitch` (semitones) | -24 | 24 | 0 |
| `Formant` (semitones) | -12 | 12 | 0 |
| `Melody` | 0 | 2 | 1 |
| `Note` (Hz) | 50 | 600 | 120 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.PitchHq

The same for **any** sound, also music and several voices. Later, dearer, and without `Melody`. For one voice, `Pitch` keeps the note better: far up, this one wavers.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Pitch` (semitones) | -24 | 24 | 0 |
| `Formant` (semitones) | -12 | 12 | 0 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Gate

Silence when nobody speaks: turns everything under `Threshold` down by `Range`.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Threshold` (dB) | -90 | 0 | -45 |
| `Range` (dB) | 0 | 90 | 60 |
| `Attack` (ms) | 0.1 | 100 | 2 |
| `Hold` (ms) | 0 | 1000 | 80 |
| `Release` (ms) | 5 | 2000 | 120 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Denoise

Takes fans, hiss and street noise out of **speech**. It also takes music away. `Mix` 0.7 leaves a little of the room.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Eq

Cuts at both ends (24 dB for each octave), bass, treble, and one hill or valley around `PeakHz`.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `LowCut` (Hz) | 10 | 8000 | 10 |
| `HighCut` (Hz) | 100 | 24000 | 24000 |
| `Low` (dB) | -24 | 24 | 0 |
| `Peak` (dB) | -24 | 24 | 0 |
| `PeakHz` (Hz) | 50 | 16000 | 2000 |
| `PeakWidth` (octaves) | 0.1 | 4 | 1 |
| `High` (dB) | -24 | 24 | 0 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Compressor

Turns loud places down, so that everything can be louder.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Threshold` (dB) | -60 | 0 | -20 |
| `Ratio` | 1 | 20 | 4 |
| `Attack` (ms) | 0.1 | 200 | 5 |
| `Release` (ms) | 5 | 2000 | 120 |
| `Gain` (dB) | -24 | 48 | 0 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Leveller

Brings each speaker to the same loudness, slowly. Under `Threshold` it waits, so that it doesn't bring up the noise in pauses.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Target` (LUFS) | -40 | -6 | -18 |
| `MostGain` (dB) | 0 | 40 | 20 |
| `Seconds` (s) | 0.1 | 10 | 1 |
| `Threshold` (dB) | -90 | -20 | -50 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Distortion

Overdrive (`Hardness` 0) to hard clipping (1). It works at twice the rate or more, against false tones.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Drive` (dB) | 0 | 60 | 18 |
| `Hardness` | 0 | 1 | 0 |
| `Bias` | 0 | 1 | 0 |
| `HighCut` (Hz) | 200 | 24000 | 8000 |
| `Gain` (dB) | -48 | 24 | 0 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Crusher

Few bits and a low rate, as in old consoles and phones.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Bits` | 1 | 16 | 8 |
| `Rate` (Hz) | 500 | 48000 | 8000 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Ring

Multiplies with a tone: metallic, alien.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Hz` (Hz) | 1 | 5000 | 50 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Vocoder

The voice shapes a synthesizer: `Noise` 0 is a robot on one `Note`, 1 is a whisper.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Note` (Hz) | 30 | 1000 | 110 |
| `Noise` | 0 | 1 | 0 |
| `Formant` (semitones) | -12 | 12 | 0 |
| `Release` (ms) | 2 | 500 | 12 |
| `Gain` (dB) | -24 | 24 | 0 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Chorus

Several of you. With a short `Delay` and `Feedback`: flanger, metal pipe.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Speed` (Hz) | 0.01 | 20 | 0.8 |
| `Depth` | 0 | 20 | 3 |
| `Delay` (ms) | 0.1 | 50 | 15 |
| `Feedback` | -0.95 | 0.95 | 0 |
| `Voices` | 1 | 3 | 2 |
| `Mix` | 0 | 1 | 0.5 |

### VoicefxEffect.Tremolo

Louder and quieter, in waves.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Speed` (Hz) | 0.05 | 60 | 5 |
| `Depth` | 0 | 1 | 0.5 |
| `Mix` | 0 | 1 | 1 |

### VoicefxEffect.Echo

Repeats. `Width` 1 lets them jump from side to side in stereo.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Delay` (ms) | 1 | 2000 | 300 |
| `Feedback` | 0 | 0.95 | 0.4 |
| `HighCut` (Hz) | 200 | 24000 | 4000 |
| `LowCut` (Hz) | 10 | 4000 | 80 |
| `Width` | 0 | 1 | 0 |
| `Mix` | 0 | 1 | 0.3 |

### VoicefxEffect.Reverb

The sound of a room: how long (`Seconds`), how large (`Size`), how late (`Delay`).

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Seconds` (s) | 0.1 | 20 | 1.5 |
| `Size` | 0 | 1 | 0.5 |
| `Delay` (ms) | 0 | 200 | 10 |
| `HighCut` (Hz) | 200 | 24000 | 5000 |
| `LowCut` (Hz) | 10 | 4000 | 80 |
| `Width` | 0 | 1 | 1 |
| `Mix` | 0 | 1 | 0.3 |

### VoicefxEffect.Gain

Louder or quieter.

| VoicefxParam | From | To | At first |
|---|---:|---:|---:|
| `Gain` (dB) | -80 | 48 | 0 |
| `Mix` | 0 | 1 | 1 |

## The limiter and other settings

`voicefx_chain_set_setting(chain, setting, value)`

| VoicefxSetting | | At first |
|---|---|---:|
| `InputGain` | dB before the first effect | 0 |
| `OutputGain` | dB before the limiter | 0 |
| `Ceiling` | dB: no sample comes out louder than this | -1 |
| `LimiterRelease` | ms until it lets go | 100 |
| `Ramp` | ms that values take to a new one | 20 |

The limiter looks 2 ms ahead, turns the sound down in time, and never cuts it off. It can't be removed. Below the ceiling it does nothing.

## Sounds and WAV files

`VoicefxSound` is a buffer with its `rate`, `channels`, `format`, `offset`, `frames` and `seconds`. `destroy()` also deletes the buffer.

- `voicefx_wav_load(path)` reads WAV files of 8, 16, 24 and 32 bits, and of 32 and 64-bit numbers. Compressed ones (ADPCM, MP3) are refused.
- `new VoicefxSound(buffer, 48000)` makes one from your own samples.
- `voicefx_sound_convert` changes rate, channels and format.
- `voicefx_wav_save` writes 16 bits.
- `voicefx_sound_measure` tells peak, loudness (LUFS), the middle pitch in Hz and more.
- `play()` uses GameMaker's audio. GameMaker plays at most 48000 Hz, so faster sounds are converted for playing.

## Delay

`voicefx_chain_get_delay` gives the milliseconds from the way in to the way out. The tests measure that it is true.

| | ms |
|---|---:|
| the limiter, always | 2 |
| Pitch | about 34 |
| Denoise | about 21 (23 at 16000 Hz) |
| Pitch HQ | about 108 |
| changing the speed | about 85 |
| all others | 0, or a fraction of one |

Talking together works well up to about 150 ms in all. The microphone, the network and the loudspeaker need their share too.

An effect with `Mix` under 1 delays the unchanged part as well, so both stay together. A switched-off effect keeps its delay.

## Errors

Functions that return a number give a negative `VoicefxError` when something is wrong, the others `undefined`, `false` or `""`. `voicefx_last_error()` says why, in words. Nothing stops the game, except a wrong option name of `VoicefxPlayer`.

`voicefx_get_chain_count()` finds chains that were never destroyed.

## All functions

Arguments in [ ] can be left out. The comment above each function in the script says more.

### General

| | |
|---|---|
| `voicefx_get_version()` | "GMVoiceFX 1.0.0" |
| `voicefx_is_ready()` | `false` only on HTML5, for a moment at the start in some browsers |
| `voicefx_last_error()` | what went wrong in the last call, or "" |
| `voicefx_last_error_code()` | the same as a `VoicefxError` |
| `voicefx_get_chain_count()` | chains that are open |
| `voicefx_shutdown()` | destroys all chains and stops all jobs. Runs by itself at the end of the game |

### Chains

| | |
|---|---|
| `voicefx_chain_create(rate, channels)` | 8000 to 96000 Hz, 1 or 2 channels |
| `voicefx_chain_exists(chain)` |  |
| `voicefx_chain_destroy(chain)` |  |
| `voicefx_chain_copy(chain)` | a second one with the same effects and values |
| `voicefx_chain_clear(chain)` | takes all effects out |
| `voicefx_chain_reset(chain)` | forgets the sound in it |
| `voicefx_chain_set_voice(chain, voice)` | a ready voice in place of all effects |
| `voicefx_chain_set_setting(chain, setting, value)` |  |
| `voicefx_chain_get_setting(chain, setting)` |  |
| `voicefx_chain_get_delay(chain)` | ms |
| `voicefx_chain_get_tail(chain)` | seconds of echo after the end |
| `voicefx_chain_get_state(chain)` | `in_peak`, `in_level`, `out_peak`, `out_level` (dB, -120 = silence), `reduction` (dB), `delay` (ms). Levels are of the sound since the last call |
| `voicefx_chain_get_effects(chain)` | their numbers, first to last |
| `voicefx_chain_find(chain, type)` | the first effect of a type, or 0 |
| `voicefx_chain_save(chain)` | a text |
| `voicefx_chain_load(chain, text)` | `true` when it worked |

### Effects

| | |
|---|---|
| `voicefx_effect_add(chain, type, [values], [index])` | returns its number. `values`: a parameter, its value, and so on |
| `voicefx_effect_set(chain, effect, param, value, [ramp])` | `ramp` in ms |
| `voicefx_effect_get(chain, effect, param)` | the value set last |
| `voicefx_effect_remove(chain, effect)` |  |
| `voicefx_effect_enable(chain, effect, on)` |  |
| `voicefx_effect_is_enabled(chain, effect)` |  |
| `voicefx_effect_get_type(chain, effect)` |  |
| `voicefx_effect_get_delay(chain, effect)` | ms |
| `voicefx_effect_get_meter(chain, effect)` | Pitch: the note it hears in Hz. Gate, Compressor, Leveller: dB up or down now. Denoise: 0 to 1, how much it is a voice |

### What there is

| | |
|---|---|
| `voicefx_voice_count()` |  |
| `voicefx_voice_name(voice)` | "monster" |
| `voicefx_effect_count()` |  |
| `voicefx_effect_name(type)` | "reverb" |
| `voicefx_effect_params(type)` | an array of `VoicefxParam` |
| `voicefx_param_info(type, param)` | `name`, `unit`, `lowest`, `highest`, `normal`, `logarithmic` |

### Blocks

| | |
|---|---|
| `voicefx_process(chain, source, [offset], [frames], [format], [destination], [destination_offset], [destination_format])` | returns the frames written |
| `voicefx_process_stretched(chain, source, offset, frames, format, destination, destination_offset, destination_frames, [destination_format])` | another speed |
| `voicefx_measure(buffer, rate, [channels], [format], [offset], [frames])` | `seconds`, `peak`, `level`, `loudness`, `note`, `voiced`, `clipped` |
| `voicefx_format_bytes(format)` | bytes of one sample |

### Sounds

| | |
|---|---|
| `new VoicefxSound(buffer, rate, [channels], [format], [offset], [frames])` | `play([loop], [gain], [priority])`, `destroy()` |
| `voicefx_wav_load(path)` | a VoicefxSound |
| `voicefx_wav_read(buffer, [offset], [size])` | the same from a buffer |
| `voicefx_wav_info(buffer, [offset], [size])` | `format`, `channels`, `rate`, `frames`, `offset` |
| `voicefx_wav_write(sound)` | a new buffer with a WAV file |
| `voicefx_wav_save(sound, path)` |  |
| `voicefx_sound_convert(sound, rate, [channels], [format])` | a new sound |
| `voicefx_sound_measure(sound)` | as `voicefx_measure` |
| `voicefx_sound_change(sound, chain, [speed], [tail], [format])` | a new sound, now |
| `voicefx_sound_change_async(sound, chain, callback, [speed], [tail], [format])` | in the background. Returns a job |
| `voicefx_job_progress(job)` | 0 to 1, under 0 when it is over |
| `voicefx_job_cancel(job)` |  |
| `new VoicefxPlayer(sound, [options])` | [see above](#play-a-sound-with-effects) |
