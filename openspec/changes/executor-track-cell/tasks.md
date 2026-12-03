# Tasks

## 1. Track color and the cell text

- [ ] 1.1 Store the item track's color on the cue row, and add a pure label and fill choice in `src/cue_list.lua`. The label is `Main/Drums` on a child track and `Main` on the executor track. The fill is both halves, the executor color, the track color, or none. Verify with cases in `tests/cue_list_view_test.lua` and `sh scripts/check.sh`.

## 2. The Executor cell

- [ ] 2.1 Draw the Executor cell from that label and fill: left half executor color, right half track color, one color across the cell when only one is set, and no fill when neither is set. Clicking still sets the executor color. Do not add a Track column, and do not change the side-by-side or tab heading. Verify the script contains the slash label and `track_color`, `tests/cue_list_view_test.lua` passes, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive `cue-list-columns` before this change.
- Replace that change's sentence that the Executor column is filled entirely with the folder color, then archive this change.
