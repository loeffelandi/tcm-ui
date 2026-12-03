# Tasks

## 1. Clash list

- [x] 1.1 Add `time_clashes` to `src/cue_list.lua` and return it from the module. Group by executor folder plus the signed frame index `clock_text` already uses, skip a nil or empty folder, keep one entry per group with the executor, the smallest stored time, and that frame's clock, and sort by time then executor name. Verify the spec scenarios for a shared frame at 25 fps, the next frame, another executor, an empty executor, child tracks, three cues as one entry, and Main before Wash at the same clock in `tests/cue_list_view_test.lua`, and `sh scripts/check.sh` exits 0.

## 2. Toolbar

- [x] 2.1 In `right_tools` in `scripts/tcm-cues.lua`, when `time_clashes` of `host.list_cue_rows()` and `host.frame_rate()` is not empty, draw a `warn` icon button labeled `Time clash` immediately before Help, open popup `time-clash`, and on each entry call `host.jump_to` with that entry's stored time. Widen `place_at_right` by one icon only while the list is not empty. Do not add a `toolbar_split`, and do not change the duplicate-number warning. Verify `tests/cue_list_view_test.lua` requires the button, the popup, `host.jump_to`, and `view.time_clashes` in `right_tools`, still finds exactly two `toolbar_split` calls in the loop, and `sh scripts/check.sh` exits 0.
