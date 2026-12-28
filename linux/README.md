# Debian / Linux preview — 3.0.8

This is a native GTK/WebKit Linux app, not the Windows executable repackaged. Release 3.0.8 is **preview**: CI verified package builds, per-user installation as a non-root user, bundled dependencies, GTK/WebKit startup, text-tool construction/undo and ten theme CSS variants. This does not establish real microphone, desktop-audio or live-meeting compatibility on Linux hardware. Mac is the hands-on reference platform. See the [full platform comparison](../README.md#platform-comparison) and [release evidence](../docs/REVIEW-3.0.md).

## Install

Recommended **no-admin** download: `JustSayIt-3.0.8-linux-x64-download.tar.gz`. Extract, open `JustSayIt-3.0.8-linux-x64-setup.run`, choose Run. Some desktops need **Allow executing** first; otherwise run `sh JustSayIt-3.0.8-linux-x64-setup.run`. Ubuntu 22.04 or 24.04, or Debian 12 or 13, x86_64 required, with a working PulseAudio/PipeWire sound service. Installation writes only your home directory, adds a menu entry and retains previous versions for rollback. No sudo, root or package-manager access.

Settings now includes five palettes and System/Light/Dark modes, transcript-free diagnostic copy and support-folder access. The Note Taker provides saved-title search and a live word/character count. Desktop policy restrictions and missing audio services are not bypassed.

The midnight-blue, silver-edged theme follows the supplied notebook/microphone icon; light mode uses pale blue and white. **Writing Desk** adds local UTF-8 import (2 MB maximum), text export/copy, literal find/replace with case and match-count controls, one-step tool undo, and eight explicit cleanup/list tools. It never sends drafts automatically or edits saved notes on its own. Export scratchpad work before quitting. Linux does not yet have the Mac/Windows reading-size selector or note-sort/direct-copy controls.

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
- Audio hardware, full desktop integration, WebKit session persistence and real meeting flows still need hands-on Debian validation; CI startup/install checks cover a narrower environment.

Settings and models: `~/.local/share/JustSayIt` (or `$XDG_DATA_HOME/JustSayIt`). Notes: `~/Documents/Just Say It Notes`. Audio is temporary; on a speech failure it is retained with an explicit status message to prevent data loss.
