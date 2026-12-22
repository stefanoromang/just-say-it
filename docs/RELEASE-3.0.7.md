# Just Say It 3.0.7 — faster text handling on Mac and Windows

**The text step after you speak is about four times faster.** Found and verified with Fast Anything, a tool that measures a program, tries a change on a copy and only keeps it if the result is identical and measurably faster.

- **What was slow:** every dictation rebuilt the same set of text patterns from scratch (the ones that remove "um", fix spacing, apply your learned words and check the AI's answer). Building a pattern costs far more than using it.
- **Mac:** each pattern is now built once and reused. The benchmark of 800 dictations and 40 meeting notes went from 4.11 to 1.10 seconds (3.7 times faster, measured over 7 runs each way) with the same output.
- **Windows:** Windows kept only 15 patterns and rebuilt the rest each time; one dictation uses about 150. It now keeps them all. The same benchmark went from about 880 to 200 milliseconds (the Windows code was run on a Mac with .NET; not timed on a Windows PC).
- **Windows, first dictation:** the speech model now loads in the background when the app starts, instead of when you first speak.
- **Mac:** the app no longer redraws its windows every 3 seconds when nothing has changed.

Nothing about what gets typed has changed. The text rules, the AI checks and the Spanish and English behaviour are the same, and the test suites confirm it.

Tried and not kept: cleaning up a meeting note in several pieces at once. Apple's on-device AI was no faster that way (15.7 seconds in order, 16.9 at once), so notes are still cleaned in order.

Includes everything in 3.0.6: the four looks (Light, Dark, SR Mode Light, SR Mode Dark), the new icon and notes that clean up after themselves.

## Choose your download

- **Mac:** `JustSayIt-3.0.7-mac-setup.pkg` (Installer, `/Applications`) or `JustSayIt-3.0.7-mac.zip`. Apple silicon, macOS 26+. Locally signed, **not Developer ID signed/notarized**; macOS may require security confirmation.
- **Windows:** `JustSayIt-Windows-Setup.exe` (identical to `JustSayIt-Setup-3.0.7.exe`). Per-user, no administrator password needed. Portable ZIP also available.
- **Linux preview:** `JustSayIt-3.0.7-linux-x64-download.tar.gz` or the optional `.deb`.
- **Optional caption connector:** `JustSayIt-3.0.7-caption-connector.zip`.

`JustSayIt-3.0.7-SHA256SUMS.txt` lists every file's checksum.
