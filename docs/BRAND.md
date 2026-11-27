# Just Say It · small tools, clear thoughts

**Creator:** Stefano Roman Gunness. An original independent app, not a Microsoft/Google/CollectivIQ product.

## The mark

The notebook, pen and glowing microphone are the user's supplied artwork. The original JPEG is kept in `assets/brand/logo-original.jpeg`; it has an opaque checkerboard, not alpha transparency. The icon pipeline crops the actual icon and masks outside corners, then exports PNG, ICO and ICNS. No generated substitute is used.

Rebuild on Mac, with Pillow available: `python3 scripts/build-brand-assets.py`. This is a developer asset tool, not a runtime dependency. App build uses the committed generated files, so users do not install Pillow. The notebook/microphone mark identifies the app; tiny menu/tray status symbols remain simple and use the existing cyan/pink/purple/green/orange activity colors for legibility.

## Voice

Friendly, useful and specific. “Your voice. Your words.” Not “perfect transcription”, “the smartest app ever” or promises about every locked-down PC. Have fun in the README, be plain about permissions, local data and preview status. Keep the creator story grounded in the existing stated purpose: less typing, less meeting-note juggling, more control over local tools.

## Screenshots

`docs/screenshots/` contains captures of production SwiftUI views rendered on Mac with synthetic, labelled text. They are real views, not evidence of a live call, translation or Windows/Linux rendering. They contain no customer transcript, account information or desktop background. Rebuild using `zsh scripts/capture-showcase.sh` on Mac. The showcase does not boot recording/hotkeys or send anything to CollectivIQ.
