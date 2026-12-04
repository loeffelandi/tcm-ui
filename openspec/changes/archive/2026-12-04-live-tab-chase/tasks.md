# Tasks

## 1. Tab decision

- [x] 1.1 Add `chase_tabs = true` to the state `cue_window.state.new` returns. Add `forced_tab(tabs, live, chase, holding, marked_folder, follow_folder)` in `src/cue_window/state.lua`. It returns nil when the layout is not tabs. It returns `follow_folder` when that name is non-empty, with live mode on or off and with Chase on or off. Otherwise it returns `marked_folder` only when the layout is tabs, live mode is on, Chase is on, the arrange selection is not holding, and the marked folder is non-empty. Every other input returns nil. The module still does not reference the host. Verify `tests/cue_window_state_test.lua`: a new state has Chase on; the cases above match, including an empty folder, a hold, Chase off, and live mode off; `lua tests/cue_window_state_test.lua` exits 0.

## 2. Chase control

- [x] 2.1 Draw a Chase icon button after Live and before Jump, only while the layout is tabs. The button shows the word Chase, arms while `chase_tabs` is on, and toggles that field. It does not call the host and does not add an undo step. Include Chase in the toolbar view key so an open edit is committed, the same way Live is. Add the icon in `src/cue_window/theme.lua`. Verify `tests/cue_list_view_test.lua` finds the Chase button in the tab branch of the toolbar draw, finds no host call in that button, and still counts four toolbar splits. `lua tests/cue_list_view_test.lua` exits 0.

## 3. Tab bar

- [x] 3.1 In `scripts/tcm-cues.lua`, pass the marked folder to `forced_tab` only when the marked cue is in the visible rows. When `forced_tab` returns a name, set `state.tab_name` to it and keep the existing fallback when that name is not a visible tab. When it returns nil, leave `state.tab_name` unchanged. Pass the returned name into `grid.layout`. In `src/cue_window/table.lua`, pass the select-this-tab flag only for that name, and remove the flag that selects the firing executor whenever live mode is on. Keep the arrange hold until the marked cue changes. Verify `tests/cue_list_view_test.lua` finds the `forced_tab` call and does not find a select flag based on live mode and the firing folder alone. The old `state.tab_name = follow_folder` string check moves to this call. `lua tests/cue_list_view_test.lua` exits 0.

## 4. Check

- [x] 4.1 Run `sh scripts/check.sh` and confirm it exits 0. This covers the state decision, the toolbar, and the tab bar together.
