# Tasks

## 1. Track label

- [x] 1.1 Add `track_label(folder, subtrack)` in `src/cue_list.lua` and export it. A non-empty subtrack returns that name. An empty subtrack returns the folder name. Both empty returns an empty string. In `src/cue_window/executor.lua`, the Track column uses `track_label` and the list column still uses `executor_label`. Leave the Track fill on the track color. Verify `tests/cue_list_view_test.lua`: `track_label("Drums", "")` is `Drums`, `track_label("Drums", "Hats")` is `Hats`, `track_label("", "")` is `""`, and `executor_label("Main", "Drums")` stays `Main/Drums`. The same test finds `track_label` in the Track branch of `executor_cell` and still finds `executor_label` for the list. `lua tests/cue_list_view_test.lua` exits 0.

## 2. Check

- [x] 2.1 Run `sh scripts/check.sh` and confirm it exits 0.
