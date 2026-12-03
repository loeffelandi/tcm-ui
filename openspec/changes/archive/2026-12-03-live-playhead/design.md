# Design

## Context

See proposal.md for why. The countdown text is tinted with the executor color. The current row uses the selection color at alpha `0x66`. Passed cues use the same text color as upcoming cues.

## Goals / Non-Goals

**Goals:**

- Fill the countdown from the right edge as playback moves from the previous cue toward this one.
- Keep the countdown text in the normal text color.
- Mute passed cues and separate the current row from a selected row.

**Non-Goals:**

- Changing the fade bar in the Time cell.
- Changing which cue counts as current.

## Decisions

### The bar measures the approach

The fill is `(play position - current cue) / (this cue - current cue)`, clamped to 0..1, for every cue still ahead. Before the first cue the start is 0. A cue at or before the play position has no bar. The filled rectangle starts at the right edge. Rejected: tinting the text, because the track color belongs on the bar.

### The playhead is not the selection

The last played row is a frame in the playhead color, not a filled row. The Jump to cue triangle on that row uses the same color. Time and Delta of that row use the play color whether or not live mode is on, so the mark stays visible beside a cue color. A cue color starts at the Cue column and skips Time, Delta, and Executor. When the play cursor color matches the selection, or the play cursor is missing, the frame color is lightened by 72. A selected row keeps the selection fill. Rejected: filling the whole row, because that hid the cue colors.

## Risks / Trade-offs

- [A countdown with no previous cue uses time zero as the start] → The first cue still fills across the project start.

## Migration Plan

No stored data changes. The next live draw uses the bar and the playhead color.
