# Tasks

## 1. Count from the Cue cell

- [x] 1.1 Make `editor.number_cues` copy text that is not the renumber syntax onto every cue, and keep `1`, `1/0.5`, `11x2/0.5`, and `11.2 x4/0.2` counting in time order including the first cue. Cover those scenarios in `tests/cue_multi_edit_test.lua`, and verify `sh scripts/check.sh` exits 0.
- [x] 1.2 In `scripts/tcm-cues.lua`, when the Cue cell changes and more than one selected cue includes the edited row, commit `TCM Number` through `host.number_cues` for the selection; otherwise write only that one cue. Remove the Renumber item and modal. Verify `tests/cue_list_view_test.lua` requires that path and rejects a Renumber item, and `sh scripts/check.sh` exits 0.

## 2. Duplicate warning

- [x] 2.1 Add a pure helper that returns the other times for the same non-empty cue number on the same executor folder, sorted by time. Cover same-executor duplicates, empty numbers, and other-executor isolation in a unit test, and verify `sh scripts/check.sh` exits 0.
- [x] 2.2 In the Cue cell, when not editing, show a warning icon when that helper returns times, and set the hover tooltip to those times as `%.3f`. Verify `tests/cue_list_view_test.lua` requires the helper call and the warn icon path, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive `cue-numbering` when reviewing finished changes, then archive this change after implementation.
