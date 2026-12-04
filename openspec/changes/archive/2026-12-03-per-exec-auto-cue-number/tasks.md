# Tasks

## 1. Number planner

- [x] 1.1 Add `editor.auto_cue(time, cues)` in `src/cue_editor.lua` and call it from `plan_new` before `syntax.write_for`. Use thousandths, the previous and next bounds from the spec, and the existing trailing-zero format. An empty folder leaves the number and the name empty. A number with an empty name writes `Cue` plus that number. Update `tests/cue_editor_test.lua` for the first-cue, append, between, thousandth, empty-gap, other-executor, sub-track, non-numeric, and name scenarios from this change, and `sh scripts/check.sh`.

## 2. Create paths

- [x] 2.1 Pass that executor's cues from `capture().cues` into `plan_new` in `host.create_cue_at_cursor` and `host.insert_cue_at`. A track outside an executor passes none. In `tests/cue_editor_smoke.lua`, expect marker `{Main} 1 Cue 1` and cue number `1` when Main has no numbered cue. In `tests/cue_multi_edit_smoke.lua`, expect a Go edit to keep that number and name. Verify `sh scripts/check.sh`.

## 3. Missing number warning

- [x] 3.1 Add a pure missing-number check in `src/cue_list.lua`. An empty cue number whose command is neither Off nor Kill asks for the tooltip `Cue number is missing`. `duplicate_times` still returns nothing for an empty number. In `scripts/tcm-cues.lua`, paint the existing warning icon for either case and choose the tooltip from which one applied. Cover one empty cue, two empty cues, Off, Kill, and a repeated number in `tests/cue_list_view_test.lua`, and `sh scripts/check.sh`.
