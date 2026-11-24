# 2.10 writing and hotkey fix

## Scope / root cause

The old name guard was called only from Scribe. Cleanup, translation/edit-selection and rewrite paths had no equivalent output check. The app also reused generated drafts as style examples; a local count-only inspection found three examples containing the user's name. No manual replacement was found introducing it. This is evidence of a feedback risk, not proof of every reported insertion's exact origin. No private example contents are recorded here.

The actual installed Mac preference was already `rightCommand` on 2026-11-24. Source defaults were still Right Option. Earlier investigation edits were uncommitted because the previous user request was stopped; they were reviewed and tested as part of this new request, not silently discarded.

## Changes and trust boundaries

- Same identity instructions and source-aware boundary filter for cleanup, enhanced writing, translation/selection edits and rewrite on Mac/Windows. Linux's writing modes use the same policy; meeting notes retain their speaker-labelled format.
- Remove invented greetings/name labels, including a known context name without punctuation before a new sentence. Preserve source names in ordinary sentences and explicitly spoken openings. This is deliberately narrower than deleting every name from a text.
- Remove generated style examples from AI prompts and stop treating generated drafts as approved examples. Existing saved history and notes remain untouched; manual corrections/language learning remain.
- New Mac preferences default to Right Command; explicit saved alternate keys are respected. Shift before/after Right Command is tested. Left Command remains a normal shortcut modifier.
- Physical right-key flags, duplicate-event rejection, ordered stop/cancel, microphone startup cleanup and session IDs for cancelled-result isolation.
- No wait for unfinished screen OCR after key release. Context already captured while speaking can still help. No extra generation pass or new dependency added.
- Home/Settings/menu show the selected key and enhanced shortcut clearly. Existing themes remain.

## Local evidence

- **156 Mac checks** passed, including actual AppKit event handler scenarios: plain hold/release, both Shift orders, opposite Command held on release, duplicate flag events, quick tap, double-tap hands free, triple Right Shift and key changes.
- **118 Windows text-rule checks** passed locally; Windows app cross-build passed. No current Windows interaction test was run from this Mac.
- **13 Linux core checks**, **4 distribution assertions**, caption-host fixtures and JS extraction fixtures are separate checks, not Linux desktop/microphone evidence.
- **6/6 real Apple on-device AI checks** passed against synthetic Mail context containing sender and recipient names plus a deliberately stale style string: cleanup, enhanced writing, Spanish writing, translation, rewrite and keeping a legitimate name in content. Script: `sh scripts/check-ai-writing.sh`. No microphone, live email, clipboard insertion or external send is used in that script.
- Numbers changed from 48000 to 8000 are rejected by cleanup. This is a digit-preservation check, not semantic proof that every fact or negation is correct.

## Limitations / release

GitHub source access works but a workflow dispatch still returns **HTTP 422: Actions has been disabled for this user**. Do not publish or mark a release fully checked until Actions is restored and required platform checks pass. Local installation/signature/version and any audio-lifecycle checks are recorded after they actually occur, not inferred from source tests. No claim of a 50× improvement or a perfect model. All existing live-meeting connector and Linux-preview limits remain.

## Local installation

The running app was idle (menu showed Start Note Taker), clean quit/build/install succeeded, local code-signature verification passed, and bundle version **2.10** was confirmed running. The menu reports **Right Command**, the new key picker is present, and English/Spanish (`en_US`, `es_US`) and other user preferences were preserved. Only fresh/missing-key preferences change to Right Command; existing explicitly chosen alternatives are not forcibly reset. No private notes or history were removed. Public latest remains v2.8 until account-level Actions is restored and release checks can run.
