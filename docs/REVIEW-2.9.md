# 2.9 — ten focused review/improvement passes

Scope is installation clarity, usability and appearance, not bypassing endpoint policy. The exact customer error is unavailable; the terminal symptom matches the old source launcher, not proof that every failure had that cause. No arbitrary claim that ten features make an app perfect.

| Pass | Improvement | Verification / limits |
|---|---|---|
| 1. Download identity | Stable GUI `JustSayIt-Windows-Setup.exe` alias + prominent link/source shortcut | CI checks PE GUI subsystem and alias artifact. No console-installer path is advertised. |
| 2. Legacy source entry | `.cmd`/`.ps1` now only open the compiled download; no pause, PowerShell install, forced kill or destructive fallback | Distribution regression tests. `.cmd` may flash a shell when opened, but no Enter prompt; normal `.exe` does not invoke it. |
| 3. Setup logging | Inno Setup logging enabled; troubleshooting instructions bundled | Static distribution test + standard-user install job. Logs may contain user paths; diagnostics copy does not. |
| 4. Readiness | Setup & support actions and speech/AI readiness; Mac retry and existing Windows AI retry | Build/desktop smoke checks. Offline model use requires an initial model download; blocked network is not disguised as install success. |
| 5. Color palettes | Violet/Ocean/Forest/Rose/Amber, persisted with safe fallback | Mac/Windows round trips, Python accent contrast test (white-on-accent >= 4.5:1). |
| 6. Appearance modes | System/Light/Dark, immediate application and preview on Mac | Windows runtime loops through 10 variants; Linux parses 10 CSS variants; Mac UI inspection. High contrast/website content are not force-themed. |
| 7. Note search | Saved title filtering on all platforms | Mac/Windows native filtering; Linux picker filter. No note deletion or content indexing. |
| 8. Result counts | Live word/character counts after edits | Native text-change bindings; not a tokenizer, character-count conventions vary by runtime. |
| 9. Offline-safe setup | Optional large AI download unchecked; no model-host network step required by plain setup | Inno task assertion + standard-user install with tasks disabled. App's first speech/AI setup can still need network. |
| 10. Error recovery | GUI startup/install errors, transcript-free diagnostic copy and support folder | Windows MainWindow creation self-test; Mac report inspection; Linux GTK startup smoke. Process policies can block before the app can show any error. |

## Test interpretation

Local rule/fixture checks do not establish real customer policy compatibility. Existing Windows full interactive and separate noninteractive standard-user tests remain required. Linux CI uses a non-root account and a virtual display for bundle/GTK-WebKit smoke, not real microphone/meeting tests. Mac is the available hands-on platform. No signing/notarization credentials were available: installer reputation warnings remain possible.

Final counts and workflow results must be taken from Actions for the released commit; do not report a queued/cancelled job as passed. Keep finished older deliverables unless authorised to delete; clean only task-owned test/build scratch.

## Current delivery blocker — 2026-11-19

Local build/rules: Mac app builds; **128 Mac rule checks**, **108 Windows rule checks**, **13 Linux core/theme tests**, **9 caption-host tests**, **4 distribution checks** and synthetic JS caption fixtures passed. Windows self-contained portable cross-publish succeeded; its actual PE subsystem is 2 (Windows GUI), not console. These do not establish that the Windows installer was executed on the customer's machine.

Source commit `dfd8c613660cc35fdff2217abb98975b9eab0445` was pushed and `git ls-remote` confirmed it. Immediately afterwards GitHub's API returned **403 “Your account was suspended”**, and the public repository returned **404**. New Actions runs/artifacts and release publication could not be verified. The new Windows Setup, Linux bundle/runtime tests and final release must remain **pending**, not called successful. A suspended repository also prevents normal customer downloads and update checks. Restore the GitHub account/repository through GitHub support; do not evade that restriction through alternate accounts.

The first local Mac install request stopped safely because the running 2.8 app did not complete a clean quit while its CollectivIQ window was present. It did not force-terminate or delete queued/in-flight work. A later normal Quit completed, then the candidate installed successfully: bundle version **2.9**, signature verification passed, running process confirmed. English/Spanish and CIQ preferences were preserved; the new defaults are Violet/System. No future update/installer claim is implied.

Further on-screen inspection was stopped when the user resumed work and the Note Taker was actively recording. The new Mac theme controls are built and model/persistence tested, but all live theme combinations were not manually inspected. No recording was ended for testing. Mac/Windows candidates and the locally built unsigned Mac package are kept in `candidates/2.9/`, separate from published deliverables. Current Linux source changes are retained but no new 2.9 Linux bundle was built on this Mac.

## Access restored — 2026-11-19

The user reauthorized GitHub CLI through the browser device flow. The API now identifies `stefanoromang` and reports admin/push rights on `stefanoromang/just-say-it`; the three pending local commits pushed successfully. The earlier 403/401/404 results above are historical observations, not the current account state. Browser login alone had not repaired the expired CLI credentials. This confirms this repository's present access, not permanent access or all repositories' permissions.

Required Actions workflows will now be run explicitly for the current commit. Also corrected the Windows manual-build workflow: a manually dispatched build must produce artifacts only, never attach a new version's files to whichever older release is currently latest.

The attempted dispatch then returned **HTTP 422: “Actions has been disabled for this user.”** Repository Actions settings independently report `enabled: true`, `allowed_actions: all`; this is an account-level restriction, not a disabled repository workflow. Source push and repository admin rights are verified, but new CI builds/release verification remain blocked. No 2.9 release was published; latest remains v2.8. GitHub Support/account restoration must resolve Actions access. Do not claim total or permanent account access from a successful browser login or source push.
