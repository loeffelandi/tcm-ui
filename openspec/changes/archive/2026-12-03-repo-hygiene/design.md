# Design

## Context

`scripts/check.sh` lists 15 test files by hand and runs them with the first `lua` on the path. It never loads `scripts/*.lua`. CI calls the same script and adds `shellcheck` only there. Eight `*_smoke.lua` files need a live REAPER, hard-code an absolute checkout path, and several assert labels that were removed when the cue list became English. Two modules and the retired `archive/waveform-window` have no production consumer. The bootstrap that finds `src/` is copied into five entry scripts. Three colour-packing helpers overlap.

## Goals / Non-Goals

**Goals:**

- A syntax error anywhere in `src/`, `scripts/`, or `tests/` fails the local check before REAPER sees it.
- Adding a test file is enough to run it.
- Local and CI run the same Lua and the same shell checks.
- Host-level behaviour can be tested without REAPER.
- Dead code and duplicate bootstrap logic leave the tree.

**Non-Goals:**

- A full ImGui test harness.
- Running smoke tests automatically in CI. They need a REAPER install and a project.
- Changing product behaviour. This change declares `skip_specs: true`.
- Reformatting files that are not part of the cleanup.

## Decisions

**1. Parse pass before tests.**
`check.sh` loops over `src/*.lua scripts/*.lua tests/*.lua tests/fixtures/*.lua` and runs `"$LUA" -e 'assert(loadfile(arg[1]))' "$f"`. A failure prints the file and exits non-zero. `luac -p` is not required; `lua` is already the dependency. Globs keep it POSIX and sorted.
Alternative rejected: `luacheck`. It catches more, but it is a new dependency and its style rules would bury the real findings. It can be added later behind `command -v`.

**2. Test discovery by glob.**
`for f in tests/*_test.lua` replaces the hand list. Each test prints its own name and `ok` when it passes; `check.sh` prints the file name before running it. Smoke tests keep the `_smoke` suffix so they stay out.
Alternative rejected: an allowlist with a "new file" warning. It still needs maintenance and still misses a file.

**3. `LUA_PATH` points at `tests` and `src`.**
`check.sh` exports `LUA_PATH="tests/?.lua;src/?.lua;;"`. Tests `require("harness")` and `require("fixtures.mr24")` instead of each computing a root. The five `root_dir` copies in entry scripts collapse into `scripts/bootstrap.lua`, loaded with `dofile` relative to the running script.
Alternative rejected: keeping per-test root discovery. It is the same code five to fourteen times and it is what made the smoke tests absolute-path bound.

**4. A fake REAPER table for host tests.**
`tests/fake_reaper.lua` returns a table with in-memory tracks, items, markers, ext state, undo-block recording, and the subset of `reaper.*` the host calls. Tests set `_G.reaper` before requiring `reaper_host`. Start with the paths the reliability and consistency changes need (marker add/update, item field read/write, delete), then grow.
Alternative rejected: testing the host only through smoke tests. That is why the batch-length bug passed the suite.

**5. Behaviour tests over source text.**
Where a decision is pure, move it into `src/cue_list.lua` or `src/cue_editor.lua` and assert the return value. Keep one wiring assertion per call path (the script calls the host function). The 62 `find` calls in `cue_list_view_test.lua` and the 28 in `executor_timeline_test.lua` are reduced to the wiring set.
Alternative rejected: deleting the source-text tests outright. A few of them are the only guard that a toolbar control is wired.

**6. Smoke tests: keep two, remove the stale rest.**
Keep `tests/executor_smoke.lua` and `tests/marker_landing_smoke.lua` after making their paths relative and their assertions English. Delete the six that assert removed labels or a UI that no longer exists. Document the two in `README.md` as manual REAPER checks with the fixture project.
Alternative rejected: a `scripts/smoke.sh` that launches REAPER. There is no supported headless path, and a script that pretends to run them is worse than a documented manual check.

**7. Remove dead code and duplication.**
Delete `src/marker_tracks.lua`, `src/timecode.lua`, their tests, and `archive/waveform-window/` (it requires the deleted modules). Remove host and view exports that no production file calls after a fresh grep: `sync_executors`, `add_executor_folder`, `track_row`, `select_all`, `deselect_all`, `header_state`, `header_toggle`, and the unused `label` in `marker_landing.plan`. Move `src/mr24_fixture.lua` to `tests/fixtures/mr24.lua`. Move the colour packing from `scripts/tcm-cues.lua` and `scripts/tcm-track-color.lua` into `src/cue_color.lua`.
Alternative rejected: keeping the modules "for later". Git history keeps them; the tree should show what runs.

**8. Stage assets with their change.**
`icons/` and `scripts/tcm-executor-mode.lua` belong to the executor-display change; `src/theme_buttons.lua` and `tests/theme_buttons_test.lua` belong to the theme-buttons change. Stage them with those changes, not with the archive move. This is a commit-order task, not a code task.

## Risks / Trade-offs

- Deleting smoke tests lowers REAPER-level coverage → the fake host covers the write paths; the two kept smoke tests cover landing and executor flow.
- The fake REAPER table can drift from the real API → keep it minimal and cover each new method with a test that uses it for a real branch.
- Removing unused exports can break a script outside this repo → grep the whole tree, including `archive/` and `tests/`, before deleting.
- CI on every branch increases runs → the suite is under a second; the cost is negligible.

## Migration Plan

No data migration. The cleanup is a revert away. Sequence the commit after the open changes that also edit `check.sh` (`program-stems`, `beat-grid`) to avoid conflicts.

## Open Questions

None.
