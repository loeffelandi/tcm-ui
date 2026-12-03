# Proposal

## Why

Editing a cue number across a multi-selection copies the same value onto every row, so "1" on four cues stays "1" four times. The Name column already counts from a trailing number in time order; cue numbers need the same gesture. Separately, the same cue number can appear more than once on one executor. That is allowed, but the list must show it so the operator can see the other call times without scanning the project.

## What Changes

- When more than one cue is selected and the edited cue is among them, the Cue cell uses the renumber syntax. `1` counts by 1, `1/0.01` sets the step, and `11x2/0.5` or `11.2 x4/0.2` repeats a block. Undo `TCM Number`.
- A typed cue number that is not that syntax, including empty, MUST give every selected cue that exact text.
- A single selected cue, or a cue outside the selection, MUST keep writing only that one cue number.
- The row menu MUST NOT show Renumber.
- The Cue cell MUST show a warning icon when that non-empty cue number appears more than once on the same executor (folder), including on different child tracks of that folder.
- Hovering the icon MUST list the other times (same executor, same cue number), not including the hovered cue's own time.
- Empty cue numbers MUST NOT count as duplicates.

## Capabilities

### New Capabilities

- (none)

### Modified Capabilities

- `cue-editor`: The Cue cell applies the renumber syntax to a selection. The row menu has no Renumber item. Duplicate cue numbers on one executor show a warning icon with the other times on hover.

## Impact

- `scripts/tcm-cues.lua` Cue column apply path and Cue cell drawing
- Pure helpers in `src/cue_list.lua` for duplicate times, and `editor.number_cues` for the Cue-cell syntax
- The row menu drops Renumber. The Cue cell calls `host.number_cues` for a multi-selection
- Tests in `tests/cue_list_view_test.lua` and either `tests/cue_multi_edit_test.lua` or a small pure test for duplicates
