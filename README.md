# GMVoiceFX

Changes voices and other sounds in GameMaker, live or beforehand: a guard on the radio, a monster, a robot, a player's own voice in a multiplayer game. Every function starts with `voicefx_`.

![One recording, six characters: here the monster says it](docs/pictures/cast.jpg)

- **21 ready voices:** deep, high, giant, monster, demon, chipmunk, robot, cyborg, alien, ghost, whisper, radio, telephone, megaphone, old radio, helmet, underwater, cave, hall, dream, and one that cleans up a microphone.
- **16 effects** for chains of your own: pitch and formants apart, vocoder, distortion, chorus, echo, reverb, equalizer, noise gate, noise removal, loudness and more.
- **Speed** without a change of pitch.
- **Everything can move** while the sound runs, without clicks.
- **A limiter is always last**, so nothing gets too loud.
- **Live:** blocks of any size from a microphone or the network, 2 to 38 ms late with the ready voices. **Beforehand:** whole sounds in the background.

```gml
// Create
sound = voicefx_wav_load("guard.wav");
player = new VoicefxPlayer(sound, { voice: VoicefxVoice.Radio, loop: true });
player.play();

// Any time: another voice, or your own chain of effects
player.set_voice(VoicefxVoice.Monster);
voicefx_effect_add(player.chain, VoicefxEffect.Echo, [VoicefxParam.Delay, 250]);

// A whole sound in the background
voicefx_sound_change_async(sound, player.chain, function(_new, _message) { if (_new != undefined) _new.play(); });

// Your own samples, for example from a microphone: 960 samples of buffer_s16, changed in place
voicefx_process(chain, buffer, 0, 960);
```

![The demo: a chain of effects while a voice plays](docs/pictures/chain.png)

[The guide](docs/GUIDE.md) explains every function and effect. [Notes for developers](docs/HANDOFF.md) say how it is built and tested.

## When to use it

**A good choice for:**

- Robots, monsters, radios and ghosts from one recorded voice, with 21 ready voices.
- Changing a player's voice live from the microphone, before it is sent to other players.
- Changing the pitch without the speed, or the speed without the pitch.

**Better with something else:**

- Echo, reverb and filters on normal game sounds: GameMaker's own audio effects cost less work and need no extension.
- A few fixed lines: change them once in a sound editor and add the finished sounds to your game.
- Hiding who somebody is: words, accent and rhythm stay, so use it for fun, not for safety.

## Do you need it?

GameMaker has effects of its own (`audio_effect_create`, on audio buses): reverb, delay, equalizer, filters, compressor, tremolo, bit crusher and gain, up to 8 on a bus. **For echo, reverb and filters on sounds that GameMaker plays, use those.** They cost less work and need no extension.

GMVoiceFX has what they can't do:

| | GameMaker | GMVoiceFX |
|---|---|---|
| Pitch without a change of speed, speed without a change of pitch | no: `audio_sound_pitch` changes both | yes |
| Formants (the size of the speaker), robot, whisper | no | yes |
| Distortion, chorus, noise gate, noise removal, levelling | no | yes |
| The changed sound as samples: to save, send or measure | no | yes |
| A microphone's sound on its way to other players | no | yes |

It plays WAV files and buffers, not sound assets: GameMaker doesn't give out their samples.

## Results of the tests

The demo tests itself: pitch, formants, loudness, clicks and delay are measured, not heard. Every effect and every voice has the same checksum on every platform.

| Platform | Checks passed | Failed | Where |
|---|---:|---:|---|
| Windows x64 | 364 | 0 | a real PC, 2027-01-01 |
| macOS arm64 | 358 | 0 | a real Mac |
| Linux x64 | 358 | 0 | Ubuntu in a virtual machine |
| Android arm64 | 358 | 0 | the emulator |
| iOS | 358 | 0 | the simulator |
| Android arm64 | 358 | 0 | a real Pixel 9, with its microphone: 20 more checks, 0 failed |
| iOS | 358 | 0 | a real iPhone 13, with its microphone: 19 more checks, 0 failed |
| HTML5 | 364 | 0 | Edge without a window, 2027-01-01 |

Six checks are new since the runs with 358: sounds made after another one was freed.

On the Android emulator, one of two timing checks of `VoicefxPlayer` failed in three runs while other work kept that computer busy: the sound was 0.23 seconds behind the clock, or had one gap. All other checks passed in every run.

The C++ alone has 259 tests with stricter measurements, and parts of them also run under the address and undefined behaviour sanitizers.

The examples for [GMMicrophone](examples/microphone_voice.gml) and [a game with voice chat](examples/network_voice.gml) were tried on Windows with a computer voice in place of the microphone and a stand-in for the network: the changed voice came out, also after the network's codec, and no unchanged packet was sent.

On 2026-12-22 the same test ran on a real Pixel 9 with its microphone (the test app in [tests/examples](tests/examples), `make_project.py --phone`). A person tapped Allow and counted out loud; nothing was played and only numbers were kept. The microphone heard speech (level -36 dB, 42% voiced, note 267 Hz). Deep lowered that note to 0.86 of it on the measure of real speech (0.79 on a clean voice). All five voices tried (deep, robot, radio, monster, whisper) kept up live at 15 to 19 ms of work for a second of sound, the slowest 20 ms block took 2.4 ms, and none went over the limiter's ceiling. Both examples ran with the real microphone (the second one in an earlier form): `MicrophoneVoice` recorded 3.00 s in 3 s, and `NetworkVoice` sent 151 packets in 3 s (14 kbit/s) that a stand-in for the other players decoded at -40 dB. Android gives exact zeros from a microphone opened just after Allow, and sometimes from one opened again: the test then opens it once more (GMMicrophone does the same).

The same day the test ran on a real iPhone 13, with Windows' computer voice counting out loud from a laptop's speaker beside it: a synthetic voice through a speaker, not a person. The microphone heard it (level -34 dB) but only 14% of it read as voiced, so the pitch was not compared. The five voices kept up live at 33 to 52 ms of work for a second of sound (the GML around them included; the slowest 20 ms block took 1.9 ms) and none went over the ceiling. `MicrophoneVoice` recorded 3.00 s in 3 s and `NetworkVoice` sent 150 packets that decoded at -28 dB. On iOS a microphone opened before the person taps Allow stays silent: the test opens a silent microphone again every 5 seconds.

On 2026-12-21 one person tried every voice in the demo on Windows, and all of them work. Nobody has compared or graded how they sound. The voices were tuned by measurements and by a speech recognizer that wrote down what they said. Listen before you decide.

**Never tried:** a real multiplayer game, a tablet, a person speaking into an iPhone, an Intel Mac, 32-bit and x86 Android, Firefox, Safari and Chrome, games compiled with YYC, and music.

## Cost

Milliseconds of one processor core for a second of sound: 48000 Hz, one channel, blocks of 20 ms. 10 ms are 1 % of a core.

| Voice | Windows PC | Mac mini, M1 | Linux (virtual machine) | HTML5, Edge on the PC |
|---|---:|---:|---:|---:|
| None | 2.3 | 1.0 | 3.2 | 4.5 |
| Clean | 34.9 | 14.9 | 38.6 | 36.3 |
| Deep | 11.5 | 4.1 | 13.1 | 16.8 |
| High | 6.3 | 2.8 | 8.3 | 8.2 |
| Giant | 25.7 | 7.7 | 27.8 | 29.5 |
| Monster | 19.3 | 6.6 | 23.5 | 19.3 |
| Demon | 25.3 | 7.6 | 28.9 | 30.4 |
| Chipmunk | 11.4 | 4.1 | 13.5 | 10.5 |
| Robot | 19.0 | 6.3 | 20.2 | 22.4 |
| Cyborg | 18.1 | 6.5 | 18.9 | 54.9 |
| Alien | 16.9 | 6.3 | 19.4 | 25.3 |
| Ghost | 34.2 | 10.7 | 37.0 | 73.2 |
| Whisper | 17.4 | 6.2 | 18.6 | 54.3 |
| Radio | 17.7 | 5.7 | 18.9 | 14.3 |
| Telephone | 13.3 | 4.0 | 13.6 | 16.9 |
| Megaphone | 18.4 | 5.0 | 20.0 | 13.9 |
| Old radio | 14.7 | 4.6 | 16.8 | 22.1 |
| Helmet | 26.2 | 7.2 | 26.3 | 25.5 |
| Underwater | 13.5 | 4.8 | 15.7 | 19.1 |
| Cave | 18.5 | 5.1 | 20.9 | 20.4 |
| Hall | 17.1 | 4.4 | 17.6 | 19.7 |
| Dream | 32.6 | 10.2 | 37.8 | 38.0 |

| Effect | Windows PC | Mac mini, M1 | Linux (virtual machine) | HTML5, Edge on the PC |
|---|---:|---:|---:|---:|
| Pitch | 7.1 | 2.9 | 9.2 | 14.6 |
| Pitch HQ | 24.5 | 9.6 | 32.5 | 26.6 |
| Gate | 3.2 | 1.6 | 4.2 | 5.7 |
| Denoise | 27.0 | 11.8 | 30.8 | 29.9 |
| EQ | 7.2 | 2.3 | 7.7 | 9.0 |
| Compressor | 3.3 | 1.9 | 5.4 | 4.0 |
| Leveller | 3.5 | 1.6 | 5.0 | 5.7 |
| Distortion | 4.8 | 1.8 | 7.2 | 5.1 |
| Crusher | 2.7 | 1.2 | 3.8 | 5.9 |
| Ring | 5.4 | 1.9 | 7.4 | 9.2 |
| Vocoder | 13.5 | 5.3 | 17.1 | 52.8 |
| Chorus | 8.8 | 3.4 | 10.3 | 11.3 |
| Tremolo | 4.1 | 1.6 | 5.3 | 12.8 |
| Echo | 4.9 | 1.7 | 6.8 | 5.4 |
| Reverb | 16.3 | 4.2 | 17.5 | 24.5 |
| Gain | 2.7 | 1.2 | 3.7 | 3.2 |

The Windows PC is a laptop from 2017 (i7-7700HQ). The other machines may have had other work. The Android emulator and the iOS simulator say nothing about a phone, so they are not here. Two channels cost up to twice as much.

`GMVOICEFX_SPEED=1` measures your own device, and so does the page "Speed" of the demo.

## Limits

- **`Pitch` is for one voice.** For music or a crowd, use `PitchHq`. That one is later (about 110 ms), dearer, and far up it wavers with voices: 12 semitones higher, a deep voice was on its note only 64 % of the time, with `Pitch` 90 %.
- **Some voices are hard to understand:** Chipmunk, Dream, Demon and Underwater did worst with the speech recognizer. It is a small one that also misheard unchanged speech, so take it as a hint. Show the words too when they matter.
- **You hear a change late.** A `VoicefxPlayer` keeps about 0.15 seconds of sound ready, on HTML5 0.5 to 0.8.
- **It doesn't hide who somebody is.** Words, accent and rhythm stay.
- Noise removal is for speech. It takes music away.
- One or two channels, 8000 to 96000 Hz. GameMaker plays up to 48000 Hz.
- It reads WAV files, not OGG or MP3.
- HTML5: background jobs work a little in each frame, so they take several times as long.

## Install

Copy these into your project: the extensions `GMVoiceFX` and `ExtensionCore`, and the scripts `GMVoiceFX_API`, `GMVoiceFX_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`. GameMaker 2024.14.

With the game, give the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).

It adds to a game:

| | |
|---|---|
| Windows | 0.39 MB |
| macOS (Intel and Apple) | 1.02 MB |
| Linux | 0.54 MB |
| Android, for each kind of processor | 0.87 to 1.21 MB |
| HTML5 | 0.26 MB, 0.18 MB as it is sent (gzip) |

## Other extensions

We looked in December 2026 in YoYo's repositories, the Marketplace, itch.io, GitHub and the forum, and found no voice changer for GameMaker. Nearby:

- YoYo's [GMEXT-FMOD](https://github.com/YoYoGames/GMEXT-FMOD) has FMOD's effects, a pitch shifter among them. It needs the FMOD engine and its licence, and has no formants and nothing for your own buffers. If your game uses FMOD anyway, try that first.
- EZAFX and AFX Library on itch.io make GameMaker's own effects easier to use.

## Demo

[source/GMVoiceFX_gml/GMVoiceFX.yyp](source/GMVoiceFX_gml/GMVoiceFX.yyp) starts with **The cast**: one recorded sentence, said by a robot, a monster, a chipmunk, a ghost and an astronaut. Then choose a voice, build a chain, change speed and pitch, and run the tests. Its two speakers, a man and a woman, say seven texts. They are computer voices, made with GMPiper.

## Support

GMVoiceFX is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE): free, also in games that you sell, with the line "Uses GMVoiceFX by Kaguva" in the credits.

Pitch HQ and speed use [Signalsmith Stretch](https://github.com/Signalsmith-Audio/signalsmith-stretch) (MIT), Denoise uses [RNNoise](https://github.com/xiph/rnnoise) (BSD): [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt). Their authors have nothing to do with GMVoiceFX and don't recommend it. Everything else is our own. Rubber Band (GPL) and SoundTouch (LGPL) were left out because of their licences.
