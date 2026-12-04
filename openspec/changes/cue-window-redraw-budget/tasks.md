# Tasks

## 1. Measure the frame

- [x] 1.1 Add five `reaper.time_precise` sample points to the loop: after `host.list_cue_rows`, after `view.visible` and `view.frame_index`, after `view.time_clashes`, after the table draw, and at the end of the loop. Keep 300 samples per layout in a ring buffer and dump p50 and p95 to `tcm-cues-profile.txt` on a key. Verify the dump appears in REAPER with the five segment times. F12 wrote the five segments for `liste`, `neben`, and `tabs` to `tcm-cues-profile.txt`.
- [ ] 1.2 Record the baseline for all three layouts, then for 2000 cues, for 160 executors, and with a search filter active, and paste the numbers into this change. Run the same probe on the operator's real show and record which segment dominates. Verify the recorded numbers match the dump. Open show, 2026-12-04, F12 dump. `draw` dominates every layout. Cue count, executor count, the 2000-cue run, the 160-executor run, and a search filter are not in this dump.

| layout | segment | p50 ms | p95 ms |
| --- | --- | --- | --- |
| liste | index | 0.030 | 0.045 |
| liste | clashes | 0.002 | 0.004 |
| liste | draw | 2.364 | 4.776 |
| liste | tail | 0.107 | 0.220 |
| liste | total | 2.547 | 5.020 |
| neben | index | 0.017 | 0.054 |
| neben | clashes | 0.002 | 0.004 |
| neben | draw | 0.981 | 4.223 |
| neben | tail | 0.043 | 0.121 |
| neben | total | 1.051 | 4.308 |
| tabs | index | 0.030 | 0.058 |
| tabs | clashes | 0.002 | 0.004 |
| tabs | draw | 2.086 | 3.237 |
| tabs | tail | 0.103 | 0.179 |
| tabs | total | 2.182 | 3.417 |

## 2. Stop rebuilding the model every frame

- [x] 2.1 Build the frame index from `capture().ordered` without copying or sorting, and cache it under the project state count and the frame rate. Verify `tests/cue_list_view_test.lua` keeps the `at`, `by_folder`, `duplicates`, and `colors` results and that a spy on `table.sort` records no call on an unchanged frame.
- [x] 2.2 Cache `time_clashes` under the project state count, the frame rate, and the live flag, and have the toolbar read the cache. Verify the test adds a cue, sees the cache invalidated, and sees the same indicator when nothing changed.
- [x] 2.3 Drop the second full index built for a filtered or live-marked list and build it from the filtered list instead. Verify a test with a search filter produces `by_folder` from the filtered rows only.

## 3. Stop allocating per visible row

- [x] 3.1 Create the four `field_apply` closures only for the row whose field is open. Verify the test edits a cue number, a name, a fade, and a delay, and that a frame with no open field reports four fewer closures through the instrumented counter.
- [x] 3.2 Compute `target_ids` once per frame, cache `duplicate_times` per marker id, and build token and display-id strings from a per-row prefix. Verify the multi-edit test still applies a value to every selected row and the repeated-number warning still appears.
- [x] 3.3 Cache the formatted timecode, delta, fade, and delay strings per marker id and drop the cache on a project state or frame-rate change. Verify a test formats a row once across two frames and again after a write.

## 4. Stop drawing when nothing changed

- [x] 4.1 Gate the frame on input, project state count, playhead, window size, and an open popup or text field. Read the playhead and `last_played` only while playing or while live mode is on. Verify `tests/redraw_gate_test.lua` draws nothing while everything is unchanged and one frame as soon as any condition moves.
- [x] 4.2 Keep the gate fully open while a fade bar is inside its fade window, and open it ten to twelve times per second while playing without an active fade. Verify the test counts every deferred frame during a simulated fade and at most twelve per second otherwise.
- [ ] 4.3 Smoke-test in REAPER: hover wakes the window, an externally created cue appears, a fade bar does not step, and collapsing then expanding the window draws the list again. Verify by observation and record the result.
- [x] 4.4 Keep submitting `Begin` after the dock latch. Skipping it once the window is docked hides the docker tab on idle frames and the window flickers. The skip path applies only while `dock_latched` is false. Verify `tests/redraw_gate_test.lua` rejects a skip that runs after the latch. Observed 2026-12-04: restoring the skip after the latch brought the flicker back; the latch bypass stays.

## 5. Keep side by side

- [x] 5.1 Draw every executor in `neben` at an equal share of the row width. Do not add a horizontal scrollbar. Verify the layout loop divides the content width by the executor count and calls `BeginChild` once per executor.
- [ ] 5.2 Keep the existing behaviour in that layout: tab selection, live follow scrolling a cue into view, and the per-executor heading. Verify `tests/cue_list_view_test.lua` and the smoke test from 4.3.
- [x] 5.3 Build the `marker_id -> row index` map per drawn table and use it in `include_row`. Verify a test includes the scroll target and the open command menu without iterating the row list.

## 6. Prove the budget

- [ ] 6.1 Re-run the profile from 1.2. Verify p50 is at most 5 ms and p95 at most 10 ms in all three layouts, that 2000 cues raise p50 by no more than 20 %, and that a frame with a search filter stays inside the budget. If a segment remains over budget, record it and stop instead of lowering the redraw rate or hiding side-by-side columns.
- [x] 6.2 Run `sh scripts/check.sh` and record the result. `sh scripts/check.sh` exited 0.

## 7. Batch bulk writes

- [ ] 7.1 Wrap the bulk write paths (landing, planned item lengths, executor color) in a `PreventUIRefresh` bracket with one arrange update at the end, so one gesture repaints the arrange once instead of once per item or marker. Verify with the fake that the bracket surrounds the whole batch and that a partial failure still closes it.

## Workflow follow-up

- Archive the change after the review requirements are satisfied.
- If 6.1 cannot reach the budget with these levers, open a follow-up with the measured segment and the two options: a visible rate cut, or moving the draw path to the native seam named in ADR 0010.
