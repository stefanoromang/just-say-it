# 2.12 — readiness logic and live-note polish

## Verified starting point

The user's installed/running Mac version was 2.11. Preferences: Right Command, English/Spanish (`en_US`, `es_US`), Rose/Dark. Source was synchronized to `main` before editing. No user notes or preferences were reset.

## Scope and fix

`prepareModel()` could run concurrently for repeated clicks/language changes; stale success could set a global ready flag for the wrong languages. Added a small pure `SpeechSetupState` and a serialized controller loop that retries the latest selection after stale completion. Ready is now tied to the exact active language selection. Existing boot, language-picker, restore and support callers retain their actions. No dependency or broad recording-engine rewrite.

Regression checks cover duplicate start rejection, language changes while preparing, old completions, failure/retry and exact-selection readiness. The UI presents preparing/progress, ready or setup-needed with a retry action. Repeated restore/setup controls are disabled only while preparing; user custom language choices remain supported.

Visual changes are limited to accurate state, installed-version visibility, calmer statistic surfaces, workspace scroll reset, live-note header/source/footer layout and caption autoscroll. Recording-status colors, color choices and existing privacy/permission controls remain. Common-mode ticker prevents menu interaction from pausing the recording indicator.

## Local evidence

- **169 Mac regression checks passed** after the state-logic change; app release build succeeded.
- **119 Windows text-rule checks**, **14 Linux core checks**, **9 caption-host tests**, **4 distribution assertions** and JS synthetic caption fixtures passed locally. These are not current Windows/Linux desktop evidence.
- **6/6 real Apple AI writing checks** passed with synthetic sender/recipient context; no real email, microphone or send was used by that check.
- GitHub Actions dispatch again returned **HTTP 422: Actions has been disabled for this user**. Source push is distinct from a checked public release; do not publish while required checks cannot run.

## Installation safety

After the tests, the running app menu showed **End Note Taker and send**: an active recording had started. Do not quit, force-kill or replace it to test appearance. Use `./build-app.sh --build-only` to stage a locally signed candidate. Record a later live version check only if actual safe installation succeeds. Building a candidate alone is never evidence of updating the installed app.

Build-only verification succeeded: staged app reports **2.12**, strict/deep code-signature verification passed, installed bundle still reports **2.11**, and the original process remained running. Candidate is retained separately under `candidates/2.12/`; no note/recording/settings was stopped or rewritten. The Mac still has English/Spanish, Right Command, Rose/Dark. Updated Mac speech/UI logic is not advertised as already running.

Unverified: every live-recording edge case, real customer Windows/Linux UI, every palette/size, future automatic updates and new platform installers. This pass does not promise perfection.
