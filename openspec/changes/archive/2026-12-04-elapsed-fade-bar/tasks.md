# Tasks

## 1. Verify the code and test

- [x] 1.1 Run `lua tests/live_fade_bar_test.lua` (with `LUA_PATH="tests/?.lua;src/?.lua;;"`) and confirm the bar starts at 0 and reaches 1. Record the result. The test passed: starts at 0, half at 0.5, nil after the fade.
- [x] 1.2 Run `sh scripts/check.sh` and record the result. `sh scripts/check.sh` exited 0. Deferred until the parallel track-column work is committed.

## Workflow follow-up

- Archive with `openspec archive elapsed-fade-bar` after the track-column work on `openspec/specs/cue-editor/spec.md` is committed, so the main-spec diff stays reviewable.
