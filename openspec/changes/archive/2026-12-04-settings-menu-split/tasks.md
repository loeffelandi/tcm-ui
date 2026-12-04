# Tasks

## 1. Settings menu

- [x] 1.1 Remove `syntax_control` from `src/cue_window/toolbar.lua`. In the settings popup, draw `frame_control`, then `ImGui_Separator` when that call exists, then an `ImGui_MenuItem` labeled `Land markers` that calls `place_unlinked_markers` and closes the popup. Update `tests/cue_list_view_test.lua` so the concatenated cue scripts no longer need the needle `Syntax`, and so the `settings_menu` slice requires `frame_control(ui)`, `ImGui_Separator`, `Land markers`, and `place_unlinked_markers` in that order and contains neither `syntax_control` nor `set_syntax`. Verify `lua tests/cue_list_view_test.lua` exits 0.
- [x] 1.2 Stop `tests/syntax_switch_test.lua` from requiring `Syntax`, `grandMA2`, `grandMA3`, and `TCM Syntax` inside `src/cue_window/toolbar.lua`. Keep the host choice tests, including a missing choice staying grandMA2 and a stored grandMA3 choice surviving a new read. Verify `lua tests/syntax_switch_test.lua` exits 0 and `lua tests/marker_syntax_test.lua` exits 0.
- [x] 1.3 Leave `docs/manual.md` as it is: it already says Settings contains Land markers and it does not mention a Syntax switch. Verify `lua tests/install_keys_test.lua` exits 0.

## 2. Check

- [x] 2.1 Run `sh scripts/check.sh` and verify it exits 0.

## Workflow follow-up

- Archive the change after review with `openspec archive -y --json settings-menu-split`.
