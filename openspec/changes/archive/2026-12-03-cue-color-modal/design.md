# Design

## Context

See proposal.md for why. `row_menu_body` in `scripts/tcm-cues.lua` draws `ColorPicker3` and a Clear button inside the `cue-row` popup. The undo block `cue-row` ends when that popup closes. `show_text` paints a selected `Selectable` on every text cell except when `keep` is set. The Name cell sets `keep` so the cue tint stays visible. Time and Delta set `keep` only for the current cue, so the play color stays visible.

The executor cell menu and the track-panel color button are separate and stay as they are.

## Goals / Non-Goals

**Goals:**

- The row menu contains a Color item and no picker.
- The modal opened from that item shows a fixed Old swatch and a New swatch, and writes through the existing cue-color path.
- The Name cell uses the same selected `Selectable` as Cue, Command, Fade, and Delay.

**Non-Goals:**

- Changing which columns receive a cue tint.
- Changing the play-color skip on the current cue's Time and Delta cells.
- The executor cell menu, the track-panel color button, and the rename behavior of the Name cell. The separator between Delete and the color control stays.

## Decisions

### The modal opens beside the menu, not inside it

Choosing Color stores the target marker ids and the clicked cue's own color, then asks for the modal on the next frame at window level, the same way `menu_pending` opens `cue-row`. The menu can close without closing the modal.

Rejected alternative: call `OpenPopup` for the modal from inside `cue-row`. The menu's close would close the modal with it. The cost of the next-frame open is one frame of delay.

Invariant: `ColorPicker3` is not inside `row_menu_body`. A violation puts the wheel back in the menu. Detection: `tests/cue_list_view_test.lua` fails if `row_menu_body` contains `ColorPicker3`, and fails if it does not contain the Color item.

### Old is a snapshot, and an empty color is not black

Old is the clicked cue's `cue_color` at the moment Color is chosen, including 0. The two swatches are drawn in the modal and labeled Old and New. A 0 swatch is an empty box. The wheel is `ColorPicker3` with no numeric inputs and no side preview, so the widget does not paint 0 as black beside the labels. The wheel's held value starts at the snapshot when it is non-zero, and at black only as the wheel position when the snapshot is 0. Until the first change, the New swatch copies Old, including empty. The first change updates the held value, the New swatch, and the cues.

Rejected alternative: pass the live row color as `ref_col` and show the picker's side preview. After the first write, Old would follow New, and a cue with no color would look black. The cost of our swatches is a few draw calls while the modal is open.

Invariant: after a write, Old is still the color from open. A violation makes Old and New the same swatch. Detection: the source check requires the labels Old and New in the modal and requires the snapshot to be taken before the write. The empty-versus-black case is a review question against the scenario "No own color starts empty", because the test harness does not draw swatches.

### The write targets are fixed, and the undo follows the modal

The ids come from `view.menu_targets` when Color is chosen. Later selection changes do not recompute them. Each picker change uses `begin_color_undo` with a modal id, not `cue-row`, so the menu closing does not end the block. Closing the modal ends it as TCM Color. Clear calls `end_color_undo`, then `commit("TCM Color", ...)` with color 0, and leaves the modal open. `host.set_cue_color` already returns false when the marker is missing; the modal ignores that and shows no dialog.

Rejected alternative: apply only when the user presses a confirm button. That adds a step the menu does not have today, and it splits the undo away from the drag the user already has. The cost of writing during the drag is that closing the modal does not revert; undo does.

Invariant: one open modal produces at most one open TCM Color block, and Clear does not extend that block. A violation leaves the drag and the clear as one undo, or ends the drag when the menu closes. Detection: the source check requires `begin_color_undo` to be keyed to the modal and `end_color_undo` when the modal is not open.

### The Name exception goes away

`field_cell` stops passing `key == "cue_name"` as `keep`. A selected Name cell uses the same selected `Selectable` as the other field cells. Time and Delta still pass the current-cue flag, so their play color is not covered.

Rejected alternative: stop drawing the selected `Selectable` on every cell and rely on the row background. That removes the highlight the other cells already use. The user asked to drop the exception, not the highlight. The cost of covering Name is that a selected row hides its cue tint on Name as well as on Cue, Command, Fade, and Delay. The tint returns when the row is not selected.

Invariant: the Name cell does not opt out of the selection highlight. A violation is the call `show_text(..., key == "cue_name")`. Detection: `tests/cue_list_view_test.lua` fails while that call remains.

### Frame path

The table draw does not gain a picker. `ColorPicker3` runs only while the modal is open, once per frame, not once per row. Name still costs one `Selectable`, which it already paid. Budget: `draw_rows` contains no `ColorPicker3`. Detection is the source check, not a timer.

## Risks / Trade-offs

- [A cue with no color still parks the wheel on black] → The New swatch stays empty until the first change, so black is not shown as the cue color. The wheel position is an implementation detail.
- [Selection highlight hides the cue tint on Name] → Accepted. The tint is visible again when the row is not selected.

## Migration Plan

No stored color changes. Rollback is reverting `scripts/tcm-cues.lua` and the view test. Colors already on markers stay.

## Open Questions

None. The modal writes during the drag, Clear leaves it open, and the target cues are fixed when Color is chosen.
