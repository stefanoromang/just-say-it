<p align="center">
  <img src="docs/icon.png" width="150" alt="Just Say It: notebook, pen and glowing microphone">
</p>

<h1 align="center">Just Say It</h1>

<p align="center">
  <b>Your voice. Your words. Less keyboard gymnastics.</b><br>
  Local voice typing, meeting notes and a little desk for your next big thought.<br>
  Mac · Windows · Debian/Linux preview<br><br>
  An original app designed and built by <b>Stefano Roman Gunness</b>
</p>

---

## What is Just Say It?

**Just Say It is a free, MIT-licensed desktop app for local voice typing, AI-assisted writing, meeting transcripts and text editing.** It brings three everyday jobs together:

1. **Say it:** hold a shortcut, speak naturally and release to turn your words into text. On Mac and Windows, insert into compatible focused text fields or review the result card first.
2. **Keep it:** take local meeting notes from your microphone and, optionally, computer audio. Review the live transcript, finish when you choose and keep separate raw and smart text files.
3. **Finish it:** tidy a draft in the local Writing Desk, turn lines into a list, find and replace text, then copy or export it. Optional CollectivIQ integration can take completed meeting text further.

Use it for emails, messages, rough drafts, interview notes, bilingual conversations and meeting follow-ups. It is an independent app created by **Stefano Roman Gunness**, not a cloud recording bot. There is no Just Say It subscription or built-in word allowance; performance, model availability and device resources still set practical limits.

Speech recognition runs **on your computer** after model setup. Smart writing also runs locally using the platform's available AI engine. Optional CollectivIQ delivery sends text to a separate service using your account; platform captions follow the meeting provider's own processing and permissions. Read [Privacy and local data](#privacy-and-local-data) before enabling recording or automatic delivery.

## Downloads — version 3.0.8

| Platform | Recommended download | Installation |
|---|---|---|
| **Mac** | [Mac setup package](https://github.com/stefanoromang/just-say-it/releases/download/v3.0.8/JustSayIt-3.0.8-mac-setup.pkg) · [App ZIP](https://github.com/stefanoromang/just-say-it/releases/download/v3.0.8/JustSayIt-3.0.8-mac.zip) | Apple silicon, macOS 26+. Package installs to `/Applications` and can request administrator authentication. |
| **Windows** | [JustSayIt-Windows-Setup.exe](https://github.com/stefanoromang/just-say-it/releases/latest/download/JustSayIt-Windows-Setup.exe) · [Portable ZIP](https://github.com/stefanoromang/just-say-it/releases/download/v3.0.8/JustSayIt-3.0.8-win-x64-portable.zip) | Windows 10 2004+ / 11, x64. Per-user GUI setup; no terminal or administrator credentials requested. |
| **Linux preview** (Ubuntu and Debian) | [Linux download bundle](https://github.com/stefanoromang/just-say-it/releases/download/v3.0.8/JustSayIt-3.0.8-linux-x64-download.tar.gz) · [.deb package](https://github.com/stefanoromang/just-say-it/releases/download/v3.0.8/just-say-it_3.0.8_all.deb) | **Ubuntu 22.04 and 24.04, Debian 12 and 13**, x86_64, each tested on every build. The download bundle installs for your account only, with no sudo. The `.deb` is the system-wide alternative. |

[All release files](https://github.com/stefanoromang/just-say-it/releases/tag/v3.0.8) · [SHA-256 checksums](https://github.com/stefanoromang/just-say-it/releases/download/v3.0.8/JustSayIt-3.0.8-SHA256SUMS.txt) · [Release notes](docs/RELEASE-3.0.8.md) · [Changelog](CHANGELOG.md)

**Windows, no administrator password needed:** double-click the `.exe`, then choose **Install**. It installs for your own Windows account only. Prefer not to install anything? Download the Portable ZIP, unzip it anywhere and double-click `JustSayIt.exe`. If Windows shows "Windows protected your PC", click **More info**, then **Run anyway**. Do not download **Source code** for normal installation. If you see “Press any key”, you opened an old `.cmd`/`.ps1` launcher, not the compiled installer. [Installation help](windows/INSTALL.txt).

**Security:** Mac packages are locally signed, **not Developer ID signed or notarized**; Windows installers are not publicly code-signed. Gatekeeper, SmartScreen, antivirus, AppLocker or WDAC may require confirmation or IT approval. Per-user installation does not override company policy. Do not disable security protections to run the app.

**Before upgrading:** end recordings, wait for notes and delivery to finish, and export any Writing Desk draft before restarting.

**Guide:** [Features](#features) · [Platform comparison](#platform-comparison) · [Writing Desk](#writing-desk--the-20-additions-in-30) · [Requirements](#requirements) · [Mac setup](#install-on-mac) · [Note Taker](#note-taker) · [CollectivIQ](#send-to-collectiviq) · [Meetings](#meetings-auto-join-and-take-notes) · [Windows setup](#install-on-windows) · [Linux preview](#debian--linux-preview) · [Updates](#updates) · [Privacy](#privacy-and-local-data) · [Troubleshooting](#troubleshooting) · [Build](#build-from-source) · [Tests](#tests)

## The story behind Just Say It

*Why Stefano Roman Gunness built it, in three steps.*

<img src="docs/screenshots/story.png" width="100%" alt="The story card on the Just Say It Home screen: three steps explaining why Stefano Roman Gunness built the app">

### 1. Ideas move at the speed of speech.
Great thinking shouldn't wait for typing to catch up. Stefano built Just Say It so you can hold one key, say what you mean, and see clear, polished text where you need it — in English, Spanish, or both at once.

**Speak it. Ship it.**

### 2. Be fully present in every meeting.
The best contributions come from people who are listening, not transcribing. Just Say It captures the conversation, keeps the raw record and a clean version side by side, and gets your notes where they need to go, so you can focus on the decisions that matter.

**Lead the conversation. Let the notes take care of themselves.**

### 3. Powerful tools should belong to the people who use them.
Free, private, and local-first. Your voice is processed on your own computer, your files stay yours, and every feature is built to save you time without asking for your trust in return. Stefano made it for himself and shares it so anyone can work faster and think bigger.

**Your voice. Your words. Your edge.**

> **Start now: hold your dictation key and just say it.** [Download Just Say It →](#downloads--version-303)

*The same story appears on the app's Home screen (Mac) and Home tab (Windows), and in Linux Settings. Speech and AI can still make mistakes, especially in noise or short language switches, so give important text a quick review.*

## Take a peek

The app has a **clean, bright look**: white cards on a soft grey background, dark text and one green accent for the main button and the page you're on. There are four looks in **Settings › Look**: Light, Dark, SR Mode Light and SR Mode Dark (the creator's own neon red, blue and yellow), plus System. Your choice is remembered.

<img src="docs/screenshots/home.png" width="100%" alt="Just Say It home screen in the Light look: a short sidebar, three step cards (click where you want to type, hold the key and speak, let go) and a green Start Note Taker button">

### Four looks

| Light | Dark |
|---|---|
| <img src="docs/screenshots/home.png" width="480" alt="Home screen in the Light look: white cards and a green accent"> | <img src="docs/screenshots/home-dark.png" width="480" alt="Home screen in the Dark look: charcoal cards and a green accent"> |
| **SR Mode Light** | **SR Mode Dark** |
| <img src="docs/screenshots/home-sr-light.png" width="480" alt="Home screen in SR Mode Light: neon red main button with blue numbers on a pale background"> | <img src="docs/screenshots/home-sr-dark.png" width="480" alt="Home screen in SR Mode Dark: neon red main button with yellow numbers on black"> |

### The Writing Desk

<img src="docs/screenshots/writing-desk.png" width="100%" alt="Production Mac Writing Desk with bilingual sample text, find and replace, formatting tools and export controls">

| A result worth a second look | Make yourself at home |
|---|---|
| <img src="docs/screenshots/result-card.png" width="420" alt="Branded Mac result card with synthetic English and Spanish text"> | <img src="docs/screenshots/appearance.png" width="560" alt="Mac appearance controls with five palette choices"> |

*Actual production SwiftUI views rendered on Mac with clearly labelled sample text. Not live meeting data or Windows/Linux screenshots. No private notes, chats or accounts are shown. [How these were captured](docs/BRAND.md#screenshots).*

## Features

### Voice typing and assisted writing

- **Hold, speak, release.** On Mac/Windows, type into compatible text fields in email, chat, documents and other apps. Review, edit, Insert, Copy, Rewrite or restore Raw text in the result card. Secure fields and some custom editors may require manual paste.
- **Cleaner drafts.** Local rules and available AI remove common fillers/repetitions, improve punctuation and handle spoken corrections. Say **“scratch that”**, **“new line”** or **“new paragraph”**. Important facts still need review.
- **Scribe / enhanced writing.** Turn rough spoken instructions into a message body, with configurable tone. Output guards aim to prevent invented greetings, names and signatures, while retaining names and openings you actually dictated.
- **Selection editing and translation.** On Mac/Windows, select text and dictate an editing instruction, or invoke AI Rewrite to adjust formality, length, clarity or grammar. Translation is requested explicitly; multilingual transcription is not automatic translation.
- **Context and tone.** Use the active app, accessible field/selection and optional local screen OCR to help interpret a draft. Per-app tone, custom instructions, vocabulary, replacements and spoken snippets are configurable on Mac/Windows. Availability depends on app accessibility and permissions.
- **Learning you control.** Mac/Windows keep correction and language-use learning locally. Repeated corrections can become replacements. AI-generated drafts are not automatically reused as style examples; learning is not a guarantee that a name will always be right.

### Languages that stay with the conversation

- **English + Spanish by default**, without announcing or manually switching languages. Explicit existing language choices survive upgrades; **Restore English + Spanish** is available.
- Select **up to four languages** on Mac/Windows. Mac uses available Apple on-device speech modules; Windows uses multilingual Whisper and phrase-level language detection. Linux also uses a multilingual local model.
- Supported languages depend on the speech engine, installed model and operating system. Short code-switches, accent, noise and overlapping speakers can reduce accuracy. Speech-model readiness, progress and retry controls help distinguish setup from recognition problems.

### Notes, follow-ups and a calmer workspace

- **Note Taker:** microphone and optional computer-audio transcription, a live window, source labels, local raw/smart text files and manual **End Note Taker**.
- **Optional meeting context:** authorised Teams-web/Meet captions and exported VTT/SRT/TXT transcripts can supply platform speaker names alongside the local audio transcript. This is not unrestricted access to Teams data or automatic identity verification.
- **Call and calendar assistance on Mac/Windows:** supported-call detection, calendar links and automatic note starts. Existing recordings are not stopped by the next calendar appointment or scheduled end time.
- **Optional CollectivIQ handoff:** finish a note and it goes automatically to your **Notetaker DDR**, as the raw transcript. Nowhere else. No per-recording choice dialog after setup.
- **Clean, bright design:** a simple sidebar, roomy white cards and one green main button per screen. Choose Light, Dark, SR Mode Light, SR Mode Dark or System. In Light and Dark you can also pick Green, Violet, Ocean, Rose or Amber as the accent. Recording-status colours retain their meanings.
- **Local organisation:** saved-title search, word/character counts and Mac/Windows dictation history/statistics. Mac/Windows saved notes can also be sorted and copied directly.
- **Setup support:** model readiness and retry controls, diagnostics designed to omit transcripts/account content, and links to local support files. Review any files before sharing them.

## Platform comparison

“Available” describes implemented scope, not a promise that every application, device policy or meeting works identically.

| Capability | Mac | Windows | Linux preview |
|---|---|---|---|
| Local speech | Apple SpeechAnalyzer | Whisper via Whisper.net / whisper.cpp | faster-whisper |
| Local smart writing | Apple Intelligence, when available | Built-in local AI; optional Ollama fallback | Optional separately installed Ollama |
| Default speech languages | English + Spanish | English + Spanish | English + Spanish |
| Hold / hands-free dictation | Right Command by default | Right Alt by default | Manual controls; no global hold key |
| Focused-field insertion / selection tools | Available with permissions | Available where UI Automation/paste works | Use Copy and manual paste |
| Local screen context | Optional Vision OCR + permission | Optional Windows OCR | Not implemented |
| Microphone / computer audio notes | Available; permissions required | Available; audio-device support required | Preview; PulseAudio/PipeWire monitor required |
| Automatic call detection | Supported-app heuristics | Supported-app heuristics | Not implemented |
| Calendar meeting links | macOS Calendar / EventKit | Private Google/Microsoft ICS feeds | Not implemented |
| Authorised caption connector / transcript import | Optional | Optional | Optional |
| CollectivIQ text routing | Optional | Optional | Optional |
| Writing Desk core tools | Available | Available | Available |
| Desk reading-size selector / saved-note sorting & copy | Available | Available | System controls / existing file chooser |
| Quick workspace jump | Toolbar menu | Native tabs | Native tabs |
| Learned dictionary / dictation history | Available | Available | Not implemented |
| Recommended install | Package or app ZIP | Per-user Setup EXE | Per-user setup bundle |

## Writing Desk — the 20 additions in 3.0

The Writing Desk is the no-drama space between “I said it” and “I’m ready to send it”. It is **not an AI request**: tools run locally when clicked, never silently on recordings or saved notes. Open it from the Mac sidebar or the Windows/Linux tab.

| # | Addition | What it does |
|---|---|---|
| 1 | Private Writing Desk | A scratchpad separate from your recording and saved files. |
| 2 | Import text | Load a UTF-8 draft up to 2 MB; the original stays unchanged. |
| 3 | Export `.txt` | Choose a location using the native save dialog. |
| 4 | Copy plain text | Copy the draft without document formatting. |
| 5 | Literal Find | Search text without needing regular expressions. |
| 6 | Live match count | See how many matches the current search has. |
| 7 | Match case | Decide whether capitals change the search result. |
| 8 | Replace all | Replace matching literal text; `$` is text, not a replacement template. |
| 9 | Undo tool action | Restore the snapshot before the last tool change. This is one-step tool undo, not a complete revision history. |
| 10 | Clean spacing | Tidy repeated spaces/tabs and surrounding whitespace. |
| 11 | Straighten quotes | Convert typographic quotation marks to straight quotes. |
| 12 | Join lines | Turn non-empty lines into one continuous paragraph. |
| 13 | Bullet list | Convert lines to bullets, replacing recognised existing list prefixes. |
| 14 | Numbered list | Number non-empty lines in order. |
| 15 | Task checklist | Make Markdown-style `- [ ]` tasks. |
| 16 | Remove repeated lines | Collapse consecutive exact duplicates—not every repeated sentence in a document. |
| 17 | Remove timestamps | Strip recognised leading transcript timestamps; retain speaker names and times within sentences. |
| 18 | Reading size | Small, Comfortable or Large desk text on Mac/Windows. |
| 19 | Quick workspace jump | Mac toolbar menu for moving straight to a section. |
| 20 | Saved-note sorting and copy | Mac/Windows newest/oldest/title ordering and direct note copying. |

**Export before quitting:** the scratchpad is not auto-saved or automatically sent. On Mac it stays while you switch sections; it is not a persistent notebook. Formatting intentionally changes punctuation/layout, so inspect the result and use Undo when needed. Importing another draft replaces the current text, with the previous text retained for one tool undo.

[Feature scope and verification](docs/FEATURES-3.0.md) · [Light-mode screenshot](docs/screenshots/writing-desk-light.png) · [Brand details](docs/BRAND.md)

## Requirements

| | Mac | Windows | Linux preview |
|---|---|---|---|
| System | macOS 26+ | Windows 10 2004+ / Windows 11 | Ubuntu 22.04 / 24.04, Debian 12 / 13 |
| Hardware | Apple silicon M1 or newer | x64-compatible PC; 8 GB RAM recommended | x86_64; working PulseAudio/PipeWire audio service |
| First speech setup | Apple language assets may download | Whisper model downloads once; default Small is about 470 MB | Bundled speech engine; chosen model downloads once |
| Smart writing | Apple Intelligence must be enabled/available | Default Qwen 2.5 1.5B local model, about 1.1 GB; optional alternatives | Local Ollama + configured model, installed separately |
| Computer audio | Screen Recording permission | Windows loopback capture / working audio device | Audio monitor source |
| Network after setup | Optional integrations, calendars and update checks still need it | Same | Same where implemented |

Larger speech/AI models need more memory, disk space and processing time. The Windows/Linux recommended bundles include their application runtime; source builds have separate developer requirements. Blocked model hosting can leave speech or smart writing unavailable even when installation succeeded.

## Install on Mac

**Double-click setup:** download the [Mac setup package](https://github.com/stefanoromang/just-say-it/releases/download/v3.0.8/JustSayIt-3.0.8-mac-setup.pkg) for `/Applications`. End recordings and quit Just Say It first. macOS may request administrator authentication and security confirmation: the package is **not Developer ID signed or notarized**. We do not bypass Gatekeeper.

**App ZIP:** extract [JustSayIt-3.0.8-mac.zip](https://github.com/stefanoromang/just-say-it/releases/download/v3.0.8/JustSayIt-3.0.8-mac.zip) and place the app in your chosen Applications folder. Keep one active copy so shortcuts and permissions refer to the intended installation.

**Source / user-local installation:** the following route builds to `~/Applications` rather than using the system package. Read [install-mac.sh](install-mac.sh) before running a downloaded script. It requires Apple's Command Line Tools; installing those may involve a system prompt.

Open **Terminal** and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/stefanoromang/just-say-it/main/install-mac.sh | zsh
```

Or download this repository and double-click `install-mac.sh` (or run `zsh install-mac.sh`).

The installer builds the app on your Mac and puts it in `~/Applications`. If Apple's free Command Line Tools aren't installed yet, it opens the installer for them; run it again afterwards.

**Which route updates itself?** Mac automatic updates rebuild the published release on your Mac, so they need Apple's Command Line Tools **and** a folder your account can write to. The source/user-local route in `~/Applications` meets both. A package installed in `/Applications` usually does not: there, or without the tools, the app does not attempt the update—it shows why and asks you to install the new package from Releases.

### First launch (Mac)

1. Click the **waveform icon** in the menu bar → **Open Just Say It…**
2. Click **Fix** next to:
   - **Microphone:** to hear you
   - **Accessibility:** to type into other apps and use the hotkey
   - **Screen Recording** *(optional):* for local screen context and the other side of calls
3. Click into any text box, **hold Right ⌘ Command**, talk, and let go. Add **⇧ Shift** for enhanced writing; Left Command stays available for shortcuts.

## How to use (Mac)

| Action | How |
|---|---|
| Dictate | Hold **Right ⌘ Command**, talk, let go |
| Hands-free | Double-tap **Right ⌘ Command**; tap again to finish |
| Enhanced writing / Scribe | Hold **⇧ Shift + Right ⌘ Command** (either press order) |
| Edit selected text by voice | Select text, hold **Right ⌘ Command**, say "make this shorter" |
| Rewrite selected text | **⌃⌥R**, or menu bar → Rewrite |
| Drop the last sentence | Say **"scratch that"** |
| Line breaks | Say **"new line"** / **"new paragraph"** |
| Note Taker (record a conversation) | Press **Right ⇧ Shift three times**; again to stop |
| Cancel | **Esc** |
| Close the result card | **Esc** (from anywhere, no mouse needed) |

You can change the hotkey, languages, tones, dictionary and snippets in the app window.

### Speak in several languages

**English and Spanish are selected by default** on new installations. The Home language panel shows what is active. Speak English, Spanish or switch between them without manually choosing a language; the Note Taker uses the same selection. In **Settings › Languages you speak**, add up to four languages or use **Restore English + Spanish**. Existing explicit choices are preserved on upgrades, including a deliberate single language.

Recognition chooses a language phrase by phrase. Short switches, accents and noisy microphones can still cause mistakes; this is not a guarantee of perfect transcription. Each selected Mac language may need its speech model downloaded once; Windows/Linux use multilingual speech models.

### Scribe: from what you say to a finished message

Hold **⇧ Shift + your dictation key** and say what you want, like "tell Laura yes, we can move it to Tuesday at 10, the Madrid numbers are 48 thousand euros". Scribe preserves the details and writes the message body—not "Hi Laura", your name or a signature. Screen context explains the topic, not who to invent as sender/recipient. Explicitly dictated openings and names inside the message remain. It aims for natural professional wording, not padded AI boilerplate. Choose the tone in **Settings › Scribe tone**.

**Only what you said.** Dictation types your own words, made clearer and more professional: fillers, false starts and grammar are fixed, nothing is added. If the AI adds a sentence, a question, an answer, a detail or a name you never said, its version is thrown away and your own cleaned-up words are typed instead. Cleanup no longer sees the screen text, only the spelling of names on it. Scribe and the "More formal", "More casual", "Shorter" and "Fix grammar" rewrites follow the same rule, with a little more room to connect sentences. "Make it longer", "Summarize" and "Enthusiastic" are asked to change the text, so they are exempt.

The same no-invented-opening rule is enforced for ordinary AI cleanup, editing/translation and rewrites. Generated drafts are no longer reused as writing examples. Names inside the source text and speaker labels from meeting transcripts are not blanket-deleted. Review important amounts, dates and decisions before sending; speech/AI output is not infallible.

## Note Taker

The Note Taker records and transcribes conversations such as calls, interviews, stand-ups and client meetings. Mac/Windows can produce local summaries, decisions and action items when their smart-writing engine is available. Linux preview saves the transcript and an optionally cleaned version; it does not have full meeting-summary parity.

### Teams / Google Meet captions and speaker names (optional)

Turn on **Add Teams / Meet captions** in the app menu or **Settings › Meeting intelligence**. Choose **Set up browser connector** and follow the included instructions to load the Chrome/Edge/Brave extension and register its native host. Show captions/transcription in your meeting, then click **Start capture** in the extension. Just Say It must be recording; its status changes from **Waiting** to **Connected** when text arrives.

This reads **visible Teams web / Google Meet captions**, not hidden or restricted meeting data. Organiser permissions and recording consent still apply. Names are supplied by the meeting platform, not verified identities. Capture cannot recover captions already gone from the page; website changes may require connector updates. For Teams desktop, use **Import meeting transcript** to add an authorised `.vtt`, `.srt` or UTF-8 `.txt` export while recording.

Platform text is saved in its own labelled section and included in smart notes/CollectivIQ delivery. Local audio remains a separate backup; overlapping statements can appear in both. Disabling the option stops new capture without deleting text already collected. The connector uses native messaging and local files, not an open network port. Live Teams/Meet compatibility needs real-meeting validation.

### Start and stop

| | Mac | Windows |
|---|---|---|
| Start / stop | Press **Right ⇧ Shift three times** quickly | Press **Right Shift three times** quickly |
| Also from | Menu bar → **Start Note Taker**, or the **Note Taker** page | Tray menu → **Start Note Taker**, or the **Note Taker** tab |
| Automatically | When supported-call detection is enabled and detects audio activity; optional calendar-driven starts | Same general behaviour |

Normal typing with Shift never triggers it: only three quick taps within about a second do, with no other keys pressed.

### What it captures

- **Me:** your microphone.
- **Others:** your computer's sound, which is the other people on Zoom, Google Meet, Teams or any call app. On Mac this needs the **Screen Recording** permission; on Windows it works without extra setup. You can turn it off in Settings.
- Local transcript lines carry **timestamps** and **Me / Others** audio-source labels. These do not identify every person in the room or split multiple remote speakers into named people. Platform captions/imports can add their own supplied names; those names are not verified identities.

### While you record

A floating Mac/Windows window shows the **live transcript**, elapsed time and **End Note Taker / Copy transcript** controls. A recording indicator and the **green** menu-bar/tray icon make activity visible. You can continue working in other apps; Linux preview uses its main window. Review the status to make sure recording and both requested audio sources actually started.

### When you stop

1. **The transcript is finished** and saved.
2. **Meeting notes are written locally when AI is available:** Summary, Key points, Decisions and Action items (who → what → when). Mac uses Apple Intelligence; Windows uses its built-in local AI or configured Ollama fallback. Without available AI, retain and review the raw transcript rather than expecting a polished summary.
3. **Plain-text files are saved** in **Documents › Just Say It Notes**, named with the date and meeting title:
   - `… .txt`: summary, smart transcript and raw transcript together
   - `… - Raw.txt`: the **unpolished recogniser output**, with local timestamps/source labels and any separately labelled platform captions
   - `… - Smart.txt`: the locally cleaned transcript, intended to retain speakers, facts and details

   Raw transcript text is saved progressively. This reduces exposure to a crash but is **not a guarantee of zero loss**: buffered speech, storage failure, abrupt power loss or failed recognition can still leave gaps. Raw text is not an audio recording and can itself contain recognition mistakes.
4. **If CollectivIQ delivery is enabled:** the raw transcript goes automatically to your Notetaker DDR—no Smart/Raw/Both question after each recording. Local files remain available independently of delivery.

Find saved notes on the **Note Taker** page. Mac/Windows support title search, newest/oldest/title sorting and direct Copy, plus file-opening/folder controls. Search matches titles, not the full transcript. Direct note Copy has a 5 MB safety limit. Linux uses its saved-title search/file chooser. Back up the notes folder if the material matters.

### Send to CollectivIQ

After each recording, Just Say It can hand text to **CollectivIQ** through an embedded web view. This is **optional** and disabled by default on a fresh installation; existing explicit choices remain. CollectivIQ has its own account, service terms, availability and usage limits. Local dictation, local files and Writing Desk do not require that service.

1. On the **CollectivIQ** page (Mac) or in the **Note Taker** tab (Windows), click **Sign in to CollectivIQ** and sign in with your own account. Choose **Remember me** if offered. Linux preview uses its CollectivIQ tab and delivery setting.
2. Turn on **Send every note to CollectivIQ automatically**.
3. When a recording stops, it's sent right away – no questions – to your **Notetaker DDR**, as the **raw, unpolished transcript**, exactly as heard. Every note goes there and nowhere else.

   If no DDR with that name is found, the note **is not sent to another DDR or chat**. It waits on your computer and the settings explain how to fix it (create a DDR called Notetaker, or type your DDR's exact name in **Notetaker DDR name**). The prompt in settings is not sent; your Notetaker DDR uses its own instructions, so paste the prompt there if you want the same 16 sections.
4. A notification says your notes are **syncing and being processed inside CollectivIQ**, and another says when everything has been **sent**.

### When a note can't be sent

Just Say It remembers, for every saved note, whether CollectivIQ received it (in `ciq-delivery.json` beside your settings; note files are never changed). If a note doesn't arrive, you get a notification and the CollectivIQ settings show **why and how to fix it**:

| Why | How to fix | Retries by itself |
|---|---|---|
| Sending is turned off | Turn on **Send every note to CollectivIQ automatically** | As soon as you turn it on |
| You're signed out | Click **Sign in to CollectivIQ**, then **Send waiting notes now** | Every 15 minutes |
| CollectivIQ couldn't be reached (offline) | Check your internet connection | Every 5 minutes |
| CollectivIQ didn't respond in time | Usually nothing; open CollectivIQ if it repeats | Every 5 minutes |
| The CollectivIQ window couldn't start | Quit and reopen the app (Windows: repair WebView2) | Every 10 minutes |
| No Notetaker DDR was found | Create a DDR called Notetaker, or type your DDR's exact name in **Notetaker DDR name** | Every 15 minutes |
| Sent, but not seen in the Notetaker DDR | Check the DDR; click **Resend N unconfirmed notes** if it's missing (may duplicate) | Never automatically |

Waiting notes go out by themselves whenever the app is idle: never during a recording or dictation, up to 10 per try, and a note already confirmed sent is never resent. **Send waiting notes now** skips the wait.

**Saved in CollectivIQ, then removed from your computer (3.0.5).** After pressing Send, Just Say It waits until the note shows up in your Notetaker DDR conversation, matching its unique first line (which includes the note's file name) and the start of its transcript. Only then are the note and its Raw/Smart copies moved to the Trash (Mac, Linux) or Recycle Bin (Windows), so nothing is permanently deleted until you empty it. Notes sent by earlier versions are checked the same way, without sending them again, and moved to the Trash when found. If a note isn't seen within 90 seconds, it stays on your computer and settings show **Resend N unconfirmed notes**. This depends on CollectivIQ's page showing the message text; if the page changes, notes simply stay on your computer.

**Older notes:** notes saved before 3.0.3 have no delivery record. Since 3.0.4 they go to your Notetaker DDR by themselves too, 10 at a time while the app is idle, once sending is on. **Send N older notes now** sends them all at once. Notes you sent before 3.0.3 may arrive a second time.

**Preview:** with **Show a live preview while sending** on (the default), you can watch the handoff; turn it off for background delivery. This is app-side web automation, not a guarantee about current service UI, account entitlements or model responses. Sign-in expiry, changed page controls and network errors can interrupt it. Keep the local note and verify important delivery in CollectivIQ; do not assume a queued send was received.

The built-in prompt asks for a **16-section meeting analysis**: metadata, participants, how it started, the chronological flow, key points, decisions, open questions, risks, blockers, solutions, resolved issues, timelines, action items (Action → Owner → Due Date), key quotes, how it ended and an overall assessment. Mac/Windows let you edit the prompt or **Reset to the standard meeting prompt**. **Send my last note now** requests delivery of the most recent saved note; the raw transcript remains separately accessible on disk.

### Privacy and consent

- Just Say It's speech processing and available local summaries run **on your computer**. The app does not upload captured audio for speech recognition. When you enable automatic CollectivIQ delivery, the selected transcript/prompt text leaves the device after each completed note without another confirmation. Your meeting service may separately process its own audio/captions.
- **Always tell people you're recording.** Recording laws differ by country and state; some require everyone's consent.

## Meetings: auto-join and take notes

### Automatic recording of supported calls

Mac/Windows include detection rules for these call services and their supported desktop/browser variants:

Microsoft Teams, Google Meet, Zoom, FaceTime, Cisco Webex, Slack Huddles, Discord, Skype, Whereby, Jitsi Meet, RingCentral (and RingCentral Video), GoTo Meeting, Zoho Meeting, Signal, WhatsApp and Telegram. Browser rules cover relevant web variants in supported browsers such as Chrome, Edge, Safari, Brave, Arc, Vivaldi, Opera or Firefox. Not every service has every platform/browser variant; a name in the detection rules is not evidence of a currently tested service integration.

- **Audio-activity heuristic, not a meeting API.** A supported app/browser must use the microphone for approximately three seconds before note-taking starts. The detector treats a call as over after approximately 45 seconds without qualifying owning-app microphone/output activity. Audio routing, long silence, permissions and browser attribution can cause missed or early/late detection; test your setup before relying on unattended recording.
- **Calendar timing does not end a recording.** Notes are tied to the detected call or ended manually, not cut off at the appointment's scheduled finish. Muting alone need not stop a call while relevant activity continues, but the 45-second inactivity heuristic still applies.
- **Call running long and the next meeting starts?** The first recording keeps going (the next meeting is not recorded on top of it). Press **End Note Taker** in the Note Taker window, the menu bar / tray menu or Meetings settings to finish it.
- **Saved first, then optionally delivered.** When the detector ends a call or you press End Note Taker, text is finished and saved. If CollectivIQ is enabled, it goes to your Notetaker DDR without another question.
- **Raw and smart stay separate.** Raw output preserves what the recogniser returned, not a promise of every spoken word. The smart pass aims to improve clarity without dropping details; preservation checks reduce some changes, but important names, amounts and decisions still need comparison with the original conversation.
- **No immediate re-start after manual End.** A call you dismiss is ignored until the detector considers it finished. Opening a supported app/tab alone is not sufficient to trigger recording, but other microphone use can still confuse heuristics.
- **On by default.** Change it in **Meetings › Record every live call automatically**, where you can turn each app on or off.
- On Mac, allow **Screen Recording** to capture the other people too; on Windows that works without extra setup.

### Join calendar meetings for you

Just Say It opens meeting links **from your own computer**, using your own Zoom, Meet or Teams installation/account. It does not send an external recording bot. When a configured calendar meeting approaches:

1. It opens the meeting link (Zoom app where available; Meet/Teams in the appropriate join flow). Sign-in, waiting rooms, host admission and Join confirmations may still require you.
2. With call detection enabled, notes begin when qualifying call activity is detected. With call detection off, an enabled calendar-note start can begin recording after opening the link.
3. It does **not** stop an existing recording just because a new appointment starts or the scheduled end passes. Use **End Note Taker** when appropriate. Calendar-only starts without a tracked call may require manual ending.
4. Available calendar metadata can label the note; local AI can add summary/decisions/action items. A calendar attendee list is not proof of who actually spoke or attended.

**Connect your calendars**

- **Mac:** add your Google and Microsoft (Outlook / Office 365 / Exchange) accounts in **System Settings › Internet Accounts** with Calendars turned on. Then open **Just Say It › Meetings**, click **Allow access**, and pick the calendars to watch.
- **Windows:** in **Just Say It › Meetings**, paste each calendar's private iCal link:
  - **Google Calendar:** Settings › *your calendar* › Integrate calendar › **Secret address in iCal format**
  - **Outlook / Microsoft 365:** Settings › Calendar › Shared calendars › **Publish a calendar** (Can view all details) › copy the **ICS** link

Then turn on **Join my calendar calls automatically**. Sign in to the meeting service and retain the session if appropriate; later joins may still require admission or confirmation. Treat private ICS URLs as credentials and never post them in issues or screenshots.

> Always tell the people in your meetings that you're taking notes.

## Install on Windows

**No administrator password requested by setup.** Installation is per-user. A managed work PC may still forbid unsigned/unapproved executable files; per-user installation does not override that policy.

**Recommended:** [JustSayIt-Windows-Setup.exe](https://github.com/stefanoromang/just-say-it/releases/latest/download/JustSayIt-Windows-Setup.exe). The versioned `JustSayIt-Setup-3.0.8.exe` is identical. It installs in your account's `%LOCALAPPDATA%\Programs\JustSayIt` without elevation. Setup logs automatically to Temp. Optional local-AI download is unchecked by default, so blocked model hosting does not hold up installation; speech/AI readiness is shown in the app.

No PowerShell command is required. The old source launchers now only open the GUI download; they no longer execute an installation script or pause for Enter.

**Portable use, where approved by IT:** download the portable zip, extract it into a writable user folder and open `JustSayIt.exe`. This does not install shortcuts automatically or bypass security policy. There is no automatic fallback that force-closes the app or removes an existing installation.

### First launch (Windows)

1. Just Say It opens and downloads the speech model once (~470 MB). Look for its icon in the **system tray**.
2. Click into a compatible text box, **hold Right Alt**, talk, and let go. If Right Alt is used as AltGr on your keyboard layout, select Right Ctrl, F8 or Scroll Lock instead.
3. Screen context is on by default: Windows' local OCR can read visible text to help with context. Turn it off in Settings if you do not want it. OCR/context can improve a name but does not guarantee its spelling.

**Built-in local AI:** optional during setup; otherwise prepared by the app (Qwen 2.5 1.5B, about 1.1 GB). It runs inside Just Say It and works offline once downloaded. Speech recognition also needs its one-time model download. A blocked model host can leave these features unavailable even when installation succeeds. Use setup diagnostics and retry; your network/IT team may need to approve the model host. You can switch to *Better quality* in Settings. Local Ollama is an optional fallback.

> The installer is not publicly code-signed. SmartScreen or organisational policy may warn or block it. Follow your device's policy and obtain IT approval where required; do not disable security controls.

### Windows hotkeys

| Action | How |
|---|---|
| Dictate | Hold **Right Alt**, talk, let go |
| Hands-free | Double-tap **Right Alt**; tap again to finish |
| Scribe | Hold **Shift + Right Alt** |
| Rewrite selected text | **Ctrl+Alt+R**, or tray menu → Rewrite |
| Note Taker (record a conversation) | Press **Right Shift three times**; again to stop |
| Cancel | **Esc** |

You can change the hotkey (Right Alt, Right Ctrl, F8 or Scroll Lock), speech model, language and AI model in **Settings**.

## Logo, appearance and activity indicators

The app icon is the notebook, pen and glowing microphone, on a clear background. The interface is bright and quiet by default: near-white background, white cards, dark ink and one green accent. Dark mode uses charcoal surfaces with the same accent. Appearance preferences apply without changing speech languages or shortcut settings; the small activity icon remains deliberately simpler than the full logo.

The menu-bar icon (Mac) and tray icon (Windows) change color so you always know what Just Say It is doing:

| Color | Meaning | How |
|---|---|---|
| **Cyan** | Ready | — |
| **Pink** | Dictating | Hold the dictation key (one key) |
| **Purple** | Scribe | Shift + the dictation key (two keys) |
| **Green** | Note Taker recording | Right Shift three times |
| **Orange** | Processing / working | Check the app's status for details |

Active modes pulse. The colors are bright neon so they stand out on light and dark mode.

## Always running

- **Mac:** Just Say It starts automatically when you log in. Change it in **Settings › Start Just Say It when I log in**.
- **Windows:** it starts with Windows for your account, and is installed per user with no administrator password. Change it in **Settings › Start Just Say It with Windows**.

## Updates

With automatic updates enabled, Just Say It checks published releases at startup and daily while running—more than twice a week if it is running regularly—and is designed to wait for recording, transcription, dictation and delivery work to finish before installing. Mac/Windows also defer around open result cards. Mac builds the published tag and needs Command Line Tools plus a writable app folder—otherwise it explains and points to the package ([details](#install-on-mac)); Windows validates the official download URL and SHA-256 digest. Missing checksums block automatic Windows installs. Mac/Windows provide separate check/install preferences in **Settings › Updates**; Linux preview has a combined automatic-update setting.

The app cannot check while closed or offline; it resumes when running again. Installation briefly restarts the app. **Export Writing Desk text before any restart**; its scratchpad is not an auto-saved document. Linux's recommended user-local setup/update needs no system password; the optional `.deb` is still a system install. A Mac `/Applications` installation may require administrator authentication. Caption capture still needs the connector's one-time setup. Future automatic-update behaviour has not been certified for every desktop/policy configuration.

## Debian / Linux preview

**Tested on Ubuntu 22.04, Ubuntu 24.04, Debian 12 and Debian 13.** On every build, GitHub installs the download as a normal user (no sudo) on each of these four systems and starts the app, and installs the `.deb` on each with `apt`. It uses the desktop's own GTK and WebKit, which every Ubuntu and Debian desktop already has.

**No-admin download:** `JustSayIt-3.0.8-linux-x64-download.tar.gz`. Extract it, open the included `JustSayIt-3.0.8-linux-x64-setup.run`, and choose **Run**. Your desktop may require **Properties › Permissions › Allow executing**; if it opens as text, run `sh JustSayIt-3.0.8-linux-x64-setup.run`. No sudo/root: installs to `~/.local/opt/just-say-it`, with an application-menu shortcut. Python, GTK/WebKit, audio tools and the speech engine are bundled; speech models download on first use. Optional AI uses separately installed local Ollama. The `.deb` is an optional system-managed alternative, not the no-admin route. See [linux/README.md](linux/README.md).

This preview is **not full Mac/Windows parity**: start/end recordings manually and use Copy. No automatic call detection, calendar joining, screen context, global hold key, supported automatic insertion flow or learned dictionary yet. Writing Desk core tools and the logo-inspired light/dark theme are included. Release CI verified a non-root installation, bundled dependencies and GTK/WebKit startup, not real microphone hardware, desktop audio or live meetings. Mac remains the hands-on reference platform.

## Privacy and local data

> **Recording conversations:** the Note Taker records you and, optionally, your computer's audio. Always tell people when you're recording them; laws differ by country and state.

- **Mac:** on-device Apple SpeechAnalyzer; local Foundation Models for available smart-writing features; optional local Vision screen OCR.
- **Windows:** local Whisper/whisper.cpp; optional local Windows OCR; local AI through LLamaSharp/llama.cpp or an Ollama server on the same PC. The Ollama address only accepts `localhost` / loopback addresses; a remote address is refused and a previously saved one is reset to `http://localhost:11434`, so prompts, transcripts and screen context are not sent to another computer.
- **Linux preview:** local faster-whisper and optional local Ollama. The per-user bundle includes the speech runtime; the AI model/service is separate.
- **No Just Say It cloud-transcription account or app analytics backend is required.** This does not mean “no network”: model downloads, release checks/downloads, configured calendar feeds, embedded web pages and enabled CollectivIQ delivery use network access.
- **Optional delivery changes the boundary.** Enabling CollectivIQ sends transcript/prompt text to that service under its terms. It can include names, calendar metadata or imported captions present in the note. A signed-in embedded web session is separate from local speech processing.
- **Screen context is sensitive.** Accessible field/selection and enabled OCR may read visible work content. Disable it if unwanted. Captured context is used for local writing; do not assume all visible content is appropriate to dictate, copy, save or send onward.
- **Saved text is ordinary local data.** Notes, history, preferences and learned corrections are not an encrypted vault. Protect your OS account, backups and sharing permissions; cloud-sync/backup software may copy the folders independently of this app.
- **Raw is not infallible.** It means unpolished recognition output, not a verified verbatim record. Review important decisions, identities, money, dates and translations.

### Where files live

| Data | Mac | Windows | Linux preview |
|---|---|---|---|
| Notes / Raw / Smart `.txt` | `~/Documents/Just Say It Notes/` | Your Documents folder → `Just Say It Notes` | `~/Documents/Just Say It Notes/` |
| Preferences and local support data | `~/Library/Application Support/JustSayIt/` | `%LOCALAPPDATA%\JustSayIt\` | `$XDG_DATA_HOME/JustSayIt/` or `~/.local/share/JustSayIt/` |
| Downloaded models | Apple-managed speech/AI assets | App data → `models` | Local speech/model caches; Ollama manages its own AI models |
| User-local app | `~/Applications/Just Say It.app` for source installs | `%LOCALAPPDATA%\Programs\JustSayIt\` | `~/.local/opt/just-say-it/` |
| Writing Desk | In-memory scratchpad; export explicitly | In-memory scratchpad; export explicitly | In-memory scratchpad; export explicitly |

Desktop Documents folders can be redirected, synced or backed up by your OS. Embedded web views also keep their own session/cookie data. Export important drafts and back up notes; do not delete support folders while recording or sending. Linux retains temporary audio with a status message after certain transcription failures to avoid throwing away recoverable work.

### What starts automatically?

Fresh-install defaults and controls matter; upgrades preserve explicit choices:

- **Mac/Windows call detection:** enabled by default. Review **Meetings › Record every live call automatically** and per-service controls before joining sensitive calls. Turn it off for manual note-taking only.
- **Calendar auto-join:** off until configured/enabled. It requires calendar access or private feeds and your normal meeting account/join permissions.
- **CollectivIQ delivery:** off until enabled and signed in. Once enabled, completed notes can be sent automatically without another question.
- **Browser captions:** opt-in; requires the connector, authorised captions and active note-taking. Meeting-provider permissions still apply.
- **Updates and login startup:** configurable. The app must be running to check updates, and model/setup permissions are still required.

## Troubleshooting

| Symptom | Check first |
|---|---|
| Windows shows a terminal or “Press any key” | Use the compiled [Setup EXE](https://github.com/stefanoromang/just-say-it/releases/latest/download/JustSayIt-Windows-Setup.exe), not an old source script. |
| Setup succeeds but speech is not ready | Check model readiness, storage and network access to the model host; use Retry. Installation and model preparation are separate steps. |
| Mac hears you but does not type | Check Accessibility permission for the current app copy, the selected hotkey and target-field compatibility. Try result-card Copy and manual paste. |
| Shift + dictation does not polish text | Check that Apple Intelligence / Windows local AI / configured Ollama is actually ready. Plain speech recognition can work while AI is unavailable. |
| Wrong language or short switches are missed | Confirm the selected languages, try Restore English + Spanish, let setup finish and test a longer clear phrase. Check the microphone before changing models. |
| Other people are missing from notes | Enable computer-audio capture; on Mac allow Screen Recording. On Windows/Linux check the active output device/loopback/monitor source. |
| A call was not detected or ended early | Detection relies on qualifying audio activity, not the calendar alone. Start notes manually and use End Note Taker; check service toggles, permissions and audio routing. |
| Meeting does not auto-join | Check calendar permission/ICS validity, included calendars, the auto-join switch, sign-in and host admission. Opening a link cannot override a waiting room or company policy. |
| Caption status stays Waiting | Enable captions, load/register the connector in the supported browser, show authorised meeting captions, start capture and confirm Just Say It is recording. Live selectors may need updates. |
| CollectivIQ does not receive the note | Check the signed-in session, delivery switch, preview/status and that a Notetaker DDR exists; verify receipt in the service. The local `.txt` files are independent of the web handoff. |
| Draft is missing after quitting | Writing Desk is not persistent. Reopen an exported `.txt`; unsaved scratchpad text cannot be promised recoverable. |
| Managed PC blocks setup or model downloads | Ask IT to approve the app and required hosts. Per-user install does not bypass policy. |

Use **Copy setup diagnostics** and review the result before sharing it. Do not attach private transcripts, calendar URLs, account cookies, full-desktop screenshots or sensitive support files to a public issue. See [Windows installation help](docs/WINDOWS-INSTALL-HELP.md), [Linux notes](linux/README.md) and [maintenance documentation](MAINTAINING.md).

## Build from source

### Mac

```bash
git clone https://github.com/stefanoromang/just-say-it.git
cd just-say-it
./build-app.sh
```

The Mac app is plain Swift / SwiftUI with no third-party dependencies:

| File | What it does |
|---|---|
| `Sources/JustSayIt/App.swift` | Menu bar app and menu |
| `Sources/JustSayIt/MainView.swift` | Main workspace, settings, notes and navigation |
| `Sources/JustSayIt/Appearance.swift` | Semantic colours, cards, the main button and appearance controls |
| `Sources/JustSayIt/WritingDesk.swift` / `WritingTools.swift` | Local scratchpad UI and explicit text transformations |
| `Sources/JustSayIt/Controller.swift` | Record → clean up → insert flow |
| `Sources/JustSayIt/Transcriber.swift` | On-device speech recognition |
| `Sources/JustSayIt/TextBrain.swift` | Filler removal, corrections, tone, Scribe, Rewrite |
| `Sources/JustSayIt/LanguageMix.swift` | Picks the right language for each phrase when you mix languages |
| `Sources/JustSayIt/LearnCore.swift` / `Learner.swift` | Learns from your corrections, names, languages and style |
| `Sources/JustSayIt/Context.swift` | Reads app, website, selection and screen context |
| `Sources/JustSayIt/Inserter.swift` | Detects the app and pastes the text |
| `Sources/JustSayIt/ResultPanel.swift` | Result card (Insert / Copy / Rewrite) |
| `Sources/JustSayIt/Hotkeys.swift` | Hold, double-tap, Scribe and Esc hotkeys |
| `Sources/JustSayIt/Overlay.swift` | Floating recording pill |
| `Sources/JustSayIt/Store.swift` | Settings, dictionary, snippets, history |
| `Sources/JustSayIt/NoteTaker.swift` | Note Taker: recording, transcript, summary, files |
| `Sources/JustSayIt/NoteCapture.swift` | Long-form transcription and computer-audio capture |
| `Sources/JustSayIt/NoteWindow.swift` | Live Note Taker window |
| `Sources/JustSayIt/AutoJoin.swift` | Calendar watching, auto-join and automatic notes |
| `Sources/JustSayIt/CallWatcher.swift` | Detects live calls and records each one until it ends |
| `Sources/JustSayIt/CallApps.swift` | The supported call apps (apps, web addresses, window titles) |
| `Sources/JustSayIt/CIQSender.swift` | Sends transcripts to CollectivIQ in the background |
| `Sources/JustSayIt/StatusIcon.swift` | Neon menu-bar icon that changes color by mode |
| `Sources/JustSayIt/LoginItem.swift` | Starts the app when you log in |
| `Sources/JustSayIt/MeetingLinks.swift` | Finds Zoom / Meet / Teams links in calendar events |
| `Sources/JustSayIt/Updater.swift` | Checks GitHub for updates and installs them |

### Windows

Requires the [.NET 10 SDK](https://dotnet.microsoft.com/download):

```powershell
dotnet publish windows/JustSayIt/JustSayIt.csproj -c Release -r win-x64 --self-contained true -o windows/dist/JustSayIt
```

The installer is built with [Inno Setup](https://jrsoftware.org/isinfo.php) from `windows/installer/JustSayIt.iss`. GitHub Actions (`.github/workflows/windows.yml`) builds and publishes it automatically for every release.

The Windows app is C# / WinForms, using [Whisper.net](https://github.com/sandrohanea/whisper.net) and [NAudio](https://github.com/naudio/NAudio):

| File | What it does |
|---|---|
| `windows/JustSayIt/Program.cs` | Tray app, startup, About |
| `windows/JustSayIt/MainWindow.cs` | Main workspace and settings tabs |
| `windows/JustSayIt/AppTheme.cs` | Native theme (same colours as the Mac) and high-contrast handling |
| `windows/JustSayIt/WritingDesk.cs` / `WritingTools.cs` | Local scratchpad and text tools |
| `windows/JustSayIt/Controller.cs` | Record → clean up → insert flow |
| `windows/JustSayIt/Transcriber.cs` | Microphone + on-device Whisper |
| `windows/JustSayIt/TextBrain.cs` | Filler removal, corrections, tone, Scribe, Rewrite |
| `windows/JustSayIt/LanguageMix.cs` | Splits speech into phrases and recognises each in its own language |
| `windows/JustSayIt/LearnCore.cs` / `Learner.cs` | Learns from your corrections, names, languages and style |
| `windows/JustSayIt/LocalAI.cs` | Built-in local AI (llama.cpp), model download and verification |
| `windows/JustSayIt/Context.cs` | Reads app, browser URL, selection and text box via UI Automation |
| `windows/JustSayIt/ScreenReader.cs` | Reads the visible window text with offline Windows OCR |
| `windows/JustSayIt/Inserter.cs` | Pastes into the focused text box |
| `windows/JustSayIt/Hotkeys.cs` | Global hold / double-tap / Scribe / Esc hotkeys |
| `windows/JustSayIt/Overlay.cs` | Floating recording pill |
| `windows/JustSayIt/ResultCard.cs` | Result card (Insert / Copy / Rewrite) |
| `windows/JustSayIt/Store.cs` | Settings, dictionary, snippets, history |
| `windows/JustSayIt/NoteTaker.cs` | Note Taker: mic + computer audio, chunked Whisper, summary, files |
| `windows/JustSayIt/NoteWindow.cs` | Live Note Taker window |
| `windows/JustSayIt/AutoJoin.cs` | Calendar (ICS) reading, auto-join and automatic notes |
| `windows/JustSayIt/CallWatcher.cs` | Detects live calls and records each one until it ends |
| `windows/JustSayIt/CallApps.cs` | The supported call apps (executables, window titles) |
| `windows/JustSayIt/TrayIcons.cs` | Neon tray icon that changes color by mode |
| `windows/JustSayIt/MeetingLinks.cs` | Finds Zoom / Meet / Teams links in calendar events |
| `windows/JustSayIt/Updater.cs` | Checks GitHub for updates and installs them (per-user) |
| `windows/JustSayIt/app.manifest` | Runs as the normal user (no admin prompt) |

### Linux preview

GTK/WebKit source is in `linux/app.py`, local text tools in `linux/writing_tools.py` / `writing_desk.py`, and colours in `linux/appearance.py`. Build packages **on Linux** using `linux/build-deb.sh` or `linux/build-user-installer.sh`; the latter requires the CI/developer bundle toolchain, not just Python. Read [linux/README.md](linux/README.md) and the [Linux workflow](.github/workflows/linux.yml) before attempting a build. Do not run CI-only system-package provisioning on a work machine without approval.

### Branding and screenshots

The original supplied artwork and committed PNG/ICO/ICNS assets are in `assets/brand/`. `python3 scripts/build-brand-assets.py` is a **developer-only** Mac conversion tool requiring Pillow; normal users do not need it. `zsh scripts/capture-showcase.sh` renders production SwiftUI views with synthetic text on Mac, using a throwaway home folder; it fails if your real Just Say It preferences or history change. See [brand documentation](docs/BRAND.md). Never publish real private notes or a whole-desktop screenshot as demo content.

## Tests

```bash
swift run -c release RuleTests                           # Mac rules and theme contrast; run on Mac
dotnet test windows/JustSayIt.Tests/JustSayIt.Tests.csproj # Windows pure-rule tests
python3 -m unittest discover -s linux                    # Linux pure tests; not desktop/audio
python3 -m unittest discover -s integrations/captions     # Caption host rules
node integrations/captions/test_extract.js               # Synthetic caption DOM fixtures
python3 scripts/test_distribution.py                     # Packaging safeguards
```

On Windows you can also run a full end-to-end self-test of the real app: speech, context, screen reading, pasting and hotkey.

```powershell
JustSayIt.exe --selftest selftest-report.txt
```

The [Tests workflow](.github/workflows/tests.yml) runs these core checks with the appropriate runners. Windows self-tests and a separate normal-user install/run/uninstall/portable test run on Windows; Linux packaging includes a non-root bundle and GTK/WebKit startup smoke check. Local real-Apple-AI checks (`sh scripts/check-ai-writing.sh`) require an Apple-Intelligence-enabled Mac and use synthetic text; they are not a universal CI speech test.

### What was verified for public 3.0?

- **202 Mac checks**, **130 Windows rule checks**, **16 Linux test methods**, **9 caption-host tests**, **6/6 real Apple writing checks**, and synthetic caption fixtures passed for the application-code release pass.
- Windows **20/20 self-test** passed, including synthesized speech, focused-field paste, clipboard restoration, shortcuts, notes, local AI and light/dark theme rendering. The runner lacked a Spanish system voice: its mixed-language entry used unit checks, not an English/Spanish audio demonstration.
- Separate Windows standard-user installation and Linux non-root install/dependency/GTK startup jobs passed. This is not certification for every enterprise policy, Linux sound device or desktop shell.
- Mac production-view screenshots were inspected with synthetic text; package/ZIP versions and release asset checksums were verified. Live Teams/Meet selectors, every long/overlapping real meeting and future automatic-update installation remain unverified.

[Detailed verification and CI links](docs/REVIEW-3.0.md) · [Current Actions](https://github.com/stefanoromang/just-say-it/actions) · [Changelog](CHANGELOG.md)

## Uninstall

- **First:** end recordings, wait for saving/delivery, export the Writing Desk and quit normally. Back up notes before removing app data.
- **Mac:** remove the app from the Applications folder where you installed it. The source helper `uninstall-mac.sh` targets only `~/Applications` and prompts about deleting support data; use it only after quitting. A `/Applications` copy must be removed separately using normal macOS permissions.
- **Windows:** Settings → Apps → Installed apps → **Just Say It** → Uninstall. For a portable copy, quit and remove its extracted app folder.
- **Linux user install:** after quitting, remove the user-local app/launcher/menu/autostart entries if no longer needed; do not delete the notes folder as part of app removal. System `.deb` removal uses your distribution's normal administrator/package-manager process.

Do not assume uninstalling the executable removes transcripts, downloaded model caches, web sessions or backed-up copies. Review each data location deliberately; preserve anything you need.

## Author

**Stefano Roman Gunness** conceived, designed and built Just Say It: the product idea, the features, the user experience and all of the app's code, on Mac and Windows.

## Built with

Just Say It is original software. It uses these platforms and open-source libraries under their own licenses:

- **Mac:** Apple's Speech (`SpeechAnalyzer`), Foundation Models (Apple Intelligence), Vision, ScreenCaptureKit, EventKit and WebKit frameworks.
- **Windows:** [LLamaSharp](https://github.com/SciSharp/LLamaSharp) / [llama.cpp](https://github.com/ggml-org/llama.cpp) (MIT) with [Qwen 2.5](https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF) (Apache 2.0) or [Llama 3.2](https://huggingface.co/meta-llama/Llama-3.2-3B-Instruct) (Llama 3.2 Community License) models, [Whisper.net](https://github.com/sandrohanea/whisper.net) / [whisper.cpp](https://github.com/ggml-org/whisper.cpp) with OpenAI's Whisper models (MIT), [NAudio](https://github.com/naudio/NAudio) (MIT), [Ical.Net](https://github.com/ical-org/ical.net) (MIT), Microsoft WebView2, and Windows' built-in OCR and UI Automation. Optional local AI via [Ollama](https://ollama.com).
- **Linux preview:** Python, GTK 3 / WebKitGTK, faster-whisper, ffmpeg and PulseAudio/PipeWire capture tooling; optional local Ollama. Bundled components and downloaded models retain their own licences.
- **CollectivIQ** is a separate service with its own terms. You need your own CollectivIQ account to use that integration.

Zoom, Google Meet, Microsoft Teams, FaceTime, Webex, Slack, Discord, Skype, Whereby, Jitsi, RingCentral, GoTo, Zoho, Signal, WhatsApp, Telegram, Google Calendar and Outlook are trademarks of their respective owners. They're mentioned only to describe compatibility, and Just Say It isn't affiliated with or endorsed by them. Full details are in [NOTICE.md](NOTICE.md).

## License

[MIT](LICENSE) © 2026 Stefano Roman Gunness. You're free to use, modify and share it; please keep the copyright notice and credit the author.
