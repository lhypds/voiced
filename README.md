# Voiced

**English** | [中文](docs/README.zh-CN.md) | [日本語](docs/README.ja.md)

Voiced is a native macOS app for local, real-time speech recognition. It listens to any Core Audio input device, including microphones and Loopback or BlackHole virtual devices, and shows the transcript sentence by sentence with timestamps. Audio and transcripts never leave the machine.

## Models

Recognition runs on WhisperKit Core ML models. Four are available in Settings, listed by model name:

| Model | Source | Notes |
| --- | --- | --- |
| Whisper Large v3 Turbo (default) | OpenAI, 632 MB | Faster responses, lower load. Suited to live captions and lower-end Macs. |
| Whisper Large v3 | OpenAI, 626 MB | Better accuracy across languages at the cost of speed. |
| Belle Whisper Large v3 Turbo zh | BELLE-2, 1.5 GB | Turbo fine-tuned on Mandarin. Better Chinese vocabulary, weaker on English terms; Chinese only. |
| Kotoba Whisper v2.2 ja | Kotoba Technologies, 1.5 GB | Large v3 distilled on Japanese television speech. Better and faster on broadcast Japanese, slightly behind Large v3 on read speech; no punctuation; Japanese only. |

Each model is downloaded from Hugging Face the first time it is selected and cached locally afterwards. The OpenAI models come from [argmaxinc/whisperkit-coreml](https://huggingface.co/argmaxinc/whisperkit-coreml); the Belle model is a community Core ML conversion of [BELLE-2/Belle-whisper-large-v3-turbo-zh](https://huggingface.co/BELLE-2/Belle-whisper-large-v3-turbo-zh), hosted at [wolfofbackstreet/BELLE-2_Belle-whisper-large-v3-turbo-zh-whisperkit-4bit](https://huggingface.co/wolfofbackstreet/BELLE-2_Belle-whisper-large-v3-turbo-zh-whisperkit-4bit); the Kotoba model is a community conversion of [kotoba-tech/kotoba-whisper-v2.2](https://huggingface.co/kotoba-tech/kotoba-whisper-v2.2), hosted at [yslinear/kotoba-whisper-v2.2-coreml](https://huggingface.co/yslinear/kotoba-whisper-v2.2-coreml). Pin the recognition language to Chinese or Japanese when using them.

Recognition languages: auto detect, Chinese, English, Japanese, Korean, Spanish, French, German, Portuguese, Russian.

Interface languages: English, Chinese, Japanese, French, Spanish, German. The system language is used by default, or English when it is not one of these.

## Install

To install the latest release of the macOS app (macOS 14 or later, Apple Silicon) into `/Applications`:

```sh
curl -fsSL https://raw.githubusercontent.com/lhypds/voiced/master/get.sh | sh
```

Run it again to upgrade. `sh -s -- --version 1.0.0` pins a release, `--prefix DIR` installs somewhere else, and `--uninstall` removes the app. The voiced service and the `voiced` command are not in the release: build them from a clone, as described below.

## Build and run

Requires macOS 14 or later. Apple Silicon is recommended. `./setup.sh` installs what the build needs: the Xcode command line tools, Rust for the voiced service, and Claude Code for Run mode if you want it (the iOS app also needs Xcode, from the App Store). On Windows only the voiced service runs: `setup.bat`, then `install.bat`, which also installs a `voiced` command with the service's commands alone (see [service/README.md](service/README.md)).

```sh
./macos/Scripts/build-app.sh
open macos/.build/Voiced.app
```

`start.sh`, `stop.sh` and `restart.sh` in `macos/` do the same and rebuild when needed.

`./install.sh` installs the `voiced` command at `/usr/local/bin/voiced`, a link to [`./voiced`](voiced). `voiced service start` starts the voiced service (the folder Claude Code runs in is set on the iPhone). `voiced service`, `voiced macos` and `voiced ios` build, start, stop or restart each part, and `voiced build` and `voiced restart` do it for a part or all of them; leave out the part or the action to pick it with the arrow keys. `voiced` on its own lists them all. `./uninstall.sh` removes it. The same installer is in the app's Voiced menu as "Install 'voiced' Command".

The first launch asks for microphone access. macOS treats virtual audio devices as microphone input too, so the permission is needed even without a physical microphone.

## Capturing audio from other apps

1. In Loopback, create a virtual device and add the target app to its Sources. Or install BlackHole and create a Multi-Output Device in Audio MIDI Setup.
2. Launch Voiced and pick the virtual device under Input in the sidebar.
3. Pin the language you use most for better accuracy. Choose Auto detect when the content switches languages often.
4. Click the microphone button to start and the stop button to finish.

With BlackHole, use a Multi-Output Device that routes to both the speakers and BlackHole if you still want to hear the audio.

## Settings

- Recognition engine, recognition language and interface language.
- Translation: each sentence is translated into a chosen language (the same six the interface comes in) and shown in the same bubble as the original. The original is the main text and the translation sits under it in smaller grey type; "Main text" swaps them. Translation runs on the Mac through the system's Translation framework (macOS 15 or later), so nothing leaves the machine; the first use of a language asks to download its language pack. Off by default. Translations are saved with the transcript.
- Keep window on top: the window stays in front when you switch to other apps.
- Type from iPhone: speak into Voiced on an iPhone and have the text typed on the Mac, at whatever the cursor is in, such as the prompt of a terminal. The typing is done by voiced, a background service in [`service/`](service/README.md), so the Voiced window does not need to be open: start it with `./voiced service start` (`./install.sh` installs `voiced` as a system command), turn on "Send to Machine" in the iPhone app's General settings, then hold the microphone while you speak: what you say before letting go is sent, whether or not a recording is already running, and stays in the transcript in blue. A hold in which nothing is heard opens a blue card with the keyboard up instead, to type the command; Return adds it as a blue line, the same as a spoken one. A tap only starts or stops recording and sends nothing. On the same Wi-Fi the phone finds the Mac by itself (Bonjour) and sends each sentence once it is committed. The service pastes it into the focused app and puts the clipboard back afterwards, so it needs the Accessibility permission (System Settings → Privacy & Security → Accessibility → voiced). "Press Return after each sentence", in the card that opens from the service's menu bar icon, sends it at the prompt right away. Off by default; even when on, only what is said while the microphone is held is sent, and nothing leaves the local network.
- Clicking a row: copies the row's text (the default), or plays the record's saved audio from the moment that sentence was spoken and on through the sentences after it, with the row being heard highlighted; while it plays, a click on any row stops it. While recognizing, a click always copies.
- Timestamp: relative time or clock time, with an optional date.
- Energy threshold: sound below it is ignored. Lower it for quiet sources such as speakers picked up by a microphone.
- Measure background noise: keep quiet for 2 seconds. The room's noise is recorded for noise reduction and the threshold is set just above it, so fans or hum do not trigger recognition.
- Noise reduction: subtracts the measured background noise from the input before recognition. Available once the noise has been measured.
- Voice filter: runs a speech detection model (Silero VAD) over the input, so sound that is loud but not speech, such as background music, no longer triggers recognition or holds a sentence open. Off by default. The model (about 1 MB) is downloaded from Hugging Face when the filter is first turned on and cached next to the recognition models.
- Recognition preview: listens with the current settings and shows the input level and recognized text without writing to the transcript. Useful for tuning the threshold.
- OpenAI API key (AI page): once a key is entered, every transcript in History gets a "Summarize" action. It sends the whole transcript to OpenAI and writes the summary, in the interface language, to `summary.txt` in the record's folder, where "Open summary" shows it. Summaries and AI hints are the only features that send anything off the machine, and only when turned on or asked for. The AI page has a switch for summaries and lets each feature use its own OpenAI model, picked from a list. The key is kept in `~/.voiced/settings.json`.
- AI hints (AI page): with a key entered, this switch sends a newly recognized sentence to OpenAI, together with a few earlier lines, when it looks worth asking about: it asks a question, or mentions a name, an acronym or model number, a word the spell checker does not know, a Latin word inside Chinese or Japanese text, or a long katakana word. Everyday sentences never leave the machine. A "Web search" switch lets the model look things up on the web through OpenAI's search tool while writing a hint; it is slower, costs more and needs a model that supports search. When a sentence mentions something obscure or asks a question, a row labelled "AI" with a short explanation or answer appears at the top of the transcript, above the LIVE row. It stays while the pointer is over it and otherwise goes away after long enough to read it; click its × to dismiss it sooner. Off by default. Hints are written in the interface language unless "AI hint language" picks another.
- Recognition prompt: words the recognizer should prefer, such as names, product names and technical terms it tends to get wrong. "Edit file" opens `~/.voiced/prompt.txt` in the default text editor; put one term per line, in the language you speak. Lines starting with `#` are ignored. The file is read at the start of each recording or preview. Whisper has no hard keyword list, so the prompt only tilts the model towards these spellings; it works best for a few dozen terms and the first 223 tokens are used.

## Data on disk

Everything Voiced stores lives under `~/.voiced`:

```
~/.voiced/
  settings.json             preferences
  prompt.txt                recognition prompt: words the recognizer should prefer, one per line
  noise-profile.json        measured background noise, for noise reduction
  history/<unix time>/      one directory per history record, named after the time it was started
    transcript.json         the lines, plus one entry per recording session: start and end time,
                            input device, language, engine and the name of its audio file
    <unix time>.wav         the raw audio of all sessions, one after another (16 kHz mono 16-bit PCM)
    summary.txt             the AI summary, once asked for in the history
```

A recording session runs from the start button to the stop button. The first session of a record creates its directory and its WAV file, named after the session's start time. Every later session recorded into the same record (by selecting it in the history first) continues that file, and its entry in `transcript.json` notes the offset, in seconds, where its audio starts. The audio file is written while recording, so it is complete even if the app quits unexpectedly. A session that recognized nothing still keeps its audio; one that captured no audio at all leaves nothing behind. Deleting a record in the history removes its directory with the audio. The saved audio can be replayed through the recognizer with `VoicedSimulate` (see [docs/Develop.md](docs/Develop.md)).

Settings and history written by earlier versions (in `UserDefaults` and `~/Library/Application Support/Voiced/History/`) are moved into `~/.voiced` on the first launch.

## History

Every time a sentence is committed, the current transcript is saved automatically to `~/.voiced/history/`. The history button in the top right lists past records; selecting one puts it back on screen, and starting recognition again appends new sentences after it. The new button (plus icon) empties the screen and starts a new record; the saved records are kept. To delete a record, click the trash icon in the list.

## Development

See [docs/Develop.md](docs/Develop.md) for tests, the file-based simulator, code layout and how sentences are committed.

## References

- [WhisperKit](https://github.com/argmaxinc/argmax-oss-swift)
- [Loopback](https://rogueamoeba.com/loopback/)
- [BlackHole](https://github.com/ExistentialAudio/BlackHole)

## iOS version

A native iPhone / iPad app lives in [`ios/`](ios/README.md), with on-device microphone transcription, local history, and text sharing. Open `ios/Voiced.xcodeproj` in Xcode, choose the **Voiced iOS** scheme, and select your free Apple ID's Personal Team to run on your own device. A paid Apple Developer Program membership is not required for personal device testing. See the [iOS setup guide](ios/README.md) for signing instructions and current feature differences.

Both native apps and the file-input simulator now depend on the shared `VoicedCore` Swift Package library. See [shared-core architecture](docs/Develop.md#shared-core) for the source layout and platform adapter boundaries.
