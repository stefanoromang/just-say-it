# Just Say It 3.0 — your midnight notebook

The notebook, pen and glowing microphone now shape the whole workspace—not just its icon. Midnight-blue panels, silver edges, paper-white text and pink-to-cyan details carry through the Mac app, with matching native Windows/Linux colours and a pale-blue light mode. Your chosen accent stays yours.

## Twenty practical additions

A local **Writing Desk** brings text import/export, plain-text Copy, literal Find/Replace with match count and case sensitivity, one-step tool Undo, spacing/quote cleanup, line joining, bullet/numbered/task lists, consecutive repeated-line cleanup and leading-timestamp removal. Mac/Windows add reading-size and saved-note sorting/copy; Mac also adds quick workspace navigation. [Exact numbered scope and platform differences](https://github.com/stefanoromang/just-say-it/blob/main/docs/FEATURES-3.0.md).

The README now has actual production-view screenshots with synthetic bilingual text and Stefano Roman Gunness's three-step reason for building the app.

## Choose your download

- **Mac:** `JustSayIt-3.0-mac-setup.pkg` for the normal system Installer, or `JustSayIt-3.0-mac.zip` for the app bundle. Quit Just Say It after notes finish saving. Apple silicon and macOS 26+. Locally signed, **not Developer ID signed/notarized**; macOS may require security confirmation. The system package can request administrator authentication.
- **Windows:** `JustSayIt-Windows-Setup.exe` (identical to `JustSayIt-Setup-3.0.0.exe`). Normal GUI installation to your user account; no terminal or administrator credentials requested. A portable ZIP is also available. SmartScreen and enterprise policy may still require approval; we do not bypass them.
- **Linux preview:** `JustSayIt-3.0.0-linux-x64-download.tar.gz` contains the per-user setup and instructions. The `.run` installs in your home directory without sudo. The `.deb` is an optional system-managed alternative. Linux remains preview, not Mac/Windows feature parity.
- **Optional caption connector:** `JustSayIt-3.0-caption-connector.zip` for authorised Teams-web/Meet caption capture. Platform permissions and visible captions are required; Teams desktop uses authorised transcript import.

## Verified for this build

202 local Mac checks, 130 Windows rule checks, 16 Linux test methods, 9 caption-host checks and 6/6 real Apple writing checks passed. GitHub's final app-code run passed Mac build/rules, Windows **20/20** self-test and separate standard-user installer tests, Windows packaging, and non-root Linux bundle/GTK startup. Linux audio, all enterprise policies and live Teams/Meet selectors are not certified by those tests. `JustSayIt-3.0-SHA256SUMS.txt` lists all nine downloadable artifacts.

## Important

Speech recognition stays local after model setup. Optional CollectivIQ delivery uses your signed-in account. New Writing Desk tools run only when clicked and do not alter saved notes or send drafts. **Export the scratchpad before quitting.** Existing notes, language choices and shortcuts are retained.

This release includes the source improvements since public 2.8: bilingual readiness and retry fixes, Right Command/Shift handling, stronger no-invented-name writing safeguards, installation diagnostics and GUI-download handoffs. Review important transcripts; transcription and generated writing are not guaranteed perfect.
