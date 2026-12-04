# Proposal

## Why

In Tabs and Side by side, a cue that sits on the executor track itself leaves the Track cell blank. The header names the executor, and the row does not. A cue on a child track already names that child.

## What Changes

- In Tabs and Side by side, a cue with no child track shows the executor name in the Track cell.
- A cue on a child track still shows only that child track's name. The cell does not add the executor name or a slash.
- The cell keeps the track color. On the executor track, that color is the executor track's color.
- The list layout stays as it is. Nothing writes a marker or adds an undo step.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The Track column in Tabs and Side by side names the executor when the cue has no child track.

## Impact

- The Track cell in `src/cue_window/executor.lua` chooses its text from the child track or, when there is none, from the executor.
- Tests cover both labels. No project state and no install change.

## Out of Scope

- The list layout, including the `Executor/Track` form.
- Header color, tab color, and the split fill used when a child track has its own color.
- Renaming a track or moving a cue onto another track.
