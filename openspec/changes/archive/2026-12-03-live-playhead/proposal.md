# Proposal

## Why

In live mode the countdown is colored text, so the track color is hard to read as a cue approaching. Passed cues look the same as upcoming ones, and the current cue uses a faded selection color, so it blends into a selected row.

## What Changes

- A countdown in Delta MUST show a bar that fills from the right. The bar MUST use the track color, or the executor color when the track has none. The countdown text MUST use the normal text color.
- A cue before the play position, other than the current cue, MUST draw its text in the muted color.
- The current cue MUST use a playhead color that is not the selection color.

## Capabilities

### Modified Capabilities

- `cue-editor`: The live countdown is a right-to-left bar. Passed cues are muted. The current cue is distinct from the selection.

## Impact

- `src/cue_list.lua` reports how full the countdown bar is
- `src/theme_chrome.lua` adds a playhead color
- `scripts/tcm-cues.lua` draws the bar, mutes passed rows, and paints the current row with the playhead color
