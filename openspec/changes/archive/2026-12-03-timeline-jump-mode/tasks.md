# Tasks

## 1. Jump from a cue row

- [x] 1.1 In `scripts/tcm-cues.lua`, add `local jump = false` and draw `icon_button("Jump", "jump", jump, true, false)` immediately after `live_button()` and before `right_tools()`, with no extra `toolbar_split`. In `watch`, when a left click lands while `jump` is on, look up the clicked marker id in `active_rows` and call `host.jump_to` with that row's time. Keep the existing selection gesture and skip the click branch while an edit field is active. Leave the row triangle's `host.jump_to` call as it is. Verify `tests/cue_list_view_test.lua` finds exactly two `toolbar_split` calls, requires the Jump button immediately after Live, requires the row jump to go through `watch`, and `sh scripts/check.sh` exits 0.

## 2. Remove the arrange click path

- [x] 2.1 Remove `jump_seen`, `jump_down`, `mouse_down`, `pointer_in_cue_window`, and `follow_timeline_click` from `scripts/tcm-cues.lua`, along with the `host.selected_cues` / `view.jump_target` block and the `TCM-UI` `jump` ExtState writes. Remove `selected_marker_id`, `host.selected_cues`, `host.cue_at_point`, `host.arrange_cue`, and their item lookup helpers from `src/reaper_host.lua` and `jump_target` from `src/cue_list.lua`. Remove `jump_click` from `scripts/tcm-arrange.lua`. Verify no code reads `JS_Mouse_GetState` for jump mode, no test calls `view.jump_target`, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive this change after review. Do not archive it in the same step as the implementation.
- `timeline-item-scrolls-cues` stays separate; this change does not scroll or select a row from an arrange click.
