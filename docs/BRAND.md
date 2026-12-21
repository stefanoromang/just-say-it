# Just Say It · small tools, clear thoughts

**Creator:** Stefano Roman Gunness. An original independent app, not a Microsoft/Google/CollectivIQ product.

## The mark

The notebook, pen and glowing microphone are the user's supplied artwork. The original JPEG is kept in `assets/brand/logo-original.jpeg`; it has an opaque checkerboard, not alpha transparency. The icon is the notebook, pen and microphone alone, on a clear background with no tile. The icon pipeline crops the artwork, lifts those three objects off the dark tile with Apple's on-device Vision (`scripts/cutout.swift`), adds a soft shadow so they read on light and dark backgrounds, then exports PNG, ICO and ICNS.

Rebuild on Mac, with Pillow available: `python3 scripts/build-brand-assets.py`. This is a developer asset tool, not a runtime dependency. App build uses the committed generated files, so users do not install Pillow. The notebook/microphone mark identifies the app; tiny menu/tray status symbols remain simple and use the existing cyan/pink/purple/green/orange activity colors for legibility.

## Voice

Friendly, useful and specific. “Your voice. Your words.” Not “perfect transcription”, “the smartest app ever” or promises about every locked-down PC. Have fun in the README, be plain about permissions, local data and preview status. Keep the creator story grounded in the existing stated purpose: less typing, less meeting-note juggling, more control over local tools.

## The workspace: clean and bright

Since 3.0.6 the app is light by default: a near-white background, white cards with a hairline edge and a soft shadow, dark ink, and one green accent. The accent marks the main button (one per screen), the page you're on in the sidebar, links and small highlights. Dark mode is the same layout on charcoal. The layout takes its cues from clean writing tools such as Grammarly (a short sidebar, roomy cards, one clear action), with Just Say It's own colors and icon; nothing of theirs is copied.

Settings saved before 3.0.6 move to Light and Green once. After that, whatever the person picks (Dark, System, another accent) is kept.

| Role | Light | Dark |
|---|---|---|
| Background | `#F6F7F9` | `#12161B` |
| Card | `#FFFFFF` | `#1C2229` |
| Writing area | `#FFFFFF` | `#161B21` |
| Edge | `#D5DAE1` | `#3A444F` |
| Text | `#16202B` | `#EEF1F4` |
| Secondary text | `#55606E` | `#AEB7C2` |
| Accent (text, icons) | `#0B7A5C` | `#5FD9B4` |
| Accent wash (selected page, icon tiles) | `#E3F4EE` | `#1D3A33` |
| Main button | `#0B7A5C`, white text | `#0B7A5C`, white text |

### SR Mode

SR Mode is the creator's own palette, offered as two more looks: **SR Mode Light** and **SR Mode Dark**. Neon red is the main color in both; the second color is Optimus Prime blue in light and Bumblebee yellow on black in dark. The layout is identical to Light and Dark.

| Role | SR Mode Light | SR Mode Dark |
|---|---|---|
| Background | `#EEF6F9` | `#000000` |
| Card | `#FFFFFF` | `#0A0B10` |
| Writing area | `#FFFFFF` | `#12141C` |
| Edge | `#C5D6DE` | `#3A3F52` |
| Text | `#0A2230` | `#F2F5FF` |
| Secondary text | `#4A6170` | `#A9B1C6` |
| Red (selected page, links) | `#B8000F` | `#FF5C5C` |
| Red wash (selected page, icon tiles) | `#FDE8EA` | `#2A0A0C` |
| Main button | `#C8000F`, white text | `#D40F18`, white text |
| Second color (numbers, small icons) | `#1447E6` blue | `#FFF200` yellow |

The brand reds `#E60012` and `#FF1A1A` are slightly darkened for the main button so white text on it reaches 4.5 to 1.

These roles are implemented in `Appearance.swift`, Windows `AppTheme.cs` and Linux `appearance.py`. Tests check that every text color reaches at least 4.5 to 1 contrast on every background, and white on the main button. Windows high contrast stays with the operating system, and Mac increased contrast darkens card edges. No moving glow, extra animation or new font dependency. Red Stop actions and native keyboard focus remain meaningful.

## Screenshots

`docs/screenshots/` contains captures of production SwiftUI views rendered on Mac with synthetic, labelled text. They are real views, not evidence of a live call, translation or Windows/Linux rendering. They contain no customer transcript, account information or desktop background. Rebuild using `zsh scripts/capture-showcase.sh` on Mac. The showcase does not boot recording/hotkeys or send anything to CollectivIQ. It runs with a temporary home folder and default sample preferences, and fails if the real `prefs.json` or `history.json` changes.
