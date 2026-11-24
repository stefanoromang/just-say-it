# Debian / Linux preview — 2.12

This is a new Linux app, not the Windows executable repackaged. The first release is **preview**: source and package checks only; desktop/audio behaviour has not been tested on Linux hardware. Mac is the hands-on reference platform.

## Install

Recommended **no-admin** download: `JustSayIt-2.12.0-linux-x64-download.tar.gz`. Extract, open `JustSayIt-2.12.0-linux-x64-setup.run`, choose Run. Some desktops need **Allow executing** first; otherwise run `sh JustSayIt-2.12.0-linux-x64-setup.run`. Debian 12+ / compatible Ubuntu, x86_64 required, with a working PulseAudio/PipeWire sound service. Installation writes only your home directory, adds a menu entry and retains previous versions for rollback. No sudo, root or package-manager access.

Settings now includes five palettes and System/Light/Dark modes, transcript-free diagnostic copy and support-folder access. The Note Taker provides saved-title search and a live word/character count. Desktop policy restrictions and missing audio services are not bypassed.

The user installer bundles Python, GTK/WebKit, ffmpeg/parec and faster-whisper. The chosen speech model downloads on first use. Optional AI cleanup/Scribe needs separately installed local Ollama with `qwen2.5:1.5b`; without it raw transcription still works. Scribe does not add greetings or names automatically. The optional `.deb` is still a system install requiring administrator permission, and that route needs `/usr/share/just-say-it/setup-speech.sh` once for speech dependencies.

Launch **Just Say It** from the app menu. Start/stop Note Taker, Dictate or Scribe from the window. Set a global desktop shortcut to `just-say-it --toggle`. The in-window shortcut is Ctrl+Alt+Space. Copy the result and paste into your target app. Tray support depends on desktop shell; the main window works without a tray.

## Meeting transcripts

Enable **Add Teams / Meet captions** in the tray menu or Settings, set up the included browser extension, turn on captions/transcription in the meeting, and start capture in the extension. Only visible Teams web / Meet captions are read. Teams desktop exports can be imported as VTT/SRT/TXT. Platform names are not verified identities. Local audio is preserved separately; overlapping statements can appear in both sources.

## Automatic updates

Checks daily while running. The user-local `.run` installer is downloaded only from this repository and verified against GitHub's SHA-256 digest. Updates wait for recording, transcription and sending to finish, then install without sudo/pkexec or an admin password. No system package is modified. Updating an old system-installed `.deb` switches future launches to the user-local copy; remove the old system package later via your administrator if desired. Checks do not run while closed.

## Known differences from Mac / Windows

- No automatic call detection / calendar auto-join yet: start and stop recordings from the app or a desktop shortcut.
- No system-wide hold-to-dictate, automatic insertion, screen context, learned correction dictionary or full speaker diarisation. Use Copy; Wayland intentionally does not bypass desktop security.
- Local AI is optional Ollama, not Apple's on-device model or Windows' bundled engine.
- Linux audio, WebKit session persistence, hotkeys and package installation still need real Debian validation.

Settings and models: `~/.local/share/JustSayIt` (or `$XDG_DATA_HOME/JustSayIt`). Notes: `~/Documents/Just Say It Notes`. Audio is temporary; on a speech failure it is retained with an explicit status message to prevent data loss.
