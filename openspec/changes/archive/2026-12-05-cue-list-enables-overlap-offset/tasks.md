# Tasks

## 1. Turn the offset on at cue list start

- [x] 1.1 Add `host.enable_overlap_offset()` to `src/cue_items.lua`. It resolves `Options: Offset overlapping media items vertically`, reads the toggle state, and runs the action only when the state is `0`. It must not turn the option off and must not change track height.
- [x] 1.2 Call `host.enable_overlap_offset()` once in `scripts/tcm-cues.lua` before the first deferred frame.
- [x] 1.3 Extend `tests/executor_timeline_test.lua` so it checks the cue list calls the new host method and that the method names the action and only fires when the toggle is off. Verify `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive this change after review. Do not archive it in the same step as the implementation.
