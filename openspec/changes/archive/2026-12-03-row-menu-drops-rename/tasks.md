# Tasks

## 1. Row menu

- [x] 1.1 Remove the rename text field from the row menu, the separator that exists only while that field is shown, and the buffer that field alone uses. In `tests/cue_list_view_test.lua`, fail if the menu still contains that field or commits a rename from it, and keep the check that the Name cell renames the selection. Leave the Help text that explains `test 1` and `test 1x2`. Verify `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive the change after implementation, with `openspec archive`.
