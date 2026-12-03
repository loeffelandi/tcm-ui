# Tasks

## 1. Clear

- [x] 1.1 Add `clear` on `cue_window.state` that replaces `selected` with a new empty table and sets `anchor` to nil. In `tests/cue_window_state_test.lua`, start from a selection that holds a normal id, a false flag, and a negative id, plus an anchor, and assert the count is 0, the anchor is nil, and the module still does not reference the host. Verify with `lua tests/cue_window_state_test.lua`.

## 2. Escape

- [x] 2.1 In `src/cue_window/menus.lua`, add an Escape chord that is true only when the window is focused, no item is active, no menu is blocking shortcuts, the key query exists, Escape was pressed, and the selection count is at least one. In `scripts/tcm-cues.lua`, handle that chord after Command-A and before `input.forward`: call the clear and set `hold_keys` so that press is not forwarded. When the selection is empty, the chord stays false and Escape still reaches `input.forward`. Assert in `tests/cue_list_view_test.lua` that the Escape branch sits before `input.forward`, calls the clear, and does not run when the key query is missing. Verify with `lua tests/cue_list_view_test.lua` and `sh scripts/check.sh`.

## 3. Toolbar gap

- [x] 3.1 In `scripts/tcm-cues.lua`, set `ui.popup_held` from the previous frame's menu flag before the toolbar draws. In `src/cue_window/toolbar.lua`, make the slack gap in front of the right-hand tools a plain-click target that calls the clear only when the gesture is a plain click, `popup_held` is false, and `block_shortcuts` is false. Command-click, shift-click, and a click on Live do not clear. Assert in `tests/cue_list_view_test.lua` that the gap calls the clear and that the Live button does not. Verify with `lua tests/cue_list_view_test.lua` and `sh scripts/check.sh`. In REAPER: Command-A, then Escape, leaves nothing selected; a second Escape with an empty selection still reaches REAPER; Escape while a name field is open leaves the field and keeps the selection; a plain click on the empty toolbar gap clears; a click on Live does not.

## Workflow follow-up

- Archive the change after review with `openspec archive`.
