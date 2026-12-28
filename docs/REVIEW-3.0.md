# 3.0 — supplied brand artwork and twenty practical additions

## Scope

Original user artwork retained in `assets/brand/`, converted to PNG/ICO/ICNS and wired through Mac packaging/brand views, Windows embedded icon and Linux packaging/desktop icon. No change to tiny color-coded activity icons or recording engine. Source version aligned to 3.0 / 3.0.0.

The [numbered feature checklist](FEATURES-3.0.md) distinguishes the common local Writing Desk tools from Mac-only quick navigation and Mac/Windows reading-size/saved-note controls. No new runtime dependency on Mac/Windows. Each platform uses native UI and file/clipboard APIs. Imports are explicitly requested, capped at 2 MB and leave original files unchanged; exports use native save dialogs and temporary/atomic replacement. Tool edits are explicit, with a single snapshot undo. Export scratchpad work before quitting.

Existing English/Spanish defaults, Right Command modifier rules, identity-output guard, notes lifecycle and CollectivIQ routing are not changed. Existing notes, preferences, learning/history and private screenshots were not cleared. Screenshots contain labelled synthetic text, rendered using actual production SwiftUI views, not a live call or fabricated Windows/Linux screen. README creator story is based on the app's existing stated motivations.

## Local evidence

- 202 Mac rule checks passed, including actual adaptive-theme text contrast in light/dark appearance; signed release app build and strict/deep signature verification passed.
- 130 Windows rule checks passed, including dark accent text contrast; Windows app cross-build passed. Existing compiler deprecation/DPI warnings remain.
- 16 Linux test methods, 9 caption-host tests, 5 distribution assertions and synthetic JS caption fixtures passed. These alone are not desktop/audio tests.
- 6/6 real Apple AI writing checks passed with synthetic sender/recipient context, including English/Spanish and no invented name opening. No real microphone, email or insertion was used.
- Showcase rebuilt and images inspected: production Writing Desk in light/dark mode, result card and appearance controls. Actual desk model undo is asserted by the harness. Selected Dark appearance matches the rendered appearance screenshot. The latest observed user palette is Ocean/Dark and remains unchanged.

## Release / install gates

GitHub Actions accepted a new request and all five jobs passed on the prior 2.12 commit, confirming the old account-level block is no longer present. That run is not 3.0 evidence. The 3.0 commit must separately pass Tests, Windows packaging and Linux packaging/non-root GTK startup before publishing a complete latest release. Artifact and installed-app verification will be recorded after they actually succeed; building alone is not installation.

The initial 3.0 commit `36efb1e` subsequently passed all five Tests jobs and both Linux package jobs, including non-root setup and GTK startup. The follow-up logo-inspired skin was checked separately, as recorded below. Speech/recording/routing code is unchanged by the skin.

## Mac installed, not just built

The logo-inspired build from `fb84f4a` was installed to `~/Applications/Just Say It.app` after checking the existing app was Ready, no recording was active and the Note Taker was not preparing/writing a transcript. The normal build/install quit path was used, never a force kill. The installed bundle reports 3.0, passes strict/deep signature verification and has a running process from that exact bundle path. Right Command, English `en_US` + Spanish `es_US`, and the user's current Ocean/Dark preferences were preserved. No new live microphone recording was made to test this visual change.

Mac ZIP and system package have been built; the ZIP version/resources and CRC were checked. Windows build `46084614293` passed on `fb84f4a`; downloaded Setup and stable alias have identical SHA-256 and GUI subsystem headers; portable ZIP CRC/instructions checked. Publication was gated on the final Tests and Linux runs, which subsequently passed.

## Final CI evidence on `fb84f4a`

- [Tests 46084614199](https://github.com/stefanoromang/just-say-it/actions/runs/46084614199): all five jobs passed. Mac cross-build/rules, Windows rules/build, real Windows self-test and separate standard-user install/run/uninstall/portable checks.
- Windows self-test: **20/20** passed, including synthesized speech, paste/clipboard restoration, hotkey, notes, local AI, overlay/result card and ten theme combinations. Mixed-language speech did **not** have a Spanish system voice on that runner; its entry used phrase-splitting/language unit tests, not a real Spanish recording.
- [Windows build 46084614293](https://github.com/stefanoromang/just-say-it/actions/runs/46084614293): passed; versioned Setup, identical stable alias and portable ZIP downloaded.
- [Linux build 46084614241](https://github.com/stefanoromang/just-say-it/actions/runs/46084614241): both jobs passed; user setup installed as UID 1000, bundled dependencies checked, GTK/WebKit startup and all ten theme CSS combinations parsed. Actual Writing Desk construction/change/undo asserted. Not a microphone/meeting/audio test.
- Nine finished release assets assembled and SHA-256 manifest generated. Mac ZIP and Windows portable CRC checked; Linux download archive contains exactly the standalone setup bytes. Final documentation/workflow-only commit does not change application binaries. Release attachment steps now retain already-verified assets rather than replacing them during the publication-triggered build and invalidating checksums.

## Published

[v3.0 is public and latest](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0), with all nine artifacts plus the checksum manifest uploaded before publication. GitHub reports uploaded state and SHA-256 digests for every asset. The stable Windows GUI download follows the latest-release redirect to v3.0 and returns HTTP 200. Local finished artifacts remain in `final/`; older finished deliverables were retained. Release tag targets `832261a` (application code identical to the verified `fb84f4a`, with verification documentation and release-byte protection added).

## Remaining limitations

Linux remains preview. No claim of perfect transcription, every long/overlapping meeting, all customer device policies, live Teams/Meet selectors or future automatic-update behaviour. Mac public package is locally signed, not Developer ID signed/notarized; Windows/enterprise security policy can still require approval. Native file dialogs, every DPI/accessibility setup and every palette need broader manual testing.

## 3.0.1 follow-up

[v3.0.1 is public and latest](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0.1) (tag `a20a110`). It fixes the three review findings: Windows Ollama is restricted to this PC, Mac auto-update checks build tools and folder write access first, and the screenshot helper is isolated from real preferences. Local: 205 Mac and 140 Windows checks; GitHub Tests, Windows and Linux builds all passed on `a20a110`. Ten assets (nine files + SHA-256 manifest) were uploaded before publication; all public digests match `final/3.0.1/`. The stable Windows download redirects to v3.0.1. Installed on the Mac at 3.0.1 after confirming Ready with no recording; Right Command and English + Spanish preserved.

The release-triggered Linux job failed only at its attach step (`gh` could not read git ownership inside the Debian container); its assets already existed, so nothing was missing or replaced. Fixed in `a9c2090` by passing `GH_REPO`; that fix is exercised at the next release.

## 3.0.2 — the story behind it

[v3.0.2 is public and latest](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0.2) (tag `8dc73b9`). New three-step founder story ("Ideas move at the speed of speech", "Be fully present in every meeting", "Powerful tools should belong to the people who use them"), written once in `assets/story.txt` and shown on the Mac Home screen, the Windows Home tab and Linux Settings, as well as the README. Mac, Windows and Linux tests check that the story parses into three steps, that malformed text is rejected rather than half-shown, and that the README matches the app copy word for word; the Linux bundle startup check confirms the file ships.

Local: 212 Mac and 142 Windows checks. GitHub Tests, Windows and Linux builds passed on `8dc73b9`; ten assets uploaded before publication, public digests match `final/3.0.2/`, stable Windows download redirects to v3.0.2. Both release-triggered builds succeeded, confirming the 3.0.1 Linux attach fix; asset digests unchanged afterwards. Installed on the Mac at 3.0.2 after confirming Ready and no recording; story file bundled, signature valid. The story card was checked visually in light and dark mode; the Windows and Linux story layouts were build- and test-checked, not viewed on those desktops.

## 3.0.3 — every note reaches CollectivIQ

[v3.0.3 is public and latest](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0.3) (tag `a861486`). Mac and Windows record each saved note's CollectivIQ delivery locally (`ciq-delivery.json`; note files untouched). A failure names its cause (off, signed out, offline, no response, window could not start) with the fix, as a notification and in CollectivIQ settings. Owed notes resend by themselves when idle (never while recording), on per-cause waits; notes saved while sending was off go out when it is turned on. Pre-existing notes are "older" and sent only on an explicit, confirmed click, since some may already be in CollectivIQ. Linux preview unchanged.

Local: 227 Mac checks (15 new delivery checks) and 152 Windows checks (10 new). GitHub Tests, Windows and Linux builds passed on `a861486`; both release-triggered builds passed; ten public digests match `final/3.0.3/`; stable Windows download redirects to v3.0.3. The status panel was rendered with sample data (2 waiting signed-out, 1 older) and viewed; the live installed app was viewed showing the off state: 72 notes not sent with the fix. Installed at 3.0.3 after confirming Ready and no recording; sending was left off and no note was sent. Not exercised end to end: a real signed-out, offline or timeout send against CollectivIQ.

## 3.0.4 — only what you said; every note to the Notetaker DDR

[v3.0.4 is public and latest](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0.4) (tag `ab18680`). Dictation cleanup, Scribe and the non-expanding rewrites now carry a faithfulness rule and an output check (`ScribeRules.addsContent`, same rule on Mac, Windows and Linux): output much longer than the speech, with several unspoken words, or with any unspoken name is rejected and the speaker's own rule-cleaned words are typed. Cleanup no longer receives screen or text-box content, only the spelling of names on screen. The thresholds were calibrated against the 300 local history entries (synthetic test cases only in the repository). Every note goes to the Notetaker DDR as the raw transcript; the assistant-DDR and CIQ Chat fallbacks are removed, and a missing DDR is a new failure cause with its fix (retried every 15 minutes). Older notes with no delivery record are now sent automatically, 10 per idle check.

Local: 242 Mac and 164 Windows checks, Linux and distribution tests. Real Apple on-device AI: 12/12 writing checks, including six dictations that previously grew extra content; the first run caught an unspoken screen name, which led to the name rule. GitHub Tests, Windows and Linux builds passed on `ab18680`; both release-triggered builds passed; ten public digests match `final/3.0.4/` after them; stable Windows download redirects to v3.0.4. Installed on the Mac at 3.0.4 while the app was not running; sending was turned on at the owner's request, and notes began reaching the Notetaker DDR as recorded in `ciq-delivery.json`. Not checked: Windows and Linux AI output with a real local model.

## 3.0.6 — a new look, faster text, notes that clean up after themselves

[v3.0.6 is public and latest](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0.6) (tag `ab25d0a`). It also carries the 3.0.5 changes, which were installed locally but never published.

- **Look:** light by default with one green accent; four looks (Light, Dark, SR Mode Light, SR Mode Dark) plus System, on Mac, Windows and Linux. Mac sidebar reduced to four everyday pages with the rest under "More"; Home is three step cards and one main button. Tests check 4.5 to 1 contrast for every text color on every background in all four looks, and white on the main button. The Mac window was rendered and viewed in Light, Dark, SR Mode Light and SR Mode Dark; Note Taker, Settings and Writing Desk were viewed in Light. Settings from before 3.0.6 move to Light and Green once.
- **Icon:** the notebook, pen and microphone alone, cut from the supplied artwork with Apple's on-device Vision; no tile, no caption. Viewed at 1024, 256, 64, 32 and 16 pixels on light and dark.
- **Speed, measured on the test Mac:** first dictation after the AI is cold 1.6s to 0.6s (it now wakes while the user speaks); short English enhanced writing 2.1s to 0.7s (one pass). Long enhanced writing is unchanged at about 3s. Windows starts the microphone before reading the window and no longer waits up to 1.5s for the screen read; that was not timed on Windows.
- **Enhanced writing in Spanish** was broken before this release (the check returned no output); it now stays in Spanish and drops "dile a Laura que". Real Apple on-device AI: 14 of 14 writing checks.
- **Notes:** the raw note is sent as soon as recording ends. A note is moved to the Trash only after it is seen in the Notetaker DDR conversation. The check now scrolls the conversation up to load older messages. On the owner's Mac a linked notes folder could not be listed, which stopped all checking of older notes from December 6; fixed by resolving the link.

Local: 356 Mac checks, 175 Windows checks, Linux and distribution tests. GitHub on `ab25d0a`: Tests (five jobs), Windows build and Linux build passed. Real-Windows self-test 20 of 20, including all four looks rendering; the separate job that installs, runs and uninstalls as a standard non-admin Windows user passed. Neither the installer nor the app requests administrator rights (manifest `asInvoker`, checked in the released files). Ten public files match `final/3.0.6/`; the stable Windows download redirects to v3.0.6.

Not checked: the Windows and Linux windows were not viewed on those desktops (colors and layout are covered by tests and the self-test, not by eye). Scrolling the Notetaker conversation did not load anything older than December 10 in a live test, so notes from before then cannot be confirmed by the page and stay on the computer.

## 3.0.7 — faster text handling on Mac and Windows

[v3.0.7 is public and latest](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0.7) (tag `4b7982b`). Measured with Fast Anything 3.2.0 on a copy of the text code (the tool refuses the project root because the Mac tests use linked files). Its scan gave whole-command timing only, so Apple's `sample` profiler was used to find the cause: 58% of the benchmark was `TextBrain.ruleClean`, almost all of it compiling regular expressions that were rebuilt on every call.

- **Mac:** patterns are compiled once and kept in a cache. Fast Anything verified the trial against the original: 4.11s to 1.10s, 3.74x, 7 runs each way, identical output, memory 0.81x. One converted pattern (`stripInstruction`) behaved differently when precompiled ("tell Laura the report" lost "the") and was left on the original matcher; a test caught it. The other converted patterns were compared old against new on 1,794 pattern and text pairs with no difference.
- **Windows:** `Regex.CacheSize` raised from the default 15 to 600. The same benchmark, run with .NET on the Mac: about 880ms to 200ms, identical output. Not timed on a Windows PC.
- Windows warms the speech model at startup. Mac publishes permission changes only when they change.
- Not kept: parallel cleanup of meeting notes (15.7s in order, 16.9s at once on Apple's on-device AI).

Local: 359 Mac checks, 176 Windows checks, Linux and distribution tests; real Apple on-device AI 14 of 14, so typed output is unchanged. GitHub on `4b7982b`: Tests (five jobs), Windows build and Linux build passed; real-Windows self-test 20 of 20; install, run and uninstall as a standard non-admin Windows user passed. Ten public files match `final/3.0.7/`; the stable Windows download redirects to v3.0.7. Installed on the Mac at 3.0.7 while the app was not running.

Not measured: the wait a person feels end to end. The text step is a small part of it; speech recognition and the AI take most of the time and were not changed in this release.

## 3.0.8 — Linux on Ubuntu as well as Debian

[v3.0.8 is public and latest](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0.8) (tag `47902fb`). Until now the Linux download was installed and started only on Debian 12, and Ubuntu was described as "compatible" without a test. Adding Debian 13, Ubuntu 22.04 and Ubuntu 24.04 to CI showed it failed on all three:

- **Ubuntu 22.04:** built on Debian 12, so the bundled Python needed glibc 2.36 and Ubuntu 22.04 has 2.35.
- **Ubuntu 24.04, Debian 13:** bundled libstdc++ and GLib were older than the system WebKit needs (`CXXABI_1.3.15`, `g_once_init_enter_pointer`).

Fix: build on Ubuntu 22.04 (oldest supported), and remove from the bundle the libraries every Debian and Ubuntu desktop provides (GTK, WebKit, GLib, X and Wayland, sound server, C++ runtime), using the system's own. A first attempt also removed libexpat and libffi, which broke Debian 12 (its libexpat lacks `XML_SetHashSalt16Bytes`, which Ubuntu's Python calls); both are kept bundled. Speech recognition, ffmpeg and Python stay bundled. The download went from 223 MB to 167 MB.

CI on `47902fb`, every job passed: the download installed as a non-root user, `--bundle-check` and the GTK/WebKit startup check, on Ubuntu 22.04, Ubuntu 24.04, Debian 12 and Debian 13; the `.deb` installed with `apt` on the same four; Mac build and rules; Windows build, real-Windows self-test and the standard-user install. Ten public files match `final/3.0.8/`; the stable Windows download redirects to v3.0.8. Mac installed at 3.0.8 while the app was not running.

Not tested: a person using the Linux app on real hardware with a microphone. The CI checks install, start the window and load WebKit in a virtual display; they do not record audio. Linux remains a preview.
