# Tasks

## 1. The delta

- [ ] 1.1 Add `nudge_delta(frames, seconds, fps)` to `src/cue_list.lua` and export it. Return `frames / rate + seconds`, using the existing rate rule so a missing or non-positive rate is 30. Verify `tests/cue_list_view_test.lua` covers `nudge_delta(1, 0, 25)` as 0.04, `nudge_delta(-10, 0, 25)` as -0.4, `nudge_delta(0, 1, 25)` as 1, `nudge_delta(0, -1, 25)` as -1, and `nudge_delta(1, 0, 0)` as 1/30, and `sh scripts/check.sh` exits 0.

## 2. The buttons

- [ ] 2.1 In `scripts/tcm-cues.lua`, immediately after `jump_button()` and before `right_tools()`, call `toolbar_split()` and draw six `ImGui_Button` controls labeled `-1f`, `+1f`, `-10f`, `+10f`, `-1s`, and `+1s`. When the selection from `selected_ids(list_rows)` is empty, do nothing. Otherwise `commit("TCM Time", ...)` and call `host.apply_cue_time` for each selected row with that row's time plus `view.nudge_delta`. Do not change `selected` and do not call `host.jump_to` from these buttons. Verify `tests/cue_list_view_test.lua` finds the six labels in that order after Jump, finds exactly three `\n\t\ttoolbar_split()` calls, finds that `TCM Time` commit on the transport path, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive this change after `timeline-jump-mode`. The toolbar requirement in this change keeps Jump and adds the transport group. Do not archive it in the same step as the implementation, and do not edit `openspec/specs/` by hand.
