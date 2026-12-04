# Tasks

## 1. Cue plan

- [x] 1.1 Add a pure module that plans a new cue from the selected track and the edit cursor, with the folder name as the executor and empty cue fields, and verify `lua tests/cue_editor_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: "Drums" under "Main" at 5 seconds plans an item at 5 seconds and the marker name `{Main}`; no selected track plans nothing; a track with no folder plans an empty marker name; the new cue number stays empty
- [x] 1.3 Add a pure field edit that returns the canonical marker name and the same marker id, and verify the same test covers fade 2 becoming `{Main} [fade=2]`, Go with cue 4 and name "hit" becoming `{Main} <Go> 4 hit`, Off with an empty cue number becoming `{Main} <Off>`, and the command "Bump" leaving the stored name unchanged
- [x] 1.4 Add a pure time edit that moves the item and the marker to 10 seconds without changing the marker id or name, add the test to `scripts/check.sh`, and verify `sh scripts/check.sh` exits 0

## 2. Arrange action and cue list

- [x] 2.1 Add a host path and a headless action script that create the item and its marker from the plan, and verify a smoke script reports the item on the selected track, the marker name `{Main}`, and an empty cue number
- [x] 2.2 Add the cue-list window that shows time, executor, cue number, cue name, command, fade, and delay, applies a field edit to that marker id, and applies a time edit to the item and the marker, and verify the smoke script reports `{Main} [fade=2]` on the same id and a time of 10 seconds
- [x] 2.3 Verify `scripts/tcm-ui.lua` is unchanged by this change and `sh scripts/check.sh` exits 0

## Workflow follow-up

- Archive `cue-event-editor` after review.
- Leave `marker-track-landing`, `executor-subtracks`, and `marker-lanes` archived only when that review is asked for separately.
