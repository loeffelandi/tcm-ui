# Design

## Context

See proposal.md for why the countdown moves. `time_text` in `src/cue_list.lua` returns `-%.1fs` for a cue after the play position while live mode is on, and `%.3f` otherwise. `gap_text` always returns the gap, or an empty string for the earliest cue. `scripts/tcm-cues.lua` draws those two strings in adjacent columns. `cell` copies a new value into the input only while that input is not active, and a committed number goes through `time_from_delta`.

## Goals / Non-Goals

**Goals:**

- One function chooses the Delta string from the cue list, the play position, and live mode.
- Zeit always shows the cue time. The Delta input stays the same `cell` the gap edit already uses.

**Non-Goals:**

- A second editor for the gap beside the countdown.
- Changing `time_from_delta`, the fade bar, the theme colors, or the column headings.
- An ADR. The column choice is the behavior in the spec.

## Decisions

### Delta text is chosen before the gap

`delta_text(cues, marker_id, position, live)` returns `-%.1fs` of `cue time - play position` when live mode is on and the cue time is after the play position. That includes the earliest cue. Otherwise it returns `gap_text`. A cue at the play position takes the gap. The module still does not call the host, and the countdown adds no project offset.

The rejected alternative is teaching `gap_text` about live mode. The gap tests would then need a play position for a value that is not a gap. The other rejected alternative is leaving the countdown in `time_text`. Zeit would keep hiding the cue time.

### Zeit stops counting

`time_text` always returns the cue time as `%.3f`. Its arguments stay, so the editor call does not change shape. Live mode and the marked cue no longer change that string.

### The countdown reuses the gap cell

The table passes `delta_text` into the existing `cell`. While the input is active, `cell` keeps the typed text, so the ticking value does not replace it. Leaving the cell still calls `time_from_delta`. `tonumber` rejects `-2.2s`, so committing the countdown text does not move the cue. Committing `3` still moves that one cue to the preceding time plus 3.

The rejected alternative is a read-only countdown and a separate edit control. The column would no longer be the gap editor the list already has.

## Risks / Trade-offs

- [The gap of a cue that is still ahead is hidden until playback reaches it] → Live mode off, and any cue at or before the play position, shows the gap again. The edit path is unchanged.
- [A countdown rounded to one decimal can read `-0.0s`] → The same format the Zeit countdown uses today.
- [Deleting the trailing s and committing `-2.2` is a negative gap] → A number is still a gap, which the spec already moves.

## Migration Plan

No stored marker changes. Revert `delta_text` and the Zeit branch to put the countdown back in Zeit.
