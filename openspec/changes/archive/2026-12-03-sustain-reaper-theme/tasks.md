# Tasks

## 1. Palette

- [x] 1.1 Add one palette of the Sustain colors, including record `#C4453C`, with no `reaper` dependency, and verify `lua tests/sustain_palette_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: background `#0A0A0A`, raised `#1A1A1A`, alternate `#2A2A2A`, well `#111111`, text `#F5F5F0`, muted `#888888`, accent `#6CBB89`, hover `#7DD49B`, dim `#4A9A6A`, and record `#C4453C`
- [x] 1.3 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0

## 2. REAPER theme

- [x] 2.1 Add a REAPER theme zip whose arrange, track, mixer, transport, toolbar, timeline, marker, region, item, peak, MIDI, routing, dock, and list colors come from that palette, and whose panel images do not paint over those colors with the Default 7.0 panels, and verify a test reads those colors from the theme file
- [x] 2.2 Set the theme's UI text to DM Sans, ship that font with the theme, and verify the theme does not assign Bebas Neue to track names, item labels, toolbars, or lists
- [x] 2.3 Verify the theme is not selected in the running REAPER instance

## 3. TCM windows

- [x] 3.1 Draw the cue list and the waveform window from the palette and DM Sans, and verify `sh scripts/check.sh` exits 0

## Workflow follow-up

- Archive `sustain-reaper-theme` after review.
- Select the theme in REAPER only when that is asked for.
