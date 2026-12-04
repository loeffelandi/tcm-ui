# Proposal

## Why

When a cue shows both the executor color and the child track color, the Executor cell cuts them at the midpoint. The two colors stay readable, but the join is a hard edge.

## What Changes

- The two colors still own the left and the right of the cell. The left edge stays the executor color and the right edge stays the track color.
- A band centered on the middle blends from the executor color into the track color. Outside that band each color stays solid.
- A cell with one color, or with neither color, is unchanged.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The split Executor cell blends the two colors across the middle instead of cutting them on a hard edge.

## Impact

- `scripts/tcm-cues.lua` paints the split cell.
- The unarchived change `executor-track-cell` says the left half is one color and the right half is the other. Archive that change first. This change replaces that hard split.
- The color menu, marker names, and marker colors stay as they are.
