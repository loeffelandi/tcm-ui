# Tasks

## 1. One ordered list and one index

- [x] 1.1 Add `cue_list.frame_index(rows, fps)` returning the ordered rows, an id-to-position map, the duplicate map, the folder list, and rows per folder. Rewrite `delta_text`, `gap_text`, and `countdown_fill` to read the index instead of calling `by_time` per row. Add `tests/cue_list_frame_test.lua` with 1000 rows: neighbours at the first, middle, and last cue, duplicate lookup, and folder grouping. Run the new test and `sh scripts/check.sh`.
- [x] 1.2 Sort once in `capture` and store `snapshot.ordered`. Make `list_cue_rows` return it without sorting. Replace the sort in `with_marked` with an ordered insert. Verify `tests/cue_list_delta_test.lua` and `tests/live_fade_bar_test.lua` still pass, then run `sh scripts/check.sh`.

## 2. Draw only what is visible

- [x] 2.1 Drive the row loop in `scripts/tcm-cues.lua` with `ImGui_ListClipper_Begin`/`Step`/`End` when the API exists, and keep the current loop otherwise. Verify in REAPER with the Mr24 project and a generated 1000-cue project: scroll the list in list, side-by-side, and tab layouts; check sticky headers, column widths, the row menu, and the last row.
- [x] 2.2 Return the snapshot rows from `view.visible` when the query is empty and no filter is set. Build the folder list, rows per folder, and executor colour map once from the frame index. Verify search, executor filter, track filter, and the live insertion still behave; run `sh scripts/check.sh`.

## 3. Cache the frame constants

- [x] 3.1 Hoist `host.frame_rate()` out of the row loop. Cache the theme roles and the style list, refresh on a probe-key change or every two seconds, and push the cached list each frame. Memoise `imgui_color` by native value and clear it on a theme refresh. Verify a theme switch in REAPER updates the window and that the list colours stay correct.
- [x] 3.2 Store the track handle on each folder and child during the scan and compare the selected handle once per frame. Add `marker_by_id` and the program item to the snapshot and read the program end from it. Verify the executor filter and the last status cue length in the Mr24 project.

## 4. Batch the write paths

- [x] 4.1 Make `land_markers` two-phase: create every item, then one `capture` plus one `lengths_for`, then apply the lengths. Run `host.set_executor_color` inside one batch and resolve markers through `marker_by_id`. Verify landing the 40 Mr24 markers and dragging an executor colour in REAPER; check one undo step for the colour and correct lengths after landing.

## 5. Small per-row work

- [x] 5.1 Store `id_text` on each row at scan time. Call `BeginPopup` only for the open row. Cache the table and jump flag constants at module level, and keep shortcut forwarding behind the existing focus check so the key table is walked only while the window is focused. Verify the row menu, jump button, and popup behaviour in REAPER.

## 6. Decision record

- [x] 6.1 Create an ADR with `adr new` that records the rule that per-frame work grows with the visible rows, not with rows times all cues, and rejects the alternative of keeping the per-row scans and optimising later. Keep status Proposed until the change is accepted.

## 7. Measure and check

- [x] 7.1 Profile 300 frames in REAPER with 1000 cues and 40 executors in all three layouts using `reaper.time_precise`; record p50 and p95 and confirm no per-frame stall. Run `sh scripts/check.sh` and record the result. The main `cue-editor` spec is updated by `openspec archive` after verification. On a generated project with 1050 rows, list p50 5.031 ms / p95 12.751 ms, side by side p50 19.495 ms / p95 21.459 ms, tabs p50 5.137 ms / p95 9.641 ms. The slowest frame was 29.577 ms. `sh scripts/check.sh` exited 0.
