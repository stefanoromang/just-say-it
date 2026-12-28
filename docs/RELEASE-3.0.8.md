# Just Say It 3.0.8 — Linux now runs on Ubuntu as well as Debian

**Ubuntu 22.04 and 24.04, and Debian 12 and 13, all tested.** On every build, GitHub installs the Linux download on each of these four systems as a normal user (no sudo) and starts the app, and installs the `.deb` on each with `apt`.

- **What was wrong:** the Linux download was only ever tested on Debian 12. When I added the other three systems to the tests, it failed to start on all of them. On Ubuntu 22.04 it was built for a newer system than Ubuntu 22.04. On Ubuntu 24.04 and Debian 13 it carried older copies of the window and web-view libraries that clashed with the newer ones those systems have.
- **What changed:** the download is now built on Ubuntu 22.04, the oldest supported system, so it runs there and on everything newer. It now uses the computer's own window and web-view libraries, which every Ubuntu and Debian desktop already has. Speech recognition, ffmpeg and Python are still included in the download.
- **The download is smaller:** the libraries the computer already has are no longer included.
- **The `.deb`** already installed on all four systems; nothing changed there.

Mac and Windows are the same as 3.0.7: the four looks, faster text handling and, on Windows, no administrator password needed.

## Choose your download

- **Mac:** `JustSayIt-3.0.8-mac-setup.pkg` (Installer, `/Applications`) or `JustSayIt-3.0.8-mac.zip`. Apple silicon, macOS 26+. Locally signed, **not Developer ID signed/notarized**; macOS may require security confirmation.
- **Windows:** `JustSayIt-Windows-Setup.exe` (identical to `JustSayIt-Setup-3.0.8.exe`). Per-user, no administrator password needed. Portable ZIP also available.
- **Linux (Ubuntu 22.04 / 24.04, Debian 12 / 13):** `JustSayIt-3.0.8-linux-x64-download.tar.gz`, which installs for your account with no sudo, or the system-wide `just-say-it_3.0.8_all.deb`.
- **Optional caption connector:** `JustSayIt-3.0.8-caption-connector.zip`.

`JustSayIt-3.0.8-SHA256SUMS.txt` lists every file's checksum.
