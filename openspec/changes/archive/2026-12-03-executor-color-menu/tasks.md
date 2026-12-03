# Tasks

## 1. Menu contents

- [x] 1.1 Add a pure `color_menu(folder, subtrack)` in `src/cue_list.lua`. An empty folder returns no names. A cue on Main returns Main. A cue on Drums under Main returns Main, then Drums. Verify with those cases in `tests/cue_list_view_test.lua` and `sh scripts/check.sh`.

## 2. One menu and the child track

- [x] 2.1 Add a host write that sets one named child track's color and does not write a marker. Draw the Executor menu once from the opened row, after the rows, using `color_menu`. The executor control uses the existing folder-color write. The child control uses the new write. Do not build that menu inside the row loop. Leave the grouped heading, `tcm-track-color`, and the track panel unchanged. Verify `tests/cue_list_view_test.lua` checks that the menu is drawn once and that the child-color write does not call `set_marker`, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive `cue-list-columns`, then `executor-track-cell`, then this change.
- Archiving this change replaces the click rule in `executor-track-cell` that sets only the executor color.
