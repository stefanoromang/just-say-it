# 2.11 — bilingual defaults and workspace refresh

## Scope

Modernise the existing desktop workspace without changing recording behaviour; default fresh installations to English/Spanish; provide an explicit restore action; install on the user's Mac and synchronize the repository. No new UI dependencies, forced language reset, note deletion or unrelated features.

## Language rules

- Mac fresh defaults: `localeID=en_US`, `languages=[es_US]`. Missing-language preferences inherit Spanish when their main locale is English. Explicit existing language arrays, including empty, stay intact. Custom main languages are not silently given an unrelated second language.
- Windows fresh/missing defaults: `Language=en`, `Languages=[es]`. Explicit selections remain. Restore updates all visible language selectors and preferences together.
- Linux defaults reuse a shared `('en','es')` constant; the restore control sets it explicitly. Existing saved settings are not overwritten merely because the app launches.
- The installed Mac already had `en_US` + `es_US`. No direct preference-file rewrite is needed.

## UI

Native Mac sidebar sections, updated Home typography/status, two shortcut cards, active-language chips/restore, collapsible tips and palette swatches with selected/accessibility state. Existing permission Fix buttons and speech readiness/retry actions remain. Cards use system surfaces and adapt at narrower widths. Windows/Linux get aligned bilingual panels/settings copy and no emoji-based structural help rows on Windows. No blanket claim that all three UIs were manually inspected.

## Evidence

- 161 Mac checks, 119 Windows rule checks and 14 Linux core checks passed locally during implementation. Regression cases: fresh/missing defaults, explicit single/custom pair preserved, restore pair, and existing key/AI safeguards.
- Windows app cross-build succeeded on Mac. Distribution assertions passed. These are not Windows runtime/UI evidence.
- Actual Apple `DictationTranscriber` English and Spanish models processed one synthetic English → Spanish → English audio stream. The app's `LanguageMix` chose `en_US`, `es_US`, `en_US` and preserved “Después necesito que me envíes el presupuesto del proyecto por favor.” No microphone recording or external send was used.
- Clean-quit local Mac installation succeeded; bundle version **2.11** and code-signature verification passed. Running preferences remain Right Command, English `en_US` + Spanish `es_US`, Violet/System; no user preference rewrite was required.
- Mac dark-mode Home was inspected on screen: grouped sidebar, English/Spanish language chips, “2 selected · models ready”, restore action, device-readiness rows and statistics fit the default-width window. Every theme/width combination was not manually inspected; Windows/Linux UI changes remain cross-build/source-checked rather than desktop-tested here.

## Release limits

GitHub Actions dispatch was retried and still returned **HTTP 422: Actions has been disabled for this user**. Source push is separate from CI/publication: do not call this a verified public release or publish without required checks. Linux remains preview; current Windows/Linux interaction, every code-switch/accent, and live meeting captions require separate runtime validation. Local Mac packages are not Developer ID signed/notarized.
