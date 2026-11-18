# 2.8 verification record

## Scope

Scribe's invented name/greeting/signature, natural professional message wording, Windows per-user double-click setup, Linux per-user distribution/update, Mac installer package, and aligned releases. No change to user notes or existing preferences; no security-policy bypass.

## Scribe

Root cause: the prompt requested a greeting/sign-off for email, inferred recipients from screen context, and included a `Hi team` example. Removed these, made screen/style data lower priority, and added a body-only output guard.

Regression fixtures cover English, Spanish, Portuguese and Italian, a context-derived user label, a recipient name, signatures, explicit spoken greetings, names in message content, numbers and an ordinary sentence starting with “Hello”. Current local suites: **122 Mac**, **102 Windows**.

Real Apple on-device model (not mocked), with context containing both Laura Bianchi and Stefano Roman Gunness:

- Spoken: “tell Laura yes we can move the review to Tuesday at 10 and the Madrid figures are 48000 euros and I will send the spreadsheet tomorrow” → “We can move the review to Tuesday at 10. The Madrid figures are 48000 euros. I will send the spreadsheet tomorrow.”
- Spoken: “say the report is ready but we need two more days because legal hasn't approved the contract and ask whether Friday works” → “The report is ready. We need two more days because Legal hasn't approved the contract. Let me know whether Friday works.”
- Spanish instructions → “El informe está listo. Necesitamos dos días más para revisar el contrato. Le envío los números mañana.”

All three began with the actual message, not an inferred name. The test did not record the microphone or send to another app. No guarantee that every possible model hallucination is eliminated.

## Installation

- Windows: Inno `lowest`, no elevation override, user-local destination/HKCU, app `asInvoker`; reduced welcome/directory pages. Upgrades no longer forcibly close the app. Runtime is self-contained. SmartScreen and managed-device policies still apply.
- The standard-user scheduled-task test has no interactive desktop. Requiring the full desktop suite's exit code exposed six genuine environment failures (focus/OCR/paste/hotkeys), not installation failures. Added explicit `--selftest-headless` for the non-admin install test; it records the omitted desktop checks. The separate interactive Windows job still runs the full suite and remains required. Do not describe headless installation evidence as keyboard/UI evidence.
- Linux: actual frozen runtime/app bundle, per-user versioned directories and atomic `current` link; no sudo/pkexec. Local tests verify home-only writes, repeated upgrades, notes preservation, paths with spaces and incomplete bundles. Bundle is built on Debian 12 x86_64 and dependency/import-checked as a non-root user in CI. This is not a real desktop/audio test. Desktop execution confirmation can still be required.
- Mac: 2.8 installed locally and app signature verified. `.pkg` constructed and payload inspected, system install destination `/Applications`, refuses a running app. Package is **unsigned/not notarized** and system installation was not executed here; Installer/Gatekeeper may require user approval/admin authentication. Existing local user/source route remains. Never add a password prompt merely for appearance.

## Release limits

Wait for all required GitHub checks before publishing. Publish a draft with artifacts already attached, then mark latest, rather than offering a latest release with missing installers. Linux remains preview (not Mac feature parity). Future self-update, all enterprise policies, actual Linux GUI/audio, and Windows installation on arbitrary customer devices cannot be guaranteed here. Existing live Teams/Meet connector limitations are unchanged.
