# Design

## Context

See proposal.md for why. `clock_text` in `src/cue_list.lua` already turns a time into hours, minutes, seconds, and frames, and an unset or non-positive rate becomes 30. `duplicate_times` groups by executor folder and cue number and is drawn in the Cue cell. `host.jump_to` moves the edit cursor and seeks playback. `right_tools` places Help, one separator, and the settings gear. The loop draws exactly two `toolbar_split` calls, and `tests/cue_list_view_test.lua` requires that count.

## Goals / Non-Goals

**Goals:**

- A pure list of time clashes, and a toolbar control that jumps with the existing `host.jump_to`.

**Non-Goals:**

- Blocking an edit, rewriting a marker, or closing the window.
- Changing the duplicate-cue-number warning.
- Revealing a filtered or untabbed row after the jump.
- A fourth toolbar group or another `toolbar_split`.

## Decisions

- Group by the executor folder plus the signed frame index that `clock_text` already computes: `floor(abs(seconds) * rate + 1e-4)`, with the sign kept so a negative time does not meet its positive twin. A nil or `""` folder is left out. One result per group carries the executor, the smallest stored time in the group, and the clock of that frame. Sort by that time, then by executor name. The alternative of exact second equality leaves 1.000 and 1.020 as two cues at 25 fps, which is still one console frame. The timeline epsilon of 0.0005 is for item edges and is not a frame.

- The jump uses that smallest stored time. The alternative of seeking the frame boundary would land off every cue.

- Draw the control inside `right_tools`, before Help, and only when the list is not empty. Pass `host.list_cue_rows()` and `host.frame_rate()`, not the filtered rows. Reuse the `warn` icon. The hover text is `Time clash`. The popup id is `time-clash`. Each row reads `Main 00:00:01:00` and calls `host.jump_to`. Include one icon width in `place_at_right` only while the control is shown, so the gear stays at the right edge. The alternative of a new group after Live would add a third separator, which the toolbar test rejects, and would put Live no longer last among the groups.

## Risks / Trade-offs

- [The reserved width is short by one icon] → The gear overlaps Help. The width adds `22 + spacing` only while the list is not empty, and adds nothing otherwise.
- [A jump leaves the cue off the current tab or under the search] → The jump matches Jump to cue and does not change search, filter, or layout.
- [Two times in one frame are not equal] → The stored times stay different. The menu still has one entry, and the jump uses the earlier time.
