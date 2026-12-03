# Tasks

## 1. Preconditions and decision

- [ ] 1.1 Confirm that `repo-hygiene` provides the fake-REAPER harness and the parse pass, and that `cue-list-frame-budget` has landed. Run `sh scripts/check.sh` and record the result. If either change is not in, stop and say which one is missing.
- [ ] 1.2 Create an ADR with `adr new` that records the composition-root rule, the stateless-domain rule, and the one-cache-owner rule. Name the rejected alternatives (event bus, per-module caches, one module per host method) and the cost (more files, explicit parameters). State the detection: no `require("reaper_host")` in `src/cue_window/*`, no module-level mutable tables, fake tests for the host. Keep status Proposed until the change is accepted.

## 2. Host: fields and colours

- [ ] 2.1 Add `src/cue_fields.lua` with `encode`, `classify`, `read`, `write`, and `migrate` for the item extended state and notes. Add `tests/cue_fields_test.lua` for round-trip, legacy notes, unknown lines, values with `=`, and newline sanitising. Make `src/reaper_host.lua` delegate. Run `sh scripts/check.sh` and edit one cue in REAPER.
- [ ] 2.2 Move the host colour helpers (`native_color`, `custom_color`, `store_color`) into `src/cue_color.lua` and extend `tests/cue_color_test.lua`. This must not duplicate the colour move in `repo-hygiene`; if that change already moved the UI helpers, only the host helpers remain. Run `sh scripts/check.sh` and set one executor and one cue colour.

## 3. Host: project scan

- [ ] 3.1 Add `src/project_scan.lua` with `assign_tracks`, `read_markers`, `scan`, the program item, and the item-key map. Add fake-REAPER tests for the Mr24 shape, a folder with sub-tracks, a plain track with cues, and an empty project. Make the host `capture` call the scan while the host still owns the snapshot and the batch. Run `sh scripts/check.sh` and open the Mr24 project.
- [ ] 3.2 Verify that `capture` still rescans only when the project state changes and that `begin_batch`/`end_batch` keep one snapshot. Add a fake test for the batch path. Run `sh scripts/check.sh`.

## 4. Host: follow and hover

- [ ] 4.1 Add `src/arrange_follow.lua` with pure plans for marker positions, item length and fade steps, and the hover text. Move the decision out of `follow_marker_positions`, `follow_cue_items`, and `show_cue_hover`; the host applies the plan. Add tests for a moved marker, a moved item, a fade-handle drag, and a hover text. Run `sh scripts/check.sh`.
- [ ] 4.2 Verify in REAPER that a fade drag still produces one undo step and that the arrange loop follows marker and item moves. This must keep the behaviour from `cue-window-reliability`.

## 5. Host: executor tracks and the façade

- [ ] 5.1 Add `src/executor_tracks.lua` with folder creation, mode read and write, mode icons, executor and child colours, and track context. Add fake tests for a new folder, a mode toggle, and a selected child. Make the host delegate. Run `sh scripts/check.sh`.
- [ ] 5.2 Shrink `src/reaper_host.lua` to the façade: `new`, snapshot, batch, invalidate, remember, and the public methods. The file MUST be under 500 lines and MUST keep every public method that a script or test calls. Run a full-tree grep for the host methods and `sh scripts/check.sh`.

## 6. Window: state and theme

- [ ] 6.1 Add `src/cue_window/state.lua` with the selection, anchor, edit buffers, active cells, search, filters, layout, live, jump, delta mode, tab, scroll mark, menu state, and the pure helpers `selection_count`, `target_ids`, `apply_patch`, `clear_edits`, and `settle_edits`. Add tests for the pure helpers. Make the entry script use the state object. Run `sh scripts/check.sh` and click through the list.
- [ ] 6.2 Add `src/cue_window/theme.lua` with theme reading and pushing, icon painting, icon buttons, and colour packing. The entry script calls `theme.push(ui)` and `theme.pop(ui)`. Verify all toolbar icons, the highlight colours, and a theme switch in REAPER.

## 7. Window: toolbar

- [ ] 7.1 Move the search field, filter menu, layout buttons, live and jump buttons, help, settings, frame-rate control, syntax control, and `right_tools` into `src/cue_window/toolbar.lua` as `draw(ui)`. The entry script calls it once per frame. Verify every control and its tooltip in REAPER.

## 8. Window: table

- [ ] 8.1 Move `draw_rows`, the cell helpers, the executor cell, the delta/time/fade cells, and the highlight into `src/cue_window/table.lua` as `draw(ui, rows, all_rows, show_executor, position, marked, do_scroll, table_id)`. The entry script keeps the layout dispatch. Verify list, side-by-side, and tab layouts, sticky headers, column resize, row selection, and live follow in REAPER.
- [ ] 8.2 Remove the file-scope `active_rows` and use `ui.state.active_rows`. Grep `scripts/tcm-cues.lua` for the moved helpers; no duplicate may remain. Run `sh scripts/check.sh`.

## 9. Window: menus and the entry script

- [ ] 9.1 Move the row menu, colour picker, rename and number dialogs, confirm delete, delete chord, and target rows into `src/cue_window/menus.lua`. The entry script calls `menus.row(ui, list_rows)` and the delete chord. Verify add above/below, delete with confirmation, rename, number, colour, and the keyboard chord in REAPER.
- [ ] 9.2 Reduce `scripts/tcm-cues.lua` to the composition root: root discovery, requires, `ui` and state creation, `loop`, layout dispatch, popup hand-off, and error handling. The file MUST be under 350 lines and MUST contain no drawing code. Run `sh scripts/check.sh`.
- [ ] 9.3 Run the manual smoke list below on the Mr24 project and one generated 1000-cue project. Record each result in the change.

## 10. Verify and clean up

- [ ] 10.1 Run `sh scripts/check.sh`. Confirm line counts: entry under 350, host façade under 500, each new module under 400. Record the numbers.
- [ ] 10.2 Grep the tree: no `require("reaper_host")` in `src/cue_window/*`, no module-level mutable table in the new modules, no duplicate helper left in the entry script. This is the ADR's detection rule.
- [ ] 10.3 Confirm no requirement in `openspec/specs/` changed and no rendered label, undo name, draw order, or write order changed. This change declares `skip_specs: true`.

## Manual smoke list

- Open the window; switch list, side-by-side, and tabs.
- Search, executor filter, track filter.
- Edit cue number, name, command, fade, delay, time, and delta.
- Add above and below; delete one and a selection; rename; renumber.
- Set a cue colour and an executor colour; open the colour menu and close it.
- Live mode: marked cue, countdown, fade bar, scroll into view.
- Collapse and expand the window; force one frame error.
- Undo and redo after each write path.
- Switch to a second project tab and back.
- Run the arrange helper: follow a marker, an item, and a fade handle.
- Switch the REAPER theme while the window is open.
