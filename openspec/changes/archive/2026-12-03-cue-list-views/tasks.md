# Tasks

## 1. View plan

- [x] 1.1 Add a pure module that matches a search, filters to an executor, chooses the last played cue, and formats the countdown, with no `reaper` dependency, and verify `lua tests/cue_list_view_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: searching "hi" keeps a cue named "hit" and highlights that part of the name; an empty search hides nothing; executor "Main" hides a "Wash" cue; play position 5 marks the cue at 2 seconds and not the cue at 10 seconds; a play position before every cue marks none; the countdown from 8 seconds to a cue at 10.2 seconds is "-2.2s"; the marked cue keeps its cue time; select all on two visible cues selects those two and not a hidden cue; deselect all leaves no cue selected
- [x] 1.3 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0

## 2. Cue list

- [x] 2.1 Add search, the selected-executor filter, the layouts Liste, Nebeneinander, and Tabs, the last-played mark, the Live switch, "Alle auswählen", and "Auswahl aufheben" to `scripts/tcm-cues.lua`, using the pure module, and verify a smoke script reports those controls and that select all does not change a marker name
- [x] 2.2 Verify `scripts/tcm-ui.lua` is unchanged and `sh scripts/check.sh` exits 0

## Workflow follow-up

- Archive `cue-list-views` after review.
- Leave `cue-event-editor`, `cue-multi-edit`, and the earlier changes archived only when that review is asked for separately.
