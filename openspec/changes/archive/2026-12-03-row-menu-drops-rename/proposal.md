# Proposal

## Why

When several cues are selected, the row menu shows a text field whose empty hint is `test 1x2`. That field looks like a stray menu line. The Name cell already renames that same selection with the same syntax. The menu field is a second place for one action.

## What Changes

- **BREAKING:** The row menu no longer shows a rename field, for one cue or for a selection. Add above, Add below, Delete, and the color controls stay.
- A rename of several cues happens in the Name cell of a selected cue. `test 1` still counts up. `test 1x2` still repeats a block. A name with no trailing number is still copied onto every selected cue. One undo stays TCM Rename.
- The menu no longer draws a separator for a rename group.
- Cue numbering stays in the Cue cell. It still uses the same cues a rename of that click would use.

Out of scope: the rename syntax itself, the Cue cell's character filter, the Help popup, the toolbar, and add, delete, and color.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The row menu no longer renames. The Name cell is the only place a selection is renamed. Menu separators no longer include a rename group. Renumber still follows the cues a Name-cell rename would use.

## Impact

- `scripts/tcm-cues.lua` drops the menu field and the separators that exist only for it.
- `tests/cue_list_view_test.lua` stops requiring that field.
- The cue-editor spec no longer requires a menu syntax field.
