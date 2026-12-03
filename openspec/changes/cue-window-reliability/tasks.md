# Tasks

## 1. The frame always closes

- [x] 1.1 In `scripts/tcm-cues.lua`, call `ImGui_End` for every `ImGui_Begin` that returned, outside the `if visible` branch. Keep `window_open` as the marker for the error path. Verify in REAPER: collapse the cue window, expand it, and confirm the list still draws with the current cues and the console stays clean.
- [x] 1.2 Rework `guarded`: close the frame, write `tcm-cues-err.txt`, keep the message in `last_error`, and re-defer with a streak counter. Reset the streak on a good frame. At three consecutive errors stop and show one message box. Show `last_error` in a status line while the loop runs. Verify in REAPER: force one error (temporary `error("probe")`), confirm the list returns; force three, confirm one message and a stopped loop.

## 2. One undo helper

- [x] 2.1 Add `src/undo.lua` with `run(api, label, fn)` that begins the block, calls `pcall(fn)`, ends the block on every path, and returns `ok, result`. Add `tests/undo_test.lua` with a fake API: begin and end pair up, the label is forwarded, a failing `fn` still ends the block and the error is returned. Run `lua tests/undo_test.lua` and `sh scripts/check.sh`.
- [x] 2.2 Replace `commit` in `scripts/tcm-cues.lua` and the open-coded blocks in `tcm-new-cue.lua`, `tcm-track-color.lua`, `tcm-executor-mode.lua`, and `tcm-arrange.lua` with the helper. Skip the block when the action reports no change. Rename the remaining German undo labels to English (`TCM Event anlegen`, `TCM Modus`, `TCM Marker zeigen`). Verify `tests/undo_test.lua` covers the helper and `sh scripts/check.sh` passes.

## 3. Only real edits become steps

- [x] 3.1 Add a pure `cue_list.edit_changed(original, text)` returning true only when the text differs, and use it in `cell` on deactivation. Store the value the cell opened with. Extend `tests/cue_list_view_test.lua` with identical, empty, and whitespace cases; run `sh scripts/check.sh`.
- [ ] 3.2 In `src/reaper_host.lua` `follow_cue_items`, start one undo block on the first fade text change of a drag and end it on the next quiet frame or after 500 ms (`reaper.time_precise` when present, a frame counter otherwise). Keep marker and item writes inside that block. Add a fake-API test for the open/close state machine if it is a separate helper; verify in REAPER by dragging a fade handle once and checking for one undo step.
- [ ] 3.3 End an open colour undo block (`begin_color_undo`) when the window closes or a frame error occurs, so a picker drag cannot leave a block open. Verify by opening a colour menu, changing a colour, and closing the window or forcing an error.
- [x] 3.4 Add `src/edit_session.lua` with a session table: `open(token, original, apply)`, `changed(token, text)`, `take(token)` returning the original and the apply callback, and `clear(token)`. Add `tests/edit_session_test.lua` with a fake apply: a changed text is taken once, an unchanged text is not, and a failed apply keeps the session. Run the new test and `sh scripts/check.sh`.
- [ ] 3.5 Replace `settle_edits` with a flush-then-focus path: flush the old session through its `apply`, then focus the newly opened token. Remove the `still` gate and delete `clear_edits`. Flush before a view change keyed on layout, tab, search, filter, and live, and before the window closes. Verify in REAPER: type in one field and click another; type and switch layout, tab, search, filter, and live; type and close the window. No value may disappear.
- [ ] 3.6 Keep an unparseable time: when `parse_clock` or `time_from_delta` rejects the text, keep the Time or Delta field open with the typed text and show an English notice that names the accepted form. The cue must not move. Verify with `99:99`, then with a valid time after the rejection. Confirm the numeric fields still refuse letters at input as the main spec requires. Run `sh scripts/check.sh`.

## 4. One project per window

- [ ] 4.1 Record the handle of project 0 with `reaper.EnumProjects(0, "")` when the cue window starts. Compare it each frame with the active project. While another tab is active, disable cell edits, row menus, delete, and shortcut forwarding, and show a notice that the window edits project 0. Add a host-level bound-project check so no write path bypasses the gate. Verify in REAPER: open two tabs, switch away, confirm edits are refused and the notice names the project; switch back and confirm editing returns.

## 5. Decision record

- [x] 5.1 Create an ADR with `adr new` that records the bound-window rule and rejects following the active tab. Link it to ADR 0002 with `adr link`. Keep status Proposed until the change is accepted.

## Workflow follow-up

- The main `cue-editor` spec is updated by `openspec archive` after verification; do not edit `openspec/specs/` by hand.
