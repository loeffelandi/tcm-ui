# Tasks

## 1. Preconditions and decision

- [x] 1.1 Confirm that `repo-hygiene` provides the fake-REAPER harness and the parse pass, and that `cue-list-frame-budget` has landed. Run `sh scripts/check.sh` and record the result. If either change is not in, stop and say which one is missing. `tests/fake_reaper.lua` and the parse pass in `scripts/check.sh` are present. `cue_list.frame_index` is present. `sh scripts/check.sh` exited 0.
- [ ] 1.2 Confirm that `cue-window-reliability` and `cue-marker-consistency` have landed: the undo helper, the edit-session flush, the marker link state, and the batch length fix. Run `sh scripts/check.sh` and record the result. If either change is missing, stop and say which one.
- [ ] 1.3 Create an ADR with `adr new` that records the composition-root rule, the stateless-domain rule, and the one-cache-owner rule. Name the rejected alternatives (event bus, per-module caches, one module per host method) and the cost (more files, explicit parameters). State the detection: no `require("reaper_host")` in `src/cue_window/*`, no module-level mutable tables, fake tests for the host. Keep status Proposed until the change is accepted.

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

- [ ] 6.1 Add `src/cue_window/state.lua` with the selection, anchor, search, filters, layout, live, jump, delta mode, tab, scroll mark, menu state, notice, and the pure helpers `selection_count`, `target_ids`, and `apply_patch`. Keep the edit buffers and edit sessions out of this module; they belong to editing. Add tests for the pure helpers. Make the entry script use the state object. Run `sh scripts/check.sh` and click through the list.
- [ ] 6.2 Add `src/cue_window/theme.lua` with theme reading and pushing, icon painting, icon buttons, colour packing, and the tab colours. The entry script calls `theme.push(ui)` and `theme.pop(ui)`. Verify all toolbar icons, the highlight colours, and a theme switch in REAPER.

## 7. Window: input

- [ ] 7.1 Move `keyboard_scope`, `main_shortcut_keys`, `shortcut_modifiers`, `forward_main_shortcuts`, `click_gesture`, `plain_click`, and `enter_pressed` into `src/cue_window/input.lua`. The entry script calls `input.scope(ui, ...)`; editing and the table call `input.enter(ui)` and `input.click(ui)`. Verify REAPER shortcuts, text-field focus, Command-Backspace, and Enter in a cell in REAPER.

## 8. Window: editing

- [ ] 8.1 Move `buffers`, `opened_with`, `active`, `edit_field`, `edit_session`, `field_apply`, `TIME_FORM`, `DELTA_FORM`, `cell`, `field_cell`, `take_number`, `flush_one`, `flush_bound`, `settle_edits`, `watch`, `show_text`, `draw_highlight`, and the per-field apply callbacks into `src/cue_window/editing.lua`. Keep `notice` and `edits_allowed` in the state. Verify in REAPER: click A→B, type and switch layout, tab, search, filter, and live, type and close the window, enter `99:99` in Time, and leave an unchanged field. Run `sh scripts/check.sh`.

## 9. Window: toolbar

- [ ] 9.1 Move the search field, filter menu, layout buttons, live and jump buttons, help, settings, frame-rate control, syntax control, and `right_tools` into `src/cue_window/toolbar.lua` as `draw(ui)`. The entry script calls it once per frame. Verify every control and its tooltip in REAPER.

## 10. Window: table

- [ ] 10.1 Move `draw_rows`, `with_marked`, `insert_ordered`, `next_cell`, the table and jump flag helpers, the executor cell, and the delta/time/fade drawing into `src/cue_window/table.lua` as `draw(ui, rows, all_rows, show_executor, position, marked, do_scroll, table_id)`. The cell, edit, and highlight helpers stay in `editing.lua`. The entry script keeps the layout dispatch. Verify list, side-by-side, and tab layouts, sticky headers, column resize, row selection, and live follow in REAPER.
- [ ] 10.2 Remove the file-scope `active_rows` and use `ui.state.active_rows`. Grep `scripts/tcm-cues.lua` for the moved helpers; no duplicate may remain. Run `sh scripts/check.sh`.

## 11. Window: menus and the entry script

- [ ] 11.1 Move the row menu, colour picker, rename and number dialogs, confirm delete, delete chord, target rows, and the colour undo block into `src/cue_window/menus.lua`. The entry script calls `menus.row(ui, list_rows)` and the delete chord. Verify add above/below, delete with confirmation, rename, number, colour, and the keyboard chord in REAPER.
- [ ] 11.2 Reduce `scripts/tcm-cues.lua` to the composition root: bootstrap, requires, `ui` and state creation, `loop`, layout dispatch, popup hand-off, and error handling. The file MUST be under 350 lines and MUST contain no drawing code. Run `sh scripts/check.sh`.
- [ ] 11.3 Run the manual smoke list below on the Mr24 project and one generated 1000-cue project. Record each result in the change.

## 12. Verify and clean up

- [ ] 12.1 Run `sh scripts/check.sh`. Confirm line counts: entry under 350, host façade under 500, each host domain under 400, each window module under 500. Record the numbers.
- [ ] 12.2 Grep the tree: no `require("reaper_host")` in `src/cue_window/*`, no module-level mutable table in the new modules, no duplicate helper left in the entry script. This is the ADR's detection rule.
- [ ] 12.3 Confirm no requirement in `openspec/specs/` changed and no rendered label, undo name, draw order, or write order changed. This change declares `skip_specs: true`.

## Manual smoke list

- Open the window; switch list, side-by-side, and tabs.
- Search, executor filter, track filter.
- Edit cue number, name, command, fade, delay, time, and delta.
- Type in a field, then switch layout, tab, search, filter, and live; the value is written.
- Enter `99:99` in Time; the field stays open with the message.
- Forward a REAPER shortcut while the window is focused; a text field keeps its keys.
- Add above and below; delete one and a selection; rename; renumber.
- Set a cue colour and an executor colour; open the colour menu and close it.
- Live mode: marked cue, countdown, fade bar, scroll into view.
- Collapse and expand the window; force one frame error.
- Undo and redo after each write path.
- Switch to a second project tab and back.
- Run the arrange helper: follow a marker, an item, and a fade handle.
- Switch the REAPER theme while the window is open.
