# Design

## Context

The cue list toolbar draws Search, the filter, three layout icons, then `toolbar_split`, then Live, then `right_tools`. The draw loop calls `toolbar_split` twice, and `tests/cue_list_view_test.lua` requires that count. Live is `icon_button("Live", "live", live, true, false)` and `live` starts false for the session. The jump icon already exists as `kind == "jump"`.

Every text cell is a full-width `Selectable`, and `watch(marker_id, edit_token)` runs after each cell. A left click on a cell reaches `watch`, which applies the click selection gesture. `active_rows` holds the rows of the table currently drawn, including `row.time`. Each row's first column calls `host.jump_to` from its Jump to cue triangle. `host.jump_to` is `SetEditCurPos(pos, true, true)`: the arrange view follows, and playback seeks only while it is running. See proposal.md for why.

## Goals / Non-Goals

**Goals:**

- One left click on a cue row, while jump mode is on, calls the existing jump once.
- The button sits in the Live group without a third separator.

**Non-Goals:**

- Jumping from a click on a cue item in the arrange view.
- Jumping when the row is selected by keyboard.
- Persisting jump mode, or starting playback when transport is stopped.
- Revealing a hidden row.

## Decisions

### Jump sits after Live

Draw a Jump button immediately after `live_button` and before `right_tools`. Use `icon_button("Jump", "jump", jump, true, false)`. `jump` starts false, like `live`, and is not stored. No extra `toolbar_split`.

Rejected: a new group after Live. That needs a third separator, and the toolbar test rejects any count other than two.

Rejected: an icon without the word. Live is the labeled mode switch, and Jump is the same kind of control.

### Jump from the row click

In `watch`, when a left click lands and jump mode is on, find the clicked row in `active_rows` by marker id and call `host.jump_to` with that row's time. Do this before the selection gesture so the jump uses the row that was clicked even when the gesture changes the selection. The selection gesture itself does not change. A click on an already selected row reaches the same branch and jumps again.

Rejected: making the whole row one widget. The cells must stay editable and keep their own click gestures.

Rejected: a separate invisible button over the row. It would swallow clicks meant for the cells and the row menu.

### No jump inside a field that is already editing

`watch` skips its click branch while `active[edit_token]` is true. Keep that rule for the jump. The click that enters a field still jumps; placing the caret afterwards does not.

Rejected: jumping from every mouse press. Editing a Time or Name cell would move the play position while the user works.

### The arrange click path is removed

An earlier draft put jump mode on arrange-view item clicks. That needs mouse polling through JS_ReaScriptAPI, a second copy in `tcm-arrange.lua`, an ExtState bridge, and it competes with REAPER's own edit-cursor move on a media item click. The list click is the requested trigger and runs inside the ImGui frame, so none of that is needed. Remove `host.selected_cues`, `view.jump_target`, the polling, and the ExtState.

Rejected: keeping both triggers. Jump mode would then move playback on two unrelated gestures.

### The row triangle stays a direct jump

The triangle keeps calling `host.jump_to` on click. Jump mode does not wrap that call. The triangle does not change the row selection; it only jumps.

## Risks / Trade-offs

- [A click in the Executor cell opens a color menu and now also jumps] → The row click is the mode's trigger. Turning Jump off restores the old behavior.
- [Modifier clicks jump too] → The selection gesture stays. Shift and command clicks jump to the clicked row like a plain click.
- [`host.jump_to` moves the arrange view] → The same call as the row triangle. The view follows the cursor.

## Migration Plan

Jump mode starts off each time the cue window opens. Nothing stored in the project changes. Turning the button off restores the old row-click behavior.
