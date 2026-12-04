# Tasks

## 1. Effective color

- [x] 1.1 Add a pure effective color: the cue color when it is set, otherwise the executor color, and verify `lua tests/cue_color_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: two cues follow a green executor, a red cue wins over a green executor, recoloring the executor leaves an owned cue red and moves an unowned cue to blue, and color 0 means the cue has no color of its own

## 2. Marker and list

- [x] 2.1 Write the shown color onto the marker when a cue is created or a color changes, keep the marker id and name, leave use_marker_color_as_track_id No, and verify a REAPER smoke that does not save the project
- [x] 2.2 Show a color swatch on each cue row and let the user set the executor color and a cue color from the list, and verify `sh scripts/check.sh` exits 0

## Workflow follow-up

- Archive `cue-colors` after review.
