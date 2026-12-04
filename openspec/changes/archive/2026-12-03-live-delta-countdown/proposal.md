# Proposal

## Why

In live mode the remaining time counts down in Zeit, so that column no longer shows the cue time, while Delta stays the fixed gap. During a show the running time belongs on Delta, and Zeit should keep the cue time.

## What Changes

- **BREAKING** While live mode is on, every cue after the play position shows the remaining time in Delta, with one decimal place, a leading minus, and a trailing s. That includes the earliest cue.
- **BREAKING** Zeit shows the cue time with three decimal places while live mode is on, including cues that are still ahead.
- A cue at or before the play position keeps the gap in Delta. The earliest of those cues stays empty. Live mode off keeps the gap in every Delta cell.
- A number typed into Delta still sets the gap to the preceding cue. The countdown text does not move the cue. While the cell is being edited, the countdown does not replace the typed text.
- The fade bar stays in Zeit. Live mode still adds no project offset and still does not rewrite markers.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The live countdown moves from Zeit to Delta for every cue after the play position. The gap remains the Delta of a cue that playback has already reached, and of every cue while live mode is off.

## Impact

- `src/cue_list.lua` chooses the Delta text. `scripts/tcm-cues.lua` draws that text in the Delta cell and keeps the cue time in Zeit.
- `tests/cue_list_view_test.lua`, `tests/cue_list_delta_test.lua`, and `tests/live_fade_bar_test.lua` cover the countdown, the gap, and the cue time beside a running fade.
