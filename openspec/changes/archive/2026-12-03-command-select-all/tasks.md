# Tasks

## 1. Shown selection

- [x] 1.1 Add a pure helper that returns the first shown marker id, or nil when no shown row has one. Cover an empty list, a first row with no marker id, and a later row with an id in `tests/cue_list_view_test.lua`. Keep the existing check that selecting the visible rows keeps those ids and skips a hidden cue. Verify with `lua tests/cue_list_view_test.lua`.

## 2. Chord

- [x] 2.1 In `scripts/tcm-cues.lua`, before main-shortcut forwarding, handle Command-A and Control-A when the cue window is focused, no menu is open, and no item is active. Replace the selection with the rows the window is drawing and set the shift-click anchor to the first shown marker id. Do not forward that press. Assert in `tests/cue_list_view_test.lua` that the script checks both modifiers, uses the drawn rows, stores the anchor, and runs before forwarding. Verify with `lua tests/cue_list_view_test.lua` and `sh scripts/check.sh`. In REAPER, press Command-A with the cue window focused and no field in edit: the shown cues are selected, a following shift-click starts at the first shown cue, and the arrange selection is unchanged. With a name field open, Command-A selects that text and leaves the cue selection as it was.

## Workflow follow-up

- Archive the change after review with `openspec archive`.
