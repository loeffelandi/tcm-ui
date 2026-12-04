# Tasks

## 1. Landing plan

- [x] 1.1 Plan unlinked markers onto the executor folder track and stop planning a child named "Marker", and verify `lua tests/marker_landing_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: the 40 Mr24 markers with no linked ids plan 40 items on the "Main" folder track and keep each marker name and id, and no child track is planned; an empty marker name still plans an item on that folder track; a marker id already linked to a "Drums" item is skipped; a marker whose name contains executor "Wash" plans an item on the "Wash" folder track; no folder plans a new folder "Main" and no child track
- [x] 1.3 Verify `sh scripts/check.sh` exits 0

## 2. Host

- [x] 2.1 Place the planned items on the folder track, create "Main" with no child when the project has no executor folder, and do not insert a track named "Marker", and verify a smoke script reports the items on "Main", unchanged marker names, and no added "Marker" child
- [x] 2.2 Verify `scripts/tcm-ui.lua` is unchanged and `sh scripts/check.sh` exits 0

## Workflow follow-up

- Archive `marker-track-landing` before `markers-on-folder-track`, and only when that review is asked for.
- Leave the items already on a "Marker" child in the open project where they are.
