# Proposal

## Why

A cue on a child track is not the executor. The Executor column names only the folder, so Main and Drums look the same, and the cell can show only one of the two track colors.

## What Changes

- The Executor column names the executor and the track together when the cue sits on a child track, as `Main/Drums`.
- When both the executor color and that track's color are set, the cell is split in half: executor color on the left, track color on the right.
- When only one of those colors is set, that color fills the cell.
- A cue that sits on the executor track keeps the executor name alone and one color for the whole cell.
- No separate Track column. Clicking the cell still sets the executor color and does not rewrite the marker name.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The Executor column shows the track name beside the executor and splits the cell between the executor color and the track color.

## Impact

- `scripts/tcm-cues.lua` draws the Executor cell.
- `src/reaper_host.lua` supplies the color of the track the cue sits on.
- Cue-list tests cover the label and which color fills the cell.
- The unarchived change `cue-list-columns` still says the Executor column is filled entirely with the folder color. This change is archived after that one, and its delta then replaces that sentence.
