# Tasks

## 1. Pass idle shortcuts through

- [x] 1.1 In `scripts/tcm-cues.lua`, while the cue window is focused and idle, keep keyboard capture on and forward each key press to the Main section with `CF_SendActionShortcut`. Turn `ConfigFlags_NavEnableKeyboard` on only while a menu is open. Open the cue window with `WindowFlags_NoNavInputs`. Leave `delete_chord` and `confirm_delete` in place, and do not forward Command-Backspace. Verify `tests/cue_list_view_test.lua` requires `SetNextFrameWantCaptureKeyboard`, `ConfigFlags_NavEnableKeyboard`, `WindowFlags_NoNavInputs`, and `CF_SendActionShortcut`, and that `sh scripts/check.sh` exits 0.
