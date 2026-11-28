# Just Say It 3.0.1 — privacy and update fixes

A small, safe follow-up to 3.0. Same midnight-notebook design, same Writing Desk and twenty additions; your notes, languages and shortcuts are kept.

## Fixed

- **Windows: optional Ollama stays on this PC.** The Ollama address now only accepts `localhost` / loopback addresses. Remote addresses are refused in Settings, never contacted, and a previously saved one is reset to `http://localhost:11434`, so dictation, meeting text and screen context are not sent to another computer by that fallback.
- **Mac: automatic updates explain instead of failing.** Before updating, the app checks for Apple's Command Line Tools and a folder it can write to. If either is missing—for example the package installed in `/Applications`—it says why and points you to the new package here, instead of retrying a failing update.
- **Developer screenshot helper** now runs with a throwaway home folder and verifies your real preferences and history are unchanged.

## Choose your download

- **Mac:** `JustSayIt-3.0.1-mac-setup.pkg` (normal Installer, `/Applications`) or `JustSayIt-3.0.1-mac.zip`. Apple silicon, macOS 26+. Quit Just Say It after notes finish saving. Locally signed, **not Developer ID signed/notarized**; macOS may require security confirmation, and the package can request administrator authentication.
- **Windows:** `JustSayIt-Windows-Setup.exe` (identical to `JustSayIt-Setup-3.0.1.exe`). Per-user GUI install; no terminal or administrator credentials requested. Portable ZIP also available. SmartScreen and company policy may still require approval; we do not bypass them.
- **Linux preview:** `JustSayIt-3.0.1-linux-x64-download.tar.gz` with the no-sudo per-user setup; optional `.deb`. Preview, not Mac/Windows parity.
- **Optional caption connector:** `JustSayIt-3.0.1-caption-connector.zip`.

`JustSayIt-3.0.1-SHA256SUMS.txt` lists every file's checksum.

## Verified

205 Mac checks, 140 Windows checks (including new local-address and saved-address repair tests), Linux and packaging checks passed locally and on GitHub. The Windows Ollama change was compile- and unit-tested, not clicked through on a physical PC. Review important transcripts; speech and AI output are not guaranteed perfect.
