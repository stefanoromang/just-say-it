# Changelog

All notable changes to **Just Say It**, an original app designed and built by **Stefano Roman Gunness**.

## 3.0.8 – 2026-12-28

- **Linux runs on Ubuntu 22.04 and 24.04 and Debian 12 and 13**, each now tested on every build: the download is installed as a normal user and started, and the `.deb` is installed with `apt`. Before, only Debian 12 was tested, and the download failed to start on the other three.
- The Linux download is built on Ubuntu 22.04 (the oldest supported system) and uses the desktop's own GTK, WebKit, GLib and C++ runtime instead of bundled older copies, which clashed on Debian 13 and Ubuntu 24.04. Speech recognition, ffmpeg, Python and Python's own libexpat and libffi stay bundled.
- Mac and Windows unchanged from 3.0.7.

## 3.0.7 – 2026-12-22

- **Text handling about four times faster on Mac and Windows**, found and verified with Fast Anything. Every dictation rebuilt the same text patterns; they are now built once and reused. Mac benchmark: 4.11s to 1.10s (3.7x, 7 runs each way, identical output). Windows: .NET's default cache of 15 patterns was far smaller than the roughly 150 one dictation uses; raised to 600, benchmark about 880ms to 200ms (run with .NET on a Mac, identical output).
- Windows loads the speech model in the background at startup, so the first dictation doesn't wait for it.
- Mac no longer redraws its windows every 3 seconds when permissions haven't changed.
- `scripts/bench.sh` runs the text benchmark with synthetic text. Tests now fail if patterns stop being reused.
- Tried and not kept: cleaning meeting notes in parallel (no faster with Apple's on-device AI: 15.7s in order, 16.9s at once).

## 3.0.6 – 2026-12-21

- **New icon** on Mac, Windows and Linux: just the notebook, pen and microphone from the same artwork, on a clear background. The square tile and the small caption are gone, so it reads at tray and taskbar sizes.
- **A clean, bright new look** on Mac, Windows and Linux: near-white background, white cards, dark text and one green accent, with the same layout in dark mode. On Mac the sidebar is a short list of everyday pages (Home, Note Taker, Writing Desk, History) with the rest under "More"; Home is three step cards and one green main button. Windows opens its pages in the same order and gets the same green main button. Settings saved before this version move to Light and Green once; any later choice is kept.
- **Four looks:** Light, Dark, **SR Mode Light** and **SR Mode Dark**, plus System (follows your computer). SR Mode is the creator's own palette: neon red as the main color, with blue in light and yellow on black in dark. Pick one in Settings › Look, on Mac, Windows and Linux.
- **Faster text.** The on-device AI wakes up while you speak instead of after (first dictation measured at 0.6s instead of 1.6s on the test Mac). A short English enhanced-writing message is written in one pass (0.7s instead of 2.1s). Windows starts the microphone before it looks at the window, and no longer waits up to 1.5s for the screen read.
- **Enhanced writing in Spanish, Portuguese and Italian** stays in the language you spoke and drops "dile a Laura que…" the way English drops "tell Laura…". Before, a Spanish message could come back empty or in English.
- **Notes reach CollectivIQ sooner.** The raw note is sent as soon as the recording ends, instead of after the AI cleanup and summary (about 19 seconds per 10,000 characters, a minute or more for a long meeting).
- **Easier first screen** (Mac and Windows): a three-step "Start here" at the top. On Mac the setup checklist folds away once everything is granted.
- **Mac fix:** a "Just Say It Notes" folder that is a link to another location could not be listed, so the app saw no saved notes and never checked or sent older ones. The folder is now resolved first.
- First public release of the 3.0.5 changes below (3.0.5 was installed locally but never published).

## 3.0.5 – 2026-12-06 (not published)

- **Saved in CollectivIQ, then off your computer** (Mac, Windows, Linux preview). After Send, the app waits until the note appears in the Notetaker DDR conversation, matching its unique first line (now including the note's file name) and the start of its transcript. Only then are the note and its Raw/Smart copies moved to the Trash or Recycle Bin.
- Notes already sent by earlier versions are checked without resending and trashed when found. A note already in the conversation is never sent twice.
- A note not seen within 90 seconds stays on the computer, is not resent automatically, and can be resent with **Resend N unconfirmed notes**.

## 3.0.4 – 2026-12-03

- **Dictation types only what you said** (Mac, Windows, Linux). Prompts now forbid adding sentences, questions, answers, details or names, and every AI result is checked against your words. Output that is much longer, adds several unspoken words or adds an unspoken name is rejected, and your own cleaned-up words are typed instead. Cleanup no longer receives screen or text-box content, only the spelling of names on screen.
- Scribe and the formal, casual, shorter and grammar rewrites follow the same check, with a little more room to connect sentences. "Make it longer", "Summarize" and "Enthusiastic" are exempt because they are asked to change the text.
- **Every note goes to your Notetaker DDR**, as the raw transcript. The fallbacks to another DDR or CIQ Chat are removed. If no Notetaker DDR is found, the note waits and explains how to fix it (new cause, retried every 15 minutes).
- **Older notes are sent too**, 10 at a time while idle, once sending is on. **Send N older notes now** no longer asks for confirmation. Notes sent before 3.0.3 may arrive twice.

## 3.0.3 – 2026-11-30

- **Send every note to CollectivIQ automatically** (Mac and Windows). Each saved note's delivery is remembered locally as sent or waiting.
- When a note can't be sent, a notification and the CollectivIQ settings say **why** (turned off, signed out, offline, no response, window couldn't start) and **how to fix it**. A timeout now names its real cause instead of one generic message; repeated page-load failures are reported as offline in minutes rather than after 15.
- Waiting notes are **resent by themselves** when the app is idle (never during a recording), on a wait suited to each cause. Notes saved while sending was off go out as soon as it's turned on. **Send waiting notes now** skips the wait.
- Notes saved before this version can be sent with **Send N older notes…**, after a confirmation, since some may already be in CollectivIQ.
- A note is never queued twice in one batch, and one confirmed sent is never resent automatically.

## 3.0.2 – 2026-11-27

- New founder story, "The story behind Just Say It": why Stefano Roman Gunness built it, in three steps. Shown on the Mac Home screen, the Windows Home tab and Linux Settings, and in the README. One shared file (`assets/story.txt`) feeds every copy; tests fail if the app and README text drift apart.

## 3.0.1 – 2026-11-27

- Windows: the optional Ollama address must be on this PC (`localhost` / loopback). Remote addresses are refused in Settings, never contacted, and reset if previously saved—so dictation, meeting text and screen context stay local.
- Mac: before an automatic update, the app checks for Command Line Tools and a writable app folder. If either is missing (for example a package in `/Applications`), it explains and points to the Releases package instead of failing repeatedly.
- The screenshot helper now runs with a throwaway home folder and verifies your real preferences and history are unchanged.

## 3.0 – 2026-11-27

### A new face, from your supplied artwork
- Full logo-inspired skin: midnight-blue workspace, silver-edged raised panels, blue-black editors, paper-white text and pink/cyan details. Includes Home, sidebar, Writing Desk, Note Taker and result card on Mac, matching native Windows/Linux theme roles and a pale-blue light mode. Existing accent choices retained; recording colors unchanged.
- Notebook, pen and glowing microphone logo used as PNG/ICO/ICNS across brand surfaces and packaging. Original JPEG retained; opaque checkerboard cropped away, outer corners masked correctly. Mac workspace/sidebar/result card and Windows/Linux app icons aligned. Tiny activity/status icons stay legible and keep their existing color meanings.
- README refreshed with a three-step creator story, actual Mac production-view screenshots using synthetic bilingual text, honest platform limits and the precise 20-feature checklist.

### Twenty useful additions
- New local Writing Desk on Mac/Windows/Linux: UTF-8 import, text export, plain-text Copy, literal Find, match count, match-case option, Replace all and one-step tool undo.
- Explicit tools: clean spacing, straighten quotes, join lines, bullet list, numbered list, task checklist, consecutive repeated-line cleanup and leading-timestamp removal. They never automatically edit a recording or saved note.
- Reading-size selector on Mac/Windows, Mac quick workspace jump menu, saved-note sort/direct copy on Mac/Windows. [Full numbered scope](docs/FEATURES-3.0.md).
- Word/character counts remain local. Scratchpad stays while switching Mac sections, but must be exported before quitting. No new cloud processing or dependency at runtime on Mac/Windows. Linux remains preview.

### Verification
- Pure text-tool fixtures cover literal replacement symbols, accented names, preservation of amounts and speaker names, and list conversion. Actual Mac production-view screenshot harness also exercises tool undo with synthetic data.
- Current platform CI results are reported separately; build/rule success is not a guarantee of every desktop/meeting/install policy. No perfection or “20 new AI engines” claim.

## 2.12 – 2026-11-24

### Clearer readiness and a calmer live-note workspace
- Speech preparation is serialized. A changed language selection cannot be marked ready by an old request; failed preparations remain retryable. Home and language panels distinguish Preparing, Ready and Setup needed instead of showing a permanent preparing message after errors.
- Repeat setup/restore actions are disabled while preparing. English + Spanish defaults and the user's selected palette, appearance and hotkey are preserved.
- Sidebar shows the installed version; workspace sections reset their scroll location on navigation. Statistics use quieter system surfaces and stable digits.
- Live-note window has a clearer recording header, source strip and separate privacy footer; new-note start is disabled during setup and incoming captions update scroll position. Recording ticker continues while menus are open.
- Build script supports `--build-only`, allowing a candidate to be prepared without terminating or replacing a live recording. It does not mean the candidate is installed.
- Local checks and installation/publication limits are documented in `docs/REVIEW-2.12.md`. No assertion that software or recognition is perfect; required public CI still applies.

## 2.11 – 2026-11-24

### A cleaner bilingual workspace
- Refreshed Mac sidebar with Workspace, Writing tools and Connections sections; calmer typography, responsive shortcut cards, readiness badge, language chips and collapsible keyboard tips. Existing color palettes and system/light/dark modes are preserved.
- Home and Settings show the active language pair and offer **Restore English + Spanish**. English (`en_US`) and Spanish (`es_US`) are selected for fresh/missing Mac defaults; Windows defaults to `en` + `es`; Linux keeps the same pair.
- Explicit saved user choices—including a deliberate single language or a custom pair—are preserved rather than reset on every launch. The user's installed Mac already had English/Spanish and keeps them.
- Windows/Linux home/settings copy and language-default controls are aligned. Restore on Windows updates the displayed selectors immediately.
- Real Mac recognisers plus the app's phrase-merging code passed an English → Spanish → English synthetic speech check. Phrase-length, microphone and accent limitations still apply; no guarantee that every short code-switch is recognised perfectly.
- Versioned source/build configuration updated across Mac/Windows/Linux. Publication still requires platform CI; account-level GitHub Actions restrictions are reported rather than bypassed.

## 2.10 – 2026-11-24

### No invented name openings across AI writing
- The body-only guard now covers ordinary dictation cleanup, enhanced writing, selection editing/translation and rewrites—not just Scribe. No name, greeting, author label or signature is added merely because it is on screen or in old examples. Names deliberately supplied in message content and existing transcript speaker labels are preserved.
- Generated drafts are no longer fed back as writing-style examples. Existing history/notes are not deleted. Manual word corrections and language-use learning remain available.
- Source numbers must survive cleanup; enhanced writing falls back to the original when its number-repair attempt still fails. Prompts explicitly preserve negation/uncertainty and reject invented promises. This is tested risk reduction, not a guarantee of flawless recognition or model output.

### Right Command defaults and stable key handling (Mac)
- New/missing-key preferences default to **Right Command**; **Shift + Right Command** selects enhanced writing in either press order. Existing explicit key choices remain selectable, and the key picker is accessible from the menu.
- Physical right-modifier bits prevent Left Command from keeping a released Right Command stuck. Repeated flag events no longer reset the hold timer. Quick-tap/double-tap/triple-Shift behaviour has regression coverage.
- Dictation start/stop/cancel is serialized; notes cannot start while dictation is setting up. Failed audio startup cleans up its input tap/analyzer, and late cancelled recognition results are isolated by session.

### Responsive writing workspace
- Home and Settings show the selected dictation/enhanced shortcuts and body-only policy. The existing palettes, appearance and transcript UI are retained without unrelated features.
- Finishing a dictation uses screen context already captured while speaking; it no longer waits for unfinished OCR. No claim of a measured 50× speed-up.
- Local Mac/Windows/Linux checks and real Apple AI checks are recorded in `docs/REVIEW-2.10.md`. Public release still requires the existing GitHub checks; Actions remains account-disabled at the time of local verification.

## 2.9 – 2026-11-19

### Terminal-free Windows download path
- Found the reported “press a key” behaviour in the old repository `.cmd` launcher: it invoked PowerShell and ended in `pause`. Legacy launchers now only hand off to the compiled GUI installer download. No execution-policy override, forced process kill, security-marker removal or destructive portable fallback.
- New stable **JustSayIt-Windows-Setup.exe** release asset and prominent download link. Build checks verify both app and setup use the Windows GUI subsystem. Setup keeps lowest privileges, logs installation and no longer selects the optional AI download by default.
- Setup/install success does not imply a managed computer approves an unsigned app or can reach speech-model hosts. AppLocker/WDAC/SmartScreen and enterprise policies are not bypassed.

### Personal workspace and support
- Five saved palettes: Violet, Ocean, Forest, Rose, Amber. System/Light/Dark modes; native Mac appearance, Windows system/high-contrast respect, Linux CSS variants. Recording-status colors remain distinct from palette selection.
- Live palette/appearance controls; title search for saved notes; live result word/character counts; setup-readiness/support controls; transcript-free diagnostic copy; support-folder actions; startup/install error explanations.
- Themes cover main app, result card and Note Taker on Mac/Windows; native web content remains controlled by the website. Linux remains a preview with the documented platform gaps.
- Ten focused review/improvement entries and test coverage are recorded in `docs/REVIEW-2.9.md`. No claim of working on every restricted computer or being bug-free.

## 2.8 – 2026-11-18

### Scribe: your message, not an invented name
- Removed default email greetings, recipient-name prefixes and signatures. Screen context and learned examples no longer authorise adding a name; Scribe starts with the message itself.
- Explicitly dictated greetings remain, as do names within the message. Tested boundary guard removes context-derived greetings/name labels/sign-offs without stripping names from the body.
- More natural professional wording: keep your details, reasons, requests and numbers; avoid generic pleasantries, jargon and invented elaboration. Applied to Mac, Windows and Linux. No claim that every possible model hallucination is eliminated.

### Easier local installation
- Windows Setup remains strictly per-user, self-contained, `PrivilegesRequired=lowest` and `asInvoker`. Removed welcome/directory steps and force-close-on-upgrade. Standard-user CI checks installed and portable self-test exit codes, not just process completion.
- New Linux x86_64 per-user setup bundles Python, speech engine, GTK/WebKit and audio tools; installs under `~/.local` without sudo, pkexec or system-package changes. Speech models download on first use; optional local Ollama remains separate. Linux desktop **Allow executing / Run** may still be necessary.
- Linux automatic updates now use the official checksum-verified user installer. The `.deb` remains an optional system installation and still needs system permissions; it is not the recommended no-admin download.
- New Mac `.pkg` for `/Applications` can use macOS Installer authentication and refuses to overwrite a running app. Existing user-local/source installation remains available. App has a local signature; package is not Developer ID signed/notarized.
- Installers do not bypass SmartScreen, Gatekeeper, managed-device restrictions, execution permissions or unavailable audio services. Linux remains a preview; see platform limitations in `linux/README.md`.

## 2.7 – 2026-11-12

### Speaker-labelled meeting transcripts (optional)
- Menu/Settings: **Add Teams / Meet captions**, off by default. The included Chrome/Edge/Brave extension captures visible Teams web / Google Meet captions through local native messaging. Platform speaker names are preserved; local audio remains a separate labelled backup.
- **Import meeting transcript** accepts authorised UTF-8 VTT/SRT/TXT exports during recording, including Teams desktop exports. Unnamed speakers stay anonymous. Revised caption snapshots are updated, not duplicated; a second live browser meeting cannot mix into the recording.
- Requires one-time connector setup and per-tab capture. No meeting policy is bypassed. Selectors are best-effort, not an official unrestricted transcript API. Live Teams/Meet capture still requires validation in real meetings.

### Daily idle-safe automatic updates
- Check daily while running; automatically install published releases when recording, dictation, open result cards, active-call tracking and CollectivIQ sending are idle. Checking/installation can be disabled separately.
- Mac builds the published tag instead of main, verifies a staged app and retains the previous copy until replacement succeeds. Windows validates the official release URL and SHA-256 digest before automatic installation.
- Mac manual installation requests a clean quit instead of killing a recording. Fixed a Mac stop/start overlap and isolated late recognition callbacks by recording ID.

### Clearer desktop workspace
- Refined Mac navigation/home page, speaker-labelled caption cards, source status and explicit setup/import controls.
- Corrected local/cloud privacy wording when CollectivIQ delivery is enabled.

### New Debian preview
- GTK desktop app, local Whisper setup, optional system audio, transcript import/captions, optional Ollama writing, and the existing CollectivIQ rule.
- Daily checksum-verified `.deb` updates wait for idle. Debian's package installer may require your system password; no password is stored.
- **Not feature parity:** no automatic call detection/calendar joining, global hold key, screen context, automatic insertion or learned dictionary yet. Mac is the hands-on test platform; Debian desktop/audio and Windows interaction have not been manually validated. See `linux/README.md`.

## 2.6 – 2026-11-09

### CollectivIQ: the right notes to the right place, automatically
Every recording is now sent right away with no questions, based on the DDRs you have in CollectivIQ:
- **DDR called Notetaker** → the **raw transcript** goes to it.
- **No Notetaker, but another DDR (your assistant)** → the **AI version** goes to the first one.
- **No DDR at all** → the **AI version** goes to **CIQ Chat**, answered by **Gemini** and **Nemotron** together.
- Your DDRs are checked every time, so it adapts when one is added or removed. Settings show where the last recording went.

## 2.5 – 2026-11-09

### Speak English, Spanish, Portuguese and Italian without switching
- New **Settings › Languages you speak**: pick your main language and up to three more.
- Just Say It listens in all of them at once and picks the right language **phrase by phrase**, so you can switch in the middle of a sentence without saying so. Short switches inside a sentence are caught too. Works for dictation, Scribe and the Note Taker, on Mac and Windows.

### Smarter Scribe
- Scribe first lists every point, name, date and number you said, then writes the message from that list. It writes the actual message to the person ("tell Laura…" becomes a message to Laura), uses the screen only to know who and what you're replying to, and writes in the language of the conversation.
- It checks that no number you said is missing and fixes it if so.
- New **Scribe tone** setting (Formal by default) for more formal, logical messages.
- Dictation cleanup now also handles Spanish, Portuguese and Italian fillers and self-corrections, and fixes words misheard in the wrong language.

### Gets smarter as you use it
- Fix a word in the result card and Just Say It learns: after the same fix twice it's corrected automatically, and names you fix are recognised next time.
- It learns which languages you use most (helps with close calls) and how you write in each kind of app.
- See what it learned, remove fixes, or reset it in **Settings › Gets smarter as you use it**. Everything stays on your computer.

### Esc closes the result card
- Press **Esc** to close the result card from anywhere, even when you're typing in another app. No mouse needed.

## 2.4 – 2026-11-09

### Every call, recorded from start to finish
- **16 call apps** now start the Note Taker automatically: Microsoft Teams, Google Meet, Zoom, FaceTime, Cisco Webex, Slack Huddles, Discord, Skype, Whereby, Jitsi Meet, RingCentral (and RingCentral Video), GoTo Meeting, Zoho Meeting, Signal, WhatsApp and Telegram. Desktop apps and web calls.
- **Nothing stops the recording until the call that started it ends**: not muting, not quiet moments, not the calendar end time and not another meeting starting. A call ends when its app has used neither the microphone nor the speakers for 45 seconds.
- New **End Note Taker** button (Note Taker window, menu bar / tray, Meetings settings). After you end a call's notes, that same call isn't recorded again.
- **Automatic sending:** when a call ends or you press End Note Taker, the notes go to CollectivIQ immediately with no questions. Pick what (Both / AI version / Raw) and where (DDR / CIQ Chat) once in settings.
- **More detailed smart transcript:** each part is cleaned with the context of what came before, and checked so no lines, names or numbers are lost. Long calls are summarized part by part, then combined, so nothing in the middle is skipped.
- Calendar auto-join never interrupts a recording in progress.
- Turn each call app on or off in **Meetings › Record every live call automatically**.

## 2.3 – 2026-11-06

### CollectivIQ: choose what to send, and where
When a meeting ends or you stop the Note Taker, Just Say It asks two quick questions:
1. **What to send:** **Raw** (the transcript exactly as heard), **AI version** (your prompt + the transcript with words and logic fixed) or **Both** (raw first, then the AI version, **in the same chat**).
2. **Where:** **CIQ Chat** (a new CollectivIQ chat, answered by Nemotron) or your **DDR** (default name **Notetaker**). Just Say It opens that DDR's chat, pastes and sends.
- Set the DDR name in the CollectivIQ settings; leave it empty to always use CIQ Chat. If the DDR isn't found, the notes go to a new CIQ chat instead.

## 2.2 – 2026-10-30

### Windows: built-in local AI, always available
- The Windows app now has its **own local AI engine built in** (llama.cpp via LLamaSharp). No Ollama or other program needed, no admin rights, works offline.
- The **installer downloads the model during install** (Qwen 2.5 1.5B, 1.1 GB, checksum-verified). If that's skipped or interrupted, the app finishes the download by itself on first launch.
- Powers smart dictation cleanup, Scribe, AI Rewrite, the **smart transcript** and meeting summaries.
- **Settings › Built-in local AI:** *Fast* (Qwen 2.5 1.5B) or *Better quality* (Llama 3.2 3B, 2 GB). Ollama is still used as an optional fallback if installed.
- New self-test check runs the local AI on a real Windows machine.

## 2.1 – 2026-10-30

### CollectivIQ: answers from Nemotron, with a live preview
- Before pasting each transcript, Just Say It opens **All · Auto**, clicks **All Selected**, keeps **only Nemotron** and clicks **Apply Changes**, then pastes your prompt + transcript and presses Send.
- Choose a different model (GPT, Claude, Gemini, Grok, Llama 4, Kimi, DeepSeek, GLM, Qwen) or **Don't change** in **Answer with**.
- **Show a live preview while sending** (on by default): watch the model being chosen and the transcript sent. Turn it off for fully invisible background sending.

## 2.0 – 2026-10-30

### Notes: plain text, raw and smart transcripts
- Notes are now saved as **.txt** files. Each recording creates:
  - `<date> <title>.txt` – summary, **smart transcript** and **raw transcript** in one file
  - `<date> <title> - Raw.txt` – exactly as heard, with timestamps
  - `<date> <title> - Smart.txt` – misheard words, grammar and logic fixed so it reads clearly (same speakers and facts)

### CollectivIQ, fully in the background
- When a recording ends you choose **Smart**, **Raw** or **Both** (Both sends the raw transcript first, then the smart one).
- Sending happens **invisibly in the background**; the CollectivIQ window appears **only if you need to sign in again**.
- Notifications: **"syncing… your notes are being processed inside CollectivIQ"** when it starts, and **"sent to CollectivIQ"** about 10 seconds after the last message is posted.

### Always running, easy to see
- **Mac:** starts automatically when you log in (Settings › Start Just Say It when I log in). **Windows:** already starts with Windows, installed per user with no admin password.
- **Neon menu-bar / tray icon** that changes color with what you're doing: **cyan** ready · **pink** dictating (1 key) · **purple** Scribe (2 keys) · **green** Note Taker (Right Shift ×3) · **orange** working. Active modes pulse. Bright on both light and dark mode.
- **Flashing "JustSayIt - Note taker is active"** pill while the Note Taker records.
- **New app icon:** a glowing neon waveform.

## 1.9 – 2026-10-30

### New: record every live call automatically (Mac and Windows)
- When a **Microsoft Teams**, **Zoom** or **Google Meet** call starts (one you join, answer or start), the **Note Taker starts by itself** and records you and the other people. When the call ends, it **stops and saves the transcript** (and sends it to CollectivIQ if that's on).
- Works in the **Teams and Zoom apps** and in **Chrome, Edge, Safari, Brave, Arc and Firefox** (Google Meet, Teams on the web, Zoom web client).
- Detects calls by watching which app is using your microphone, so it reacts to real calls, not just opening the app. Recording starts after about 3 seconds and stops about 10 seconds after the call ends.
- **On by default.** Turn it off, or choose Teams / Zoom / Meet individually, in **Meetings › Record every live call automatically**.
- Works alongside calendar auto-join: a call that's already being recorded isn't recorded twice.

## 1.8 – 2026-10-29

### Documentation
- README rewritten: a full **Note Taker** guide (start/stop, what it captures, live window, saved notes, CollectivIQ hand-off, privacy and consent), the story behind the app, and a **Built with** section crediting the platforms and open-source libraries used.
- New **NOTICE.md**: authorship, third-party licenses and trademark notes.

### CollectivIQ: standard meeting-analysis prompt (Mac and Windows)
- Every note or transcript sent to CollectivIQ now starts with a detailed **16-section meeting analysis prompt**: metadata, participants, opening, chronological flow, key points, decisions, open questions, risks, blockers, solutions, resolved issues, timelines, action items (Action → Owner → Due Date), key quotes, closing and overall assessment, in plain text with nested bullets.
- The transcript follows right after **"HERE IS THE INFORMATION :"**.
- Anyone still on the old short default is switched automatically; custom prompts are kept. **Reset to the standard meeting prompt** restores it any time.

## 1.7 – 2026-10-29

### New: send recordings to CollectivIQ, inside the app (Mac and Windows)
- When a Note Taker recording finishes, the note is saved on your computer as before, then **CollectivIQ opens in a Just Say It window** (no external browser), starts a **new chat**, pastes **your prompt + the full transcript** and presses **Send**.
- Each person **signs in once** in that window with their own CollectivIQ email and password (tick **Remember me**); the window keeps them signed in. If they aren't signed in yet, the transcript is sent automatically right after they sign in.
- New **CollectivIQ** page (Mac sidebar and menu bar; Windows Note Taker tab): **Sign in to CollectivIQ**, turn it on, set your prompt, **Send my last note now**.

### Fixed
- Update checks no longer fail when GitHub's API rate limit is reached (common on shared office networks); the app falls back to the public release page. Default prompt: a meeting recap with key points, decisions, action items and open questions.

## 1.6 – 2026-10-28

### New: automatic updates (Mac and Windows)
- Just Say It checks GitHub for a new version when it starts and once a day, and offers **Install update / Later / Skip this version**.
- **Check for Updates…** in the menu bar / tray, and an **Updates** section in Settings (can be turned off).
- Mac: rebuilds from the official installer and restarts. Windows: downloads the new setup, installs silently and restarts.

### Windows: no administrator password, ever
- The app is marked to run as the normal user (`asInvoker`), so Windows never asks for an admin password to start it.
- The installer, the in-app updater and the one-line installer install **for the current user only** (`%LOCALAPPDATA%\Programs\JustSayIt`), with per-user shortcuts and startup.
- If a PC blocks setup programs, the one-line installer falls back to a **no-installer (portable) mode** automatically, or use `-Portable`.
- Fixed: the one-line installer could wait forever after installing, because it waited for the app it had just started.
- New automated check: a **standard Windows account with no admin rights** installs, runs, uninstalls and runs the portable version.

## 1.5 – 2026-10-28

### New: Meetings – auto-join your calls (Mac and Windows)
- Reads your **Google** and **Microsoft** calendars and finds **Zoom, Google Meet and Microsoft Teams** calls.
  - **Mac:** through the accounts in System Settings › Internet Accounts (choose which calendars to watch).
  - **Windows:** through each calendar's private iCal (ICS) link, including recurring meetings.
- **Joins automatically** at start time or 1/2/5 minutes early. Zoom opens straight in the Zoom app; Meet and Teams open their join screen.
- **Takes notes automatically** for each call with the Note Taker, named after the meeting and including the attendees, and stops when the meeting ends.
- Skips declined (Mac) and cancelled meetings. **Join now** button in the Meetings tab and the menu bar / tray.

### Windows fixes
- Reading the text box no longer fails when Windows is slow on first use.

### Testing
- New tests for meeting-link detection (Mac 30 checks, Windows 33) and calendar reading with recurring meetings; the Windows self-test reads a sample calendar.

## 1.4 – 2026-10-28

### New: Note Taker (Mac and Windows)
- **Press Right Shift three times** to start recording a conversation; three times again to stop.
- **Live transcript** in a floating window with a timer, labelled **Me** (your microphone) and **Others** (computer audio: the other people on a Zoom, Meet or Teams call).
- **Automatic meeting notes** when you stop: Summary, Key points, Decisions and Action items (Apple Intelligence on Mac, local Ollama on Windows).
- **Saved as Markdown** in Documents › Just Say It Notes, updated while you talk so nothing is lost.
- New **Note Taker** tab with saved notes, plus settings to turn off the shortcut or computer-audio capture.
- Everything is transcribed on your computer.

### Testing
- Windows self-test now also checks the Right Shift ×3 shortcut and conversation transcription.

## 1.3 – 2026-10-28

### Windows – important fixes
- **Fixed a crash on startup in 1.2.** Settings were set up in the wrong order. Please update.
- **Clipboard is restored correctly** after inserting text.
- **Text-box context works in more apps:** reads the focused box and selection across apps, with a fallback for classic Windows text boxes.

### Testing
- **End-to-end self-test on real Windows** (`JustSayIt.exe --selftest report.txt`): synthesizes speech and transcribes it with Whisper, reads context from a real text box, runs screen OCR, pastes text, checks clipboard restore, presses the hotkey and renders the overlay and result card. Runs on GitHub's Windows machines after every change: 11/11 checks pass.

## 1.2 – 2026-10-27

### Windows
- **Screen context:** reads the visible email or chat with Windows' built-in offline OCR, so names are spelled right and Scribe replies to the right message (Settings › "Use what's on screen as context").
- **More reliable hotkeys:** the keyboard hook now returns instantly and hands work to the app, so Windows can't silently disable the hotkey under load.
- **No more stalls:** reading the text box and browser address now runs safely in the background with a time limit, so slow apps can't freeze dictation.

### Both platforms
- Automatic tests for the text cleanup (fillers, "scratch that", spoken punctuation, dictionary, snippets, cursor fitting): 25 for each app, run on every change via GitHub Actions.

## 1.1 – 2026-10-27
- **New: Just Say It for Windows.** On-device Whisper speech recognition, optional local AI (Ollama), context detection, result card, hotkeys, dictionary, snippets, history. Installer, portable zip and one-line PowerShell install.

## 1.0 – 2026-10-27
- First release for Mac: on-device dictation, AI cleanup, Scribe, Rewrite, tone per app, context awareness, result card, dictionary, snippets, history.
