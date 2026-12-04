# Proposal

## Why

Delta is the gap to the previous cue, and the cue list never says so. The rest of that window is still German.

## What Changes

- The delta heading is the symbol Δ with `prev` or `next`. It starts on `prev`. Activating it switches. Hovering it states the direction in a sentence: seconds after the previous cue, or seconds before the next cue. Switching does not move a cue.
- `prev` stays the current gap. `next` is the following cue's time minus this cue's time. The empty end is the first cue in `prev` and the last cue in `next`. Editing uses that same neighbor as the anchor.
- Every visible cue-list label, heading, tooltip, and undo name is English. The time heading is `Time (s)`. The command heading is Command.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Delta can face the previous or the next cue, the heading shows that with a symbol, and the cue list UI is English.

## Impact

- `src/cue_list.lua` computes the next gap and the time edit from that neighbor. `scripts/tcm-cues.lua` draws the heading and the English strings.
- The parked waveform window and the new-cue action stay as they are.
- `cue-settings-menu` uses the same English names for the controls it already names.
