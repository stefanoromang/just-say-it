# 3.0 — supplied brand artwork and twenty practical additions

## Scope

Original user artwork retained in `assets/brand/`, converted to PNG/ICO/ICNS and wired through Mac packaging/brand views, Windows embedded icon and Linux packaging/desktop icon. No change to tiny color-coded activity icons or recording engine. Source version aligned to 3.0 / 3.0.0.

The [numbered feature checklist](FEATURES-3.0.md) distinguishes the common local Writing Desk tools from Mac-only quick navigation and Mac/Windows reading-size/saved-note controls. No new runtime dependency on Mac/Windows. Each platform uses native UI and file/clipboard APIs. Imports are explicitly requested, capped at 2 MB and leave original files unchanged; exports use native save dialogs and temporary/atomic replacement. Tool edits are explicit, with a single snapshot undo. Export scratchpad work before quitting.

Existing English/Spanish defaults, Right Command modifier rules, identity-output guard, notes lifecycle and CollectivIQ routing are not changed. Existing notes, preferences, learning/history and private screenshots were not cleared. Screenshots contain labelled synthetic text, rendered using actual production SwiftUI views, not a live call or fabricated Windows/Linux screen. README creator story is based on the app's existing stated motivations.

## Local evidence

- 202 Mac rule checks passed, including actual adaptive-theme text contrast in light/dark appearance; signed release app build and strict/deep signature verification passed.
- 130 Windows rule checks passed, including dark accent text contrast; Windows app cross-build passed. Existing compiler deprecation/DPI warnings remain.
- 16 Linux test methods, 9 caption-host tests, 4 distribution assertions and synthetic JS caption fixtures passed. These alone are not desktop/audio tests.
- 6/6 real Apple AI writing checks passed with synthetic sender/recipient context, including English/Spanish and no invented name opening. No real microphone, email or insertion was used.
- Showcase rebuilt and images inspected: production Writing Desk in light/dark mode, result card and appearance controls. Actual desk model undo is asserted by the harness. Selected Dark appearance matches the rendered appearance screenshot. The latest observed user palette is Ocean/Dark and remains unchanged.

## Release / install gates

GitHub Actions accepted a new request and all five jobs passed on the prior 2.12 commit, confirming the old account-level block is no longer present. That run is not 3.0 evidence. The 3.0 commit must separately pass Tests, Windows packaging and Linux packaging/non-root GTK startup before publishing a complete latest release. Artifact and installed-app verification will be recorded after they actually succeed; building alone is not installation.

The initial 3.0 commit `36efb1e` subsequently passed all five Tests jobs and both Linux package jobs, including non-root setup and GTK startup. The follow-up logo-inspired skin needs its own CI pass; results from the earlier code are not substituted for it. Speech/recording/routing code is unchanged by the skin.

## Remaining limitations

Linux remains preview. No claim of perfect transcription, every long/overlapping meeting, all customer device policies, live Teams/Meet selectors or future automatic-update behaviour. Mac public package is locally signed, not Developer ID signed/notarized; Windows/enterprise security policy can still require approval. Native file dialogs, every DPI/accessibility setup and every palette need broader manual testing.
