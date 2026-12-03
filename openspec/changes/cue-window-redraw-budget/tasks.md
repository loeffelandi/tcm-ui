# Tasks

## 1. Measure the frame

- [ ] 1.1 Add five `reaper.time_precise` sample points to the loop: after `host.list_cue_rows`, after `view.visible` and `view.frame_index`, after `view.time_clashes`, after the table draw, and at the end of the loop. Keep 300 samples per layout in a ring buffer and dump p50 and p95 to `tcm-cues-err.txt` on a key. Verify the dump appears in REAPER with the five segment times.
- [ ] 1.2 Record the baseline for all three layouts, then for 2000 cues, for 160 executors, and with a search filter active, and paste the numbers into this change. Run the same probe on the operator's real show and record which segment dominates. Verify the recorded numbers match the dump.

## 2. Stop rebuilding the model every frame

- [ ] 2.1 Build the frame index from `capture().ordered` without copying or sorting, and cache it under the project state count and the frame rate. Verify `tests/cue_list_view_test.lua` keeps the `at`, `by_folder`, `duplicates`, and `colors` results and that a spy on `table.sort` records no call on an unchanged frame.
- [ ] 2.2 Cache `time_clashes` under the project state count, the frame rate, and the live flag, and have the toolbar read the cache. Verify the test adds a cue, sees the cache invalidated, and sees the same indicator when nothing changed.
- [ ] 2.3 Drop the second full index built for a filtered or live-marked list and build it from the filtered list instead. Verify a test with a search filter produces `by_folder` from the filtered rows only.

## 3. Stop allocating per visible row

- [ ] 3.1 Create the four `field_apply` closures only for the row whose field is open. Verify the test edits a cue number, a name, a fade, and a delay, and that a frame with no open field reports four fewer closures through the instrumented counter.
- [ ] 3.2 Compute `target_ids` once per frame, cache `duplicate_times` per marker id, and build token and display-id strings from a per-row prefix. Verify the multi-edit test still applies a value to every selected row and the repeated-number warning still appears.
- [ ] 3.3 Cache the formatted timecode, delta, fade, and delay strings per marker id and drop the cache on a project state or frame-rate change. Verify a test formats a row once across two frames and again after a write.

## 4. Stop drawing when nothing changed

- [ ] 4.1 Gate the frame on input, project state count, playhead, window size, and an open popup or text field. Read the playhead and `last_played` only while playing or while live mode is on. Verify `tests/redraw_gate_test.lua` draws nothing while everything is unchanged and one frame as soon as any condition moves.
- [ ] 4.2 Keep the gate fully open while a fade bar is inside its fade window, and open it ten to twelve times per second while playing without an active fade. Verify the test counts every deferred frame during a simulated fade and at most twelve per second otherwise.
- [ ] 4.3 Smoke-test in REAPER: hover wakes the window, an externally created cue appears, a fade bar does not step, and collapsing then expanding the window draws the list again. Verify by observation and record the result.

## 5. Draw only visible columns

- [ ] 5.1 Put the `neben` layout in a horizontal scroll container and compute the drawn column range from scroll offset, content width, and a minimum column width, with one margin column on each side. Verify a test with 40 executors and a 1200-pixel width sees only the columns in range plus the two margins.
- [ ] 5.2 Keep the existing behaviour in that layout: tab selection, live follow scrolling a cue into view, and the per-executor heading. Verify `tests/cue_list_view_test.lua` and the smoke test from 4.3.
- [ ] 5.3 Build the `marker_id -> row index` map per drawn table and use it in `include_row`. Verify a test includes the scroll target and the open command menu without iterating the row list.

## 6. Prove the budget

- [ ] 6.1 Re-run the profile from 1.2. Verify p50 is at most 5 ms and p95 at most 10 ms in all three layouts, that 2000 cues and 160 executors each raise p50 by no more than 20 %, and that a frame with a search filter stays inside the budget. If a segment remains over budget, record it and stop instead of lowering the redraw rate.
- [ ] 6.2 Run `sh scripts/check.sh` and record the result.

## Workflow follow-up

- Archive the change after the review requirements are satisfied.
- If 6.1 cannot reach the budget with these levers, open a follow-up with the measured segment and the two options: a visible rate cut, or moving the draw path to the native seam named in ADR 0010.
