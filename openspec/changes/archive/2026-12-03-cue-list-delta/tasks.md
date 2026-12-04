# Tasks

## 1. Gap

- [x] 1.1 Add a pure gap for the preceding cue in time order, with a shared time ordered by marker id, and verify `lua tests/cue_list_delta_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: a cue 2 seconds later is `2.000`, two cues at the same time give the greater marker id `0.000`, a hidden cue still supplies the gap, the earliest cue has no gap, a non-number does not produce a time, and delta 3 after a cue at 5 seconds is 8 seconds
- [x] 1.3 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0

## 2. Column

- [x] 2.1 Show Delta directly after Zeit in the list, the side-by-side columns, and the tabs, formatted as seconds with three decimal places and empty for the earliest cue, and verify the cue list script contains the Delta heading
- [x] 2.2 Editing a numeric delta moves that cue through the existing time move and leaves the marker name in place; the earliest cue and a non-number do not move; a selected neighbor does not move; verify with a REAPER smoke that does not save the project
- [x] 2.3 Keep the live countdown in the Zeit column while Delta stays the gap, and verify the delta test still shows `2.000` for a cue 2 seconds after its predecessor

## Workflow follow-up

- Archive `cue-list-delta` after review.
