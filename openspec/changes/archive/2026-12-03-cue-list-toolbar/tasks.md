# Tasks

## 1. Header selection

- [x] 1.1 Add a table-scoped header state and toggle in `src/cue_list.lua` that selects every cue in the table or clears those cues while leaving cues outside the table unchanged, and verify `tests/cue_list_view_test.lua` covers a partial selection, a full selection that keeps an outside cue, and `sh scripts/check.sh` exits 0.

## 2. Toolbar

- [x] 2.1 Draw the header checkbox with a mixed mark, remove Select all and Clear selection, make Live a labeled toggle button, make Rename a text button, and pin the settings gear to the right edge, and verify the cue list script no longer contains those two toolbar buttons and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive `cue-list-english` and this change when the user asks. This change does not modify the requirements `cue-list-english` modifies, so either can be archived first.
