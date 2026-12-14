# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

"Minimal", a Connect IQ (Monkey C) watch face for a single device: the Garmin Fenix 8 47mm AMOLED (`fenix847mm`, 454×454 px round, 326 ppi, CIQ 6.0.3).

- **What it shows:** only the time. It's inspired by the watch face of Garmin's Sleep focus mode (*Focus Modes → Sleep*), which shows the time in outlined digits. It matches that face pixel for pixel, but with filled digits.
- **Goals:** minimal power use and zero distraction.

## Commands

The SDK isn't on PATH. Use the full path:

```sh
SDK="$HOME/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-9.3.1-2026-12-07-7ab200325"

# Debug build
"$SDK/bin/monkeyc" -f monkey.jungle -d fenix847mm -o bin/Minimal.prg -y ~/.garmin/developer_key.der -w

# Release build (what goes on the watch)
"$SDK/bin/monkeyc" -f monkey.jungle -d fenix847mm -o bin/Minimal.prg -y ~/.garmin/developer_key.der -r -w

# Run in simulator (start it once, then load/reload the .prg)
"$SDK/bin/connectiq" &
"$SDK/bin/monkeydo" bin/Minimal.prg fenix847mm
```

- **Tests and lint:** there are none; a successful `monkeyc` build with `-w` is the check.
- **Developer key:** `~/.garmin/developer_key.der`, kept outside the repo. `*.der` and `*.pem` are gitignored.
- **Sideloading:** the Fenix 8 uses MTP on macOS, not USB mass storage. Copy `bin/Minimal.prg` to `GARMIN/Apps/` with OpenMTP, with Garmin Express quit.

### Verifying layout

- **Reference images:** the watch's own screenshots, 454×454 16-bit BMPs. Convert them with `sips -s format png`.
  - The simulator renders text about 1 px differently from the device. Use it for a rough check only, and tune pixel positions against device screenshots.
  - The night colour filter tints device screenshots amber; that's expected.
- **Comparing edges:** compare straight edges (flat tops and bottoms, stems, colon dots) at sub-pixel precision, by summing anti-aliasing coverage. Bounding boxes at a fixed threshold can be off by 1 px.
- **Simulator screenshots:**
  - `.claude/settings.local.json` allows `screencapture` outside the sandbox.
  - Get the window ID with `CGWindowListCopyWindowInfo` through `osascript -l JavaScript`, then run `screencapture -x -o -l<id>`.
  - The capture is at 2×. The 454 px screen starts at physical (270, 500) in the 1426×1954 window.
- **README image:** `docs/screenshot.png`, the same style as the garmin-loyalty-cards repo.
  - Crop a circle around the bezel: center (362, 477), radius 300 in 713×977 window coordinates, scaled ×2 for the capture.
  - Make the near-white background inside the outer ring transparent.
  - Output 720×720, shown at 360 px.
- **Font metrics:**
  - Copy the project to a temp dir and add `System.println(...)` calls, e.g. `Graphics.getFontAscent`.
  - Run it with `monkeydo` and redirect stdout to a file to read them. Never leave debug prints in `source/`.
  - TTF files are in `~/Library/Application Support/Garmin/ConnectIQ/Fonts/`.

## Architecture

Everything is in `source/MinimalView.mc`. `MinimalApp.mc` only returns the view.

- **Redraw:**
  - Full redraw in `onUpdate`, which runs once a minute in low power.
  - There's deliberately no `onPartialUpdate`, timer, sensor, complication or network use.
  - The font and all geometry are resolved once in `onLayout`.
- **Time:**
  - Vector `BionicBold` (the Sleep focus mode face's typeface) at `TIME_SIZE`. No built-in number preset has this size, and presets only exist in Medium anyway.
  - Drawn as one string, `TEXT_JUSTIFY_CENTER` at `TIME_CENTER_X`, with the font's own tabular spacing.
  - Positioned by baseline: `drawText`'s y = `TIME_BASELINE` − ascent.
  - `TIME_TOP` marks the digit top for the always-on band. The SDK has no glyph-bounds API.
  - These constants were measured against device screenshots of the Sleep focus mode face. Change them only with a new device comparison.
- **Always-on (AMOLED):**
  - `onEnterSleep`/`onExitSleep` toggle `_isSleep`.
  - In sleep, every other pixel row over the digits is blacked out, alternating each minute. This meets Garmin's burn-in rules (under 10% of pixels lit, no pixel lit for more than 3 minutes).

## Design decisions (agreed with the user, don't change without asking)

- **Only the time.** No other information: calendar, weather, battery, name day and similar ideas were declined.
- **Color and motion:** white on black only, no seconds, no animation.
- **Time format:**
  - Always 24 h, ignoring the device setting.
  - No leading zero on hours.
  - Minutes are zero-padded.
