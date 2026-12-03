# Tasks

## 1. Read and write by executor name

- [x] 1.1 Add `host.executor_names()`, `host.executor_color(name)`, `host.executor_mode(name)`, and `host.set_executor_mode_at(name, value)`, which also refreshes the track icon. Verify `tests/executor_tracks_test.lua` finds the folder track by name, returns nil for an unknown one, and a mode written on that track is stored.
- [x] 1.2 Keep the REAPER action working on the selected track. Verify the existing action assertions in `tests/executor_tracks_test.lua` still pass.

## 2. The dialog

- [x] 2.1 Add the `ExecConfig` button after the nudge group, separated with `toolbar_split`. Verify `tests/cue_list_view_test.lua` counts four toolbar splits in `draw`.
- [x] 2.2 Open a modal that lists every executor with its name, both mode choices with the current one marked, and a color edit. Verify the source check finds `BeginPopupModal` and `executor_names` in `src/cue_window/toolbar.lua`.
- [x] 2.3 Run the mode change inside `undo.run` with `TCM Mode` and the color change inside `begin_color_undo` / `end_color_undo`. Verify the source check finds `set_executor_mode_at` and `set_executor_color` in the dialog.

## 3. Remove the abandoned theme status

- [x] 3.1 Remove the `Track buttons:` line from the footer and from the settings menu. Verify neither string remains in `src/cue_window/toolbar.lua`.
- [x] 3.2 Remove the startup theme patch from `scripts/tcm-cues.lua` and `scripts/tcm-arrange.lua`. Verify `follow_theme_buttons` is not called from either script and `tests/theme_buttons_test.lua` still passes.

## 4. Verification

- [x] 4.1 Smoke-test in REAPER: open `ExecConfig`, set Main to `bump`, see its cue items shorten and the track icon become a bolt; set a color, see the folder change; undo each change once. Verify by observation and record the result: the dialog stays open while a mode is chosen and the active mode is marked.
- [x] 4.2 Open `ExecConfig` in a project without executors and verify the empty-state sentence.
- [x] 4.3 Run `sh scripts/check.sh` and record the result: 25 test files pass, exit 0.

## Workflow follow-up

- Archive the change after the review requirements are satisfied.
- The abandoned theme-patch approach and the removed inline glyph are recorded in the change history.
