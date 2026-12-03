# Design

## Context

See proposal.md for why the cue list gains search, an executor filter, two extra layouts, a last-played mark, and a live countdown. `scripts/tcm-cues.lua` draws one table. `host.play_position` already returns the play position. The project offset stays out of the time readout.

## Goals / Non-Goals

**Goals:**

- Decide matching, the last played cue, and the remaining time in a pure module.
- Draw the three layouts in the cue list and keep command, fade, delay, and rename on the checkbox selection.

**Non-Goals:**

- Applying the project offset or changing the cue time to SMPTE.
- Fading cues that are earlier than the marked cue.
- Editing `scripts/tcm-ui.lua`.
- Moving cues between executors from the list.

## Decisions

### One pure module answers the view questions

A module with no `reaper` dependency takes the cue rows, the search text, the filter, and the play position. It returns the visible rows, the marked marker id, and the countdown text. The window only draws that result.

The rejected alternative is to compute the match and the countdown inside the ImGui loop. The tests would then need REAPER.

### The filter follows the selected track

The filter reads the executor the host already resolves for the selected track: the folder when the track is inside one. Off means no filtering. A selected track outside a folder does not hide cues.

The rejected alternative is a separate executor dropdown. The request is the executor that is selected.

### Three layouts share one row model

The one-table layout stays the current table. Side by side draws one table per visible executor in a horizontal group. Tabs draw one table for the open executor. Each table keeps Zeit, Cue, Name, Befehl, Fade, and Delay. The one-table layout also keeps the Executor column. The checkbox selection is shared across layouts, so a command, fade, delay, or rename still applies to every selected cue. "Alle auswählen" sets that selection to the cues visible in the current layout, search, and filter. "Auswahl aufheben" clears every checkbox, including cues the filter hides. The last-played mark stays independent of both.

### The mark follows the play position

The marked cue is the last row whose time is less than or equal to `host.play_position()`. The mark is a row highlight, not a checked box. Live mode replaces the time text of later rows with the remaining time formatted as `-%.1fs`. The marked row keeps the cue time, formatted as it is today. While live mode is on, the window scrolls the marked row into view.

The rejected alternative is a countdown only on the next cue. Every later cue shows how long until it fires.

## Risks / Trade-offs

- [Side-by-side tables are wide] → They scroll horizontally. The one-table layout remains one switch away.
- [Live mode and an active edit share a row] → A cell that is being edited keeps its buffer. The countdown does not replace a time cell while that cell is active.
- [The marked cue is on a tab that is not open] → Live mode opens that executor's tab so the marked cue stays visible.

## Migration Plan

Add the module and its test, then the controls in `scripts/tcm-cues.lua`. No project data changes. Rollback removes the controls and leaves the single table.

## Open Questions

None.
