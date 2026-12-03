# Tasks

## 1. Delta text

- [x] 1.1 Add `delta_text(cues, marker_id, position, live)` to `src/cue_list.lua`. When live mode is on and the cue time is after the play position, it returns the remaining time as `-%.1fs`, including the earliest cue. Otherwise it returns `gap_text`. A cue at the play position takes the gap. `time_text` always returns the cue time as `%.3f`. The module source does not contain `reaper`. Verify with `lua tests/cue_list_view_test.lua`, `lua tests/cue_list_delta_test.lua`, and `lua tests/live_fade_bar_test.lua` exiting 0. The cases are: `-2.2s` at 10.2 against position 8, `-4.0s` for a cue at 12 in the same list, the gap `3.000` for a cue at 5 when the preceding cue is at 2 and the position is 8, an empty Delta for that cue at 2, the gap when live mode is off, `-3.0s` for the earliest cue at 4 against position 1, an empty Delta once that cue is reached, Zeit `10.200` and `20.000` while live mode is on, and `time_from_delta` of `-2.2s` leaving the cue unmoved.

## 2. Cue list cell

- [x] 2.1 Pass `delta_text` into the existing Delta `cell` in `scripts/tcm-cues.lua`, using the full cue list, the play position, and live mode. Leave the committed value on `time_from_delta`. Zeit keeps `time_text`. Verify the script contains that `cell` call and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive the change after review.
