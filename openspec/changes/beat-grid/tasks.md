# Tasks

## 1. Tempo plan

- [ ] 1.1 Add a pure module that plans tempo markers from source beat times, the take start, the playback rate, the item position, the time signature, and the downbeat times. Heard time is source time from the take start divided by the playback rate, and the marker time is the item position plus that heard time. A source beat the item does not play is omitted. The BPM is 60 divided by the gap to the next marker, the last marker copies the previous BPM, and the tempo does not ramp. The time signature is passed through. The beat nearest the first downbeat is beat 1, beats before it are the pickup, and with no downbeat the first beat is beat 1. Fewer than two markers, or a gap that is not positive, returns a failure and no markers. The module source does not contain `reaper`. Verify with `lua tests/beat_grid_test.lua` exiting 0, covering the ten-second item, playback rate 2, the trimmed source beat, half-second BPM, the last beat, the second-beat downbeat, no downbeat, and fewer than two beats.
- [ ] 1.2 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0.

## 2. Sidecar

- [ ] 2.1 Add `tools/beat_grid.py`. A fixture invocation prints `{"beats":[...],"downbeats":[...]}` and exits 0 without importing `beat_this`. The real invocation is the only path that imports Beat This, decodes the source range, and prints heard times. Verify the fixture command exits 0 with that JSON when `beat_this` is not installed, and add that command to `scripts/check.sh`.

## 3. Action

- [ ] 3.1 Add `scripts/tcm-beat-grid.lua`, labeled `TCM: Beat-Grid`, and register it from `scripts/install.sh` the same way as `tcm-cues.lua`. It resolves the program item as the first video item whose track is not timecode. No program item, or a program item with no audio, shows `Kein Programm-Audio` and does not start the sidecar. Otherwise it starts the sidecar with the interpreter in `tools/runtime.path` and polls on defer. A missing `tools/runtime.path` shows `Beat-Grid fehlgeschlagen` and does not search `PATH` for another Python. A second run while that poll is active does not start another process. Fewer than two beats, a plan failure, or a sidecar that cannot run shows `Beat-Grid fehlgeschlagen`. A successful plan replaces the tempo markers in one undo block named `TCM: Beat-Grid` and shows no dialog. Verify the script contains both German sentences and the undo name, and that `scripts/install.sh` contains `tcm-beat-grid.lua`.

## 4. Round trip

- [ ] 4.1 On the open project, point the action at the fixture sidecar. Record the tempo map, the snap toggle, one cue time, and one marker name. Run the action with only timecode media and confirm the map is unchanged and the dialog is `Kein Programm-Audio`. Run it with a program item whose fixture returns one beat and confirm the dialog is `Beat-Grid fehlgeschlagen` and the map is unchanged. Run it with beats that include a beat heard at 2 seconds on an item at 10 seconds, grid division one beat, and confirm a tempo marker at 12 seconds, `SnapToGrid` of 12.1 seconds is 12 seconds, the cue time and marker name are unchanged, and the snap toggle is unchanged. Undo and confirm the recorded tempo map is back. Do not save the project.

## 5. Analysis runtime

- [ ] 5.1 Add `tools/requirements.txt` with the beat-grid packages. When `python3` is 3.10 or newer, `scripts/install.sh` creates `tools/.venv`, installs that file into it, and writes the interpreter's absolute path to `tools/runtime.path`. Gitignore `tools/.venv` and `tools/runtime.path`. The installer does not download model weights and does not install ffmpeg. A missing Python still installs the theme, SWS, ReaImGui, and the cue scripts, writes no `tools/runtime.path`, and puts `analysis python-missing` in the install report. A missing ffmpeg puts `analysis ffmpeg-missing` in the report. When both are available the report contains `analysis ready`. Verify with a shell run of the dependency step that does not launch REAPER: one case with Python present, one with Python absent, one with ffmpeg absent. Confirm `sh scripts/check.sh` does not create `tools/.venv`.

## Workflow follow-up

- Archive the change after review.
