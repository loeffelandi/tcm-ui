# Tasks

## 1. Freeze the header row

- [x] 1.1 Call `ImGui_TableSetupScrollFreeze(ctx, 0, 1)` in `draw_rows` after column setup and before the header row, and verify `tests/cue_list_view_test.lua` asserts that call and `sh scripts/check.sh` exits 0.
