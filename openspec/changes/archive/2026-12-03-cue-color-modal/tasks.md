# Tasks

## 1. Name cell highlight

- [x] 1.1 Stop passing `key == "cue_name"` into `show_text` from `field_cell` in `scripts/tcm-cues.lua`. Leave the current-cue flag on the Time and Delta calls. In `tests/cue_list_view_test.lua`, replace the check that requires `show_text(marker_id, value or "", token, key == "cue_name")` with a check that fails while that call remains and that still requires the Time and Delta calls to pass the current-cue flag. Verify with `lua tests/cue_list_view_test.lua`.

## 2. Color modal

- [x] 2.1 In `row_menu_body`, remove `ColorPicker3` and the Clear button. Add a Color item that stores `view.menu_targets` and the clicked cue's own color and does not write. Open the modal on the next frame at window level, outside the menu popup. Draw Old and New swatches in that modal: a 0 color is an empty box, New copies Old until the first change, and the wheel uses no numeric inputs and no side preview. The first change writes through `begin_color_undo` keyed to the modal, not to `cue-row`. Closing the modal ends that undo as TCM Color. Clear ends it, commits color 0 as its own TCM Color undo, and leaves the modal open. A missing marker stays a no-op with no dialog. Keep the separator between Delete and Color. Verify with `lua tests/cue_list_view_test.lua` after 2.2.

- [x] 2.2 Point the row-menu slice in `tests/cue_list_view_test.lua` at `row_menu_body` only. It must fail if that body contains `ColorPicker3` or a Clear button, and it must require the Color item. A separate modal slice must require `ColorPicker3`, the labels Old and New, Clear, the modal undo id, and `end_color_undo` when the modal is not open. The executor cell menu check must still reject `ColorPicker3`. Verify with `lua tests/cue_list_view_test.lua` and `sh scripts/check.sh`.
