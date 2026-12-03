# Design

## Context

The cue list toolbar draws Search, the filter, three layout icons, Live, and Jump, with `toolbar_split` twice in the draw loop. `tests/cue_list_view_test.lua` requires that count. A selected cue is `selected[marker_id]`. `selected_ids(list_rows)` returns those ids from the full list. `commit("TCM Time", ...)` is the existing time undo, and `host.apply_cue_time` moves the item and the marker while keeping the id and the name. `host.begin_batch` keeps one snapshot for several moves. `frame_rate` in `src/cue_list.lua` uses 30 when the rate is missing or not positive. See proposal.md for why.

## Goals / Non-Goals

**Goals:**

- Six labeled buttons after Jump, in one new group.
- One delta applied to every selected cue, through the existing time edit.

**Non-Goals:**

- Moving a cue that is not selected in the list.
- Moving the play position or changing the selection.
- Clamping a time at zero.
- A new icon for each delta.

## Decisions

### One group after Jump

Draw `toolbar_split`, then the six buttons, immediately after `jump_button` and before `right_tools`. The labels are the button text: `-1s`, `-10f`, `-1f`, `+1f`, `+10f`, `+1s`. Use `ImGui_Button`, so the label is visible. The draw loop then has three `toolbar_split` calls, and the test count changes from 2 to 3.

Rejected: pairing each minus with its plus (`-1f` `+1f`, then `-10f` `+10f`). The row runs from the largest step back to the largest step forward, so the small steps sit in the middle.

Rejected: placing the six buttons in the Live group. The mode switches and the deltas would be one run of controls, and the line the spec asks for between Jump and `-1s` would be missing.

Rejected: an icon button whose word is painted beside a symbol. The delta is the whole label.

### The delta is frames over the rate, plus seconds

`nudge_delta(frames, seconds, fps)` returns `frames / rate + seconds`, using the same rate rule as the clock. `+1f` is `(1, 0)`, `-10f` is `(-10, 0)`, `+1s` is `(0, 1)`, and the minus buttons use the negative count.

On a click, take `selected_ids(list_rows)`. An empty list returns without an undo block. Otherwise `commit("TCM Time", ...)` calls `host.apply_cue_time` for each id with that row's time plus the delta. The batch keeps later cues on the same snapshot.

Rejected: nudging the arrange selection. The list selection is the set the user named.

## Risks / Trade-offs

- [The toolbar requirement is also rewritten by `timeline-jump-mode`] → This text keeps Jump in the Live group and adds the transport group after it. Archive this change after that one.
- [A selected cue is hidden by search] → `list_rows` is the full list, so that cue still moves.
- [A time goes negative] → The clock already draws a negative time. The nudge does not clamp.

## Migration Plan

The buttons only move cues the user selects. Nothing stored in the project changes until a button is used, and that move is one `TCM Time` undo.
