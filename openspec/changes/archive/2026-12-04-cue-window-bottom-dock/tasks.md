# Tasks

## 1. Bottom docker

- [x] 1.1 Add `bottom_dock_id` to `src/cue_window/state.lua`. It takes a position query and returns the bitwise complement of the lowest index in `0..15` whose result is exactly `0`. A missing query, a non-function, or no `0` returns `-1`. Any other number, including a negative unknown, is skipped. In `tests/cue_window_state_test.lua`, assert index `2` returning `0` yields the complement of `2`, no `0` and a missing query yield `-1`, and a negative position is skipped when another index is `0`. Assert the module still does not reference REAPER. Verify with `lua tests/cue_window_state_test.lua`.

## 2. Open and focus

- [x] 2.1 In `scripts/tcm-cues.lua`, on the first drawn frame pass `bottom_dock_id(reaper.DockGetPosition)` to `SetNextWindowDockID` with `Cond_Always`, then set `dock_latched` so later frames of that open do not dock again. Do not set a position or size. Before the first `Begin`, request focus once when `SetNextWindowFocus` exists, and set the flag on that same path when the call is missing. Do not request focus again later in the loop. Assert in `tests/cue_list_view_test.lua` that the dock call uses `Cond_Always` and `dock_latched`, that the script does not use the first-use condition, the once condition, or `SetNextWindowPos`, and that the focus request sits before `Begin` behind a flag set on that path. Verify with `lua tests/cue_list_view_test.lua` and `sh scripts/check.sh`.

## 3. Saved placement

- [x] 3.1 Remove the saved `[Window][TCM Cues]` block from the local ReaImGui settings for this context, and leave every other block. Verify that block is gone and a following window block is still present.

## Workflow follow-up

- Archive the change after review with `openspec archive`.
