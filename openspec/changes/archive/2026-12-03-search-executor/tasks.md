# Tasks

## 1. Match the executor

- [x] 1.1 Search `folder` before cue number, cue name, and command in `src/cue_list.lua`. Extend `tests/cue_list_view_test.lua` so "wa" keeps the Wash cue and highlights its executor, "wash" hides Main, and "main" on executor "Main" with name "Main lamp" highlights the executor. Keep the existing name hit on "hi". Verify with `tests/cue_list_view_test.lua`.

## 2. Highlight the executor column

- [x] 2.1 In `scripts/tcm-cues.lua`, draw the existing highlight on the executor text when the hit field is `folder`, and plain text otherwise. Do not use the editable cell. Verify that branch, then run `sh scripts/check.sh`.
