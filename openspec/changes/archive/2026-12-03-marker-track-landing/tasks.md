# Tasks

## 1. Landing plan

- [x] 1.1 Add a pure function that, given executor folders, project markers, and marker ids already linked to cue items, plans one landing item per unlinked marker on that marker's executor folder, and verify `lua tests/marker_landing_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: the 40 Mr24 markers with no linked ids plan 40 items on "Main" at the marker times and keep each marker name and id; an empty marker name still plans an item; a marker id already linked to a "Drums" item is skipped; a marker whose name contains executor "Wash" plans an item on folder "Wash"; no folder plans a new folder "Main" and a child "Marker"
- [x] 1.3 Add a pure position follow that returns a time update only when a linked item position differs from its marker position, leaves the stored name unchanged, and ignores item length, and verify the same test covers marker 3 moving to 10 seconds and a length-only change producing no update
- [x] 1.4 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0

## 2. Arrange script

- [x] 2.1 Add a host path that inserts a "Marker" child without dropping "Drums" or "Other", creates the planned items linked to the existing marker ids, and does not call the name-rewriting sync, and verify a smoke script reports the child names, 40 item positions, and unchanged marker names
- [x] 2.2 Add the time-only position follow on that host, and verify the smoke script moves one linked marker's time, keeps its id and name, and leaves a length-only edit unchanged
- [x] 2.3 Add a headless script that lands once, hides the ruler marker lane by action name, and defers the position follow without an ImGui context, and verify `scripts/tcm-ui.lua` is unchanged by this change and `sh scripts/check.sh` exits 0

## Workflow follow-up

- Archive `marker-track-landing` after review.
- Leave `executor-subtracks` and `marker-lanes` archived only when that review is asked for separately.
