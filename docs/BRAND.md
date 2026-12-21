# Just Say It · small tools, clear thoughts

**Creator:** Stefano Roman Gunness. An original independent app, not a Microsoft/Google/CollectivIQ product.

## The mark

The notebook, pen and glowing microphone are the user's supplied artwork. The original JPEG is kept in `assets/brand/logo-original.jpeg`; it has an opaque checkerboard, not alpha transparency. The icon pipeline crops the artwork, zooms on the notebook, pen and microphone so they fill the tile (the small caption falls outside, which keeps the icon clear at 16 to 32 pixels), adds a fresh silver edge and rounded corners, then exports PNG, ICO and ICNS. The Mac icon sits on Apple's icon grid (824 of 1024) with a soft shadow. No generated substitute is used.

Rebuild on Mac, with Pillow available: `python3 scripts/build-brand-assets.py`. This is a developer asset tool, not a runtime dependency. App build uses the committed generated files, so users do not install Pillow. The notebook/microphone mark identifies the app; tiny menu/tray status symbols remain simple and use the existing cyan/pink/purple/green/orange activity colors for legibility.

## Voice

Friendly, useful and specific. “Your voice. Your words.” Not “perfect transcription”, “the smartest app ever” or promises about every locked-down PC. Have fun in the README, be plain about permissions, local data and preview status. Keep the creator story grounded in the existing stated purpose: less typing, less meeting-note juggling, more control over local tools.

## The workspace follows the icon

Not just a logo pasted onto a grey app: midnight enamel backgrounds, blue-black writing areas, brushed-silver outlines and restrained pink/violet/cyan light. Paper-white text keeps the content first. Light mode uses pale blue and white rather than forcing a dark window. Existing palette preferences choose the accent; they are not reset.

| Role | Dark | Light |
|---|---|---|
| Canvas | `#101626` | `#EEF2F9` |
| Raised panel | `#1B263B` | `#FFFFFF` |
| Writing area | `#121D30` | `#F8FAFE` |
| Silver edge | `#65748F` | `#79869C` |
| Text | `#EDF2FA` | `#202D44` |
| Secondary text | `#B9C5D8` | `#526078` |
| Microphone pink | `#F3A2CC` | `#9A315F` |
| Microphone cyan | `#74D9F1` | `#12667C` |

These semantic roles are implemented in `Appearance.swift`, Windows `AppTheme.cs` and Linux `appearance.py`. Theme tests check normal-text contrast; Windows high contrast stays with the operating system, and Mac increased contrast strengthens panel edges. No moving glow, extra animation or new font dependency. Red Stop actions and native keyboard focus remain meaningful. The pink-to-cyan line is decorative, not a recording indicator.

## Screenshots

`docs/screenshots/` contains captures of production SwiftUI views rendered on Mac with synthetic, labelled text. They are real views, not evidence of a live call, translation or Windows/Linux rendering. They contain no customer transcript, account information or desktop background. Rebuild using `zsh scripts/capture-showcase.sh` on Mac. The showcase does not boot recording/hotkeys or send anything to CollectivIQ. It runs with a temporary home folder and default sample preferences, and fails if the real `prefs.json` or `history.json` changes.
