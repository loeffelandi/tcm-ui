# Tasks

## 1. Landing pass

- [x] 1.1 Skip a marker whose id is missing, false, or not a positive number in `marker_landing.plan`, and still plan the other markers. Verify with a case in `tests/marker_landing_test.lua` that exits 0.
- [x] 1.2 Add one pass the cue list and the settings control can both call. When the window's project is active and a marker is unlinked, land inside one undo block named `TCM Show markers`, then hide the ruler marker lane only when the action `Ruler: Show/hide all project markers` is on. When that project is inactive, change nothing and leave the lane as it is. When nothing is unlinked, create no track, no item, and no undo block, and still hide the lane. When the action is missing, keep the items and show no error. A second call after the items exist does not add a second item. A marker whose item is gone is landed again. A pre-existing non-folder track keeps its items. Verify with `lua tests/marker_landing_test.lua` exiting 0.

## 2. Cue list open

- [x] 2.1 From `scripts/tcm-cues.lua`, run that pass on the first frame where the shown project is active, and not on a later frame. Verify with a test that two active frames call the pass once, an inactive frame does not call it and does not consume the one run, and `lua tests/marker_landing_test.lua` exits 0.
- [x] 2.2 Update `docs/manual.md` so the cue list section says opening the list lands unlinked markers, hides the ruler marker lane, and Settings contains Land markers to run that again. Leave the arrange helper described as the follow loop. Verify `lua tests/install_keys_test.lua` exits 0 and the manual contains those statements.

## 3. Settings control

- [x] 3.1 Add a Land markers button to the settings menu in `src/cue_window/toolbar.lua`, and keep Framerate and Syntax there. The button calls the same pass. Verify `tests/cue_list_view_test.lua` requires the label `Land markers` inside the settings menu and requires the pass call, and that `lua tests/cue_list_view_test.lua` exits 0.
- [x] 3.2 Run `sh scripts/check.sh` and record the result, including a failure.
