# Tasks

## 1. Stem plan

- [ ] 1.1 Add a pure module that plans the `TCM Stems` folder from the program item's position and length and from mix and kit results. Children are `Vocals`, `Drums`, `Kick`, `Snare`, `Toms`, `Cymbals`, `Bass`, and `Other` when both results exist. Each item copies the program item's position and timeline length. A missing kit result plans only `Vocals`, `Drums`, `Bass`, and `Other`. A missing mix result plans no tracks. The module source does not contain `reaper`. Verify with `lua tests/program_stems_test.lua` exiting 0, covering the ten-second item, a 30-second length at playback rate 2, a kit failure, and a mix failure.
- [ ] 1.2 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0.

## 2. Executor scan

- [ ] 2.1 Skip a folder named `TCM Stems` before cue collection and before landing plans. Verify with `lua tests/marker_landing_test.lua` exiting 0: a folder list that contains only `TCM Stems` still plans a new `Main` and places unlinked markers on `Main`, and a list that also contains `Main` places those markers on `Main` and none on `TCM Stems`.

## 3. Sidecar

- [ ] 3.1 Add `tools/stem_split.py`. Fixture mode writes the requested stem names and exits 0 without importing a separation model. The real invocation is the only path that runs HTDemucs and then the drum-kit model on the drums file. Verify the fixture command exits 0 when those models are not installed, and add that command to `scripts/check.sh`.

## 4. Action

- [ ] 4.1 Add `scripts/tcm-stems.lua`, labeled `TCM: Stems`, and register it from `scripts/install.sh` the same way as `tcm-cues.lua`. It resolves the program item as the first video item whose track is not timecode. No program audio shows `Kein Programm-Audio` and does not start the sidecar. Otherwise it starts the sidecar with the interpreter in `tools/runtime.path`. A missing `tools/runtime.path` shows `Stems fehlgeschlagen` and does not search `PATH` for another Python. A mix failure shows `Stems fehlgeschlagen` and writes nothing. A kit failure shows `Drum-Split fehlgeschlagen` after one undo block named `TCM: Stems` that contains the four mix stems. A full success uses that same undo name and shows no dialog. A second run while the sidecar is still running does not start another process. Verify the script contains the three German sentences and the undo name, and that `scripts/install.sh` contains `tcm-stems.lua`.

## 5. Round trip

- [ ] 5.1 On the open project, point the action at the fixture sidecar. Record the tempo map, the snap toggle, one cue time, one marker name, and the program item position. Run it with only timecode media and confirm the dialog is `Kein Programm-Audio` and no `TCM Stems` folder exists. Run a mix failure and confirm the dialog is `Stems fehlgeschlagen` and the project is unchanged. Run a kit failure and confirm the four mix tracks exist, the four kit tracks do not, and the dialog is `Drum-Split fehlgeschlagen`. Run a full success with the program item at 10 seconds and 30 seconds long, and confirm one folder, eight items at that position and length, no marker created from a stem item after sync, snap still off, and the cue, marker name, tempo map, and program item unchanged. Undo and confirm the recorded tracks are back. Save a copy, reopen that copy, and confirm the stem items still play. Do not save the user's project.

## 6. Shared runtime

- [ ] 6.1 Add the stem packages to the same `tools/requirements.txt` that `scripts/install.sh` installs into `tools/.venv`. Do not create a second virtualenv and do not download model weights. If the virtualenv step is not in `scripts/install.sh` yet, add the one from the beat-grid change: record the interpreter in `tools/runtime.path`, gitignore `tools/.venv` and `tools/runtime.path`, and report `analysis python-missing`, `analysis ffmpeg-missing`, or `analysis ready`. A missing Python or ffmpeg still installs the theme, SWS, ReaImGui, and the cue scripts. Verify with a shell run of the dependency step that does not launch REAPER: the stem packages are in `tools/requirements.txt`, one `tools/runtime.path` is written when Python is present, and `sh scripts/check.sh` does not create `tools/.venv`.

## Workflow follow-up

- Archive the change after review.
