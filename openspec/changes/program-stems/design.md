# Design

## Context

See proposal.md for why. The program item is the first video item whose track is not timecode. There is no manual choice. Sync treats every top-level folder as an executor and reads cue notes from its items. Landing uses that same folder list, and when the list is empty it creates `Main`. A nested folder would close that scan early, because `I_FOLDERDEPTH` is a depth change and the scan stops at the first negative depth.

## Goals / Non-Goals

**Goals:**

- Write the eight stem items in one undo, aligned to the program item.
- Keep the placement plan pure and tested without REAPER.
- Run both models outside REAPER, and skip `TCM Stems` in the executor scan.

**Non-Goals:**

- Onset detection or cue items on the snare track.
- A nested drum folder.
- Guitar and piano stems.
- Calling another REAPER stem script.

## Decisions

### Two model stages in one sidecar

`tools/stem_split.py` runs HTDemucs on the program source and writes `Vocals`, `Drums`, `Bass`, and `Other`. It then runs a drum-kit model on the drums file only and writes `Kick`, `Snare`, `Toms`, and `Cymbals`. The kit model is the MDX23C DrumSep class of checkpoint. The mix call is the only input to the kit call. Fixture mode prints paths for supplied wavs and imports neither model. Weights are downloaded by the model tools on first real use and are not committed.

The host passes the source path, take start, source duration (`item length * playback rate`), and playback rate. Returned audio is the heard range, so each REAPER item can use playback rate 1 and the program item's position and length. Lua starts the process with the interpreter recorded in `tools/runtime.path` and polls on `defer`. A missing path file is a failed mix split. The action does not search `PATH` for another Python. A second run while that poll is active does not start another process.

Alternative: one 6-stem model and no kit split. Rejected. Guitar and piano are not the tracks this action exists to produce, and kick and snare would still be missing. Alternative: shell out to STEMwerk or Ai ReaStems. Rejected. Those are separate products with their own track layout. Alternative: run DrumSep on the full mix. Rejected. Those models are trained on an isolated drum stem.

### The folder is flat

`TCM Stems` is one folder. The eight tracks are its direct children, in the spec's order. The drums item sits on `Drums`. The kit items sit on their own siblings. Re-running finds the folder by the project extstate key `stem-folder` and, if that track is gone, by the name `TCM Stems`. It replaces items on those children and does not insert a second folder.

Wavs are written under `<project directory>/tcm-stems/` when the project has a path, otherwise under REAPER's temp directory. A new run writes new files and points the items at them, so undo restores the previous item sources. Stem item notes stay empty.

Alternative: a `Drums` folder with the kit nested inside. Rejected. The executor scan would treat the inner depth change as the end of the outer folder.

### The executor scan skips the stem folder

`executor_folders` omits a folder named `TCM Stems` before cues are collected and before landing plans. Landing therefore still sees no executor when that is the only folder, and still creates `Main`. The filter is pure and tested with the existing landing plan. Items on the stem tracks are never given cue notes.

Alternative: leave the scan as it is because empty notes are not cues. Rejected. Landing would still treat `TCM Stems` as the fallback executor and place Mr24 markers on the stem folder.

### Stems share the analysis runtime

The stem packages are lines in the same `tools/requirements.txt` that the beat-grid change installs. `scripts/install.sh` installs that file into the one virtualenv at `tools/.venv` and records the interpreter in `tools/runtime.path`. This change does not create a second virtualenv, does not download model weights, and does not install ffmpeg. A missing Python or a missing ffmpeg still installs the theme, SWS, ReaImGui, and the cue scripts, and the install report uses `analysis python-missing`, `analysis ffmpeg-missing`, or `analysis ready` as the beat-grid change specifies.

Alternative: a separate virtualenv for Demucs. Rejected. Two environments would drift, and REAPER would need two interpreter paths.

### The program item is the first video

The action selects the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. A timecode item is never selected. The action does not read a program-item key. On Mr24 that item is the video.

Alternative: store a manual id under `program-item`. Rejected. The product has no window that chooses a program item.

### Messages

Each failure is one `MB` dialog with the spec's German sentence. The kit-split dialog is shown after the undo block closes, so the four mix stems are one undo. A fully successful run shows no dialog. The undo block is named `TCM: Stems`.

## Risks / Trade-offs

- [Snare audio contains hat and clap bleed] → The track is still the snare stem. This slice does not decide which peaks are hits.
- [A song takes minutes on CPU] → The arrange view stays usable while the sidecar runs. The check script uses fixture mode and does not download weights.
- [Video needs ffmpeg] → A missing decoder is a failed mix split. The project stays unchanged.
- [The kit model fails after the mix succeeds] → The four mix stems remain, kit tracks are left as they were, and the dialog is `Drum-Split fehlgeschlagen`.
- [The user renames the folder and the extstate track is gone] → The next run creates a new `TCM Stems` folder. The renamed one stays, because it is no longer the owned folder.

## Migration Plan

Existing projects gain no tracks until the user runs the action. Removing the action leaves the folder, the items, and the wav files. Executor sync and landing ignore a folder named `TCM Stems`.

## Open Questions

None that change the spec. The exact drum-kit checkpoint file is pinned in the sidecar when it is implemented.
