# Tasks

## 1. Theme chrome mapping

- [x] 1.1 Add a module that maps the theme keys in design.md to window roles, omits a missing key, and lightens or darkens hover and pressed states from the role they come from. The module source does not contain `reaper`. Verify `lua tests/theme_chrome_test.lua` exits 0: Sustain's keys produce list background `#0A0A0A`, text `#F5F5F0`, muted `#888888`, well `#111111`, button `#1A1A1A`, border `#2A2A2A`, selection `#6CBB89` with text `#0A0A0A`, and play cursor `#6CBB89`; a list background that is not `#0A0A0A` stays that color; a missing `genlist_selbg` omits the selection.

## 2. Windows

- [x] 2.1 Draw the cue list and the waveform window from that mapping, using `GetThemeColor` for the keys, and draw their text with the system UI font `sans-serif`. Do not load DM Sans. Leave stored cue, executor, and track colors on their existing conversion, and leave the waveform track-color cycle as it is. Idle icons use the text role, an armed control uses the selection fill and selection text, a search match uses the selection color, and the live fade bar and the waveform playhead use the play-cursor role. Verify both scripts contain neither `sustain_palette` nor `DMSans`, and verify `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive the change after review.
