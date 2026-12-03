# Tasks

## 1. Checks catch every file

- [x] 1.1 Add a parse pass to `scripts/check.sh` over `src/*.lua`, `scripts/*.lua`, `tests/*.lua`, and `tests/fixtures/*.lua` with `loadfile`. Watch it fail on a deliberate syntax error and pass on the tree.
- [x] 1.2 Replace the hand test list with `tests/*_test.lua` discovery, print each file before it runs, and export `LUA_PATH="tests/?.lua;src/?.lua;;"`. Make `check.sh` respect a `LUA` environment override. Run `sh scripts/check.sh`.
- [x] 1.3 Add `shellcheck scripts/*.sh` to `check.sh` when the command exists. Run it locally and fix what it reports.
- [x] 1.4 Change `.github/workflows/check.yml` to run on every push and pull request and add `workflow_dispatch`. Set `LUA=lua5.4` for the job. Confirm the workflow matches the local check.

## 2. A harness and a fake host

- [x] 2.1 Add `tests/harness.lua` with `eq`, `fail`, and `ok`, and use it in every `*_test.lua`. Make each test print `ok <file>`. Run `sh scripts/check.sh`.
- [x] 2.2 Add `tests/fake_reaper.lua` with in-memory tracks, items, markers, ext state, and undo-block recording for the calls the host uses. Add `tests/cue_host_test.lua` covering marker add failure, a missing marker, a duplicate marker id, and `add_cue_item` inside a batch. Run `sh scripts/check.sh`.
- [x] 2.3 Move `src/mr24_fixture.lua` to `tests/fixtures/mr24.lua`, update the four consumers, and keep the 40-marker test. Run `sh scripts/check.sh`.

## 3. Behaviour tests instead of source text

- [x] 3.1 Convert the `find` assertions in `tests/cue_list_view_test.lua` and `tests/executor_timeline_test.lua` that test pure decisions into return-value tests. Keep one wiring assertion per host call path. Run `sh scripts/check.sh`.
- [x] 3.2 Update `tests/executor_smoke.lua` and `tests/marker_landing_smoke.lua` to relative paths and English assertions. Delete the six smoke tests whose assertions no longer match the UI. Add a smoke-test note to `README.md`.

## 4. Remove dead code and duplication

- [x] 4.1 Delete `src/marker_tracks.lua`, `src/timecode.lua`, their tests, and `archive/waveform-window/`. Remove them from `check.sh` if the discovery change has not already done so. Run `sh scripts/check.sh`.
- [x] 4.2 Remove the unused exports (`sync_executors`, `add_executor_folder`, `track_row`, `select_all`, `deselect_all`, `header_state`, `header_toggle`) after a full-tree grep. Remove the unused `label` in `marker_landing.plan`, the unused parameters of `cue_list.time_text`, and the `has_cues` branch in `assign_tracks` that no production caller sets. Run `sh scripts/check.sh`.
- [x] 4.3 Add `scripts/bootstrap.lua` that finds the repo root and sets `package.path`, and load it from the five entry scripts with `dofile` relative to the running script. Verify each action still starts in REAPER.
- [x] 4.4 Move `edit_color` and `native_from_imgui` into `src/cue_color.lua` and use them from `tcm-cues.lua` and `tcm-track-color.lua`. Add or extend `tests/cue_color_test.lua`. Run `sh scripts/check.sh`.

## 5. Commit hygiene

- [x] 5.1 Stage `icons/` and `scripts/tcm-executor-mode.lua` with the executor-display change, and `src/theme_buttons.lua` plus `tests/theme_buttons_test.lua` with the theme-buttons change. Keep the OpenSpec archive move in its own commit. Do not stage the whole tree at once.

## 6. Decision record

- [x] 6.1 Create an ADR with `adr new` that records the tooling rule: every Lua file is parsed before tests, tests are discovered by suffix, and `luacheck` stays optional. Name the rejected alternative (lint-first with a new mandatory dependency) and the cost. Keep status Proposed until the change is accepted.

## 7. Verify

- [x] 7.1 Run `sh scripts/check.sh` and the updated manual smoke tests in REAPER. Record both results. This change declares `skip_specs: true`; no main spec changes are expected. `sh scripts/check.sh` exited 0. On a copy of `docs/Mr 24h/Mr24.RPP`, `tests/marker_landing_smoke.lua` and `tests/executor_smoke.lua` both ended in `ok`. The original project was not saved.
