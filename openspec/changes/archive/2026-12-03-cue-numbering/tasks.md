# Tasks

## 1. Number planner

- [x] 1.1 Add `number_cues` to `src/cue_editor.lua` that sorts by time the same way rename does, reads the start from the first cue number, adds with decimal integers, treats an empty step as 1, rejects a step below 0.01, zero, negative, or not a number, cycles only when the interval is a whole number of at least 1, leaves every number unchanged when the start is empty or not a number, keeps the first cue's stored text, writes a whole result with no decimal point, and drops trailing zeros. Verify the numbering scenarios from this change, except the menu, the toolbar, the rename, and the undo, in `tests/cue_multi_edit_test.lua`, and `sh scripts/check.sh` exits 0.

## 2. Menu and write

- [x] 2.1 Add `host.number_cues` in `src/reaper_host.lua` that writes `cue_number` through `apply_cue_fields` for every planned row after the first and does not write the first. In `row_menu_body` in `scripts/tcm-cues.lua`, show Step and Number, read the existing interval field and the menu's cue ids, and commit one undo named `TCM Number`. Leave the Rename button calling `host.rename_cues` with the name and the interval only. Verify `tests/cue_list_view_test.lua` requires `Step##row`, `Button(ctx, "Number")`, and `commit("TCM Number"` in the row menu and rejects Step and Number on the toolbar, and `sh scripts/check.sh` exits 0.

## 3. Separate modals

- [x] 3.1 Replace the inline Name, Interval, Step, Rename, and Number controls with Rename and Number menu items. Rename opens a modal with Name, Interval, and Rename. Number opens a modal with Step, its own Interval, and Number. Keep both items off a single-cue menu and off the toolbar. Verify `tests/cue_list_view_test.lua` finds the menu items and the two modals, finds no text field in the row menu, and `sh scripts/check.sh` exits 0.

## 4. Rename syntax

- [x] 4.1 Remove the Rename item and the rename modal. In the row menu, when more than one cue is targeted, one field accepts `test 1` to count up and `test 1x2` to repeat a block of two. Enter applies it to those cues in time order. Verify `tests/cue_multi_edit_test.lua` and `tests/cue_list_view_test.lua`, and `sh scripts/check.sh` exits 0.

## 5. Renumber syntax

- [x] 5.1 Rename Number to Renumber. Replace Step and Interval with one syntax field. `11x2/0.5` writes 11 and 11.5, and `11.2 x4/0.2` writes 11.2, 11.4, 11.6, and 11.8, then repeats the block. A plain number counts by 1. A slash sets the step. Verify `tests/cue_multi_edit_test.lua` and `tests/cue_list_view_test.lua`, and `sh scripts/check.sh` exits 0.

## 6. Syntax help

- [x] 6.1 Add a Help menu to the row menu that shows how names and numbers count and repeat. Verify `tests/cue_list_view_test.lua` finds Help, `test 1x2`, `11x2/0.5`, and `11.2 x4/0.2`, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Implement against the row menu from `cue-row-menu`. Do not put Step or Number on the toolbar.
