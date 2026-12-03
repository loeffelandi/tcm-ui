# Proposal

## Why

The cue list shows each cue's start time and, in live mode, a countdown, but not the gap between one cue and the next. That gap is how a show is tightened or opened, and today it can only be set by typing a new absolute time.

## What Changes

- The cue list gains a Delta column beside Zeit in every layout.
- Delta shows the time from the previous cue in the song to this cue, in seconds with three decimal places, and without a project offset.
- The first cue has an empty delta. Editing that cell does not move it.
- Editing a later cue's delta moves that cue item and its marker so the gap becomes the typed value. The marker id and the marker name stay. Other cues stay at their times.
- A value that is not a number leaves the cue where it is.
- Live mode keeps the countdown in the Zeit column. Delta stays the gap between cues.
- Search, the executor filter, and the layout do not change which cue is the previous one.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The cue list columns include Delta, and editing Delta moves that one cue.

## Impact

- `src/cue_list.lua` computes the gap. `src/cue_editor.lua` turns a delta into a time. `scripts/tcm-cues.lua` draws and edits the column. Tests cover the gap, the first cue, and a move that keeps the marker id.
