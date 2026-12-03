# Design

## Context

See proposal.md for why. The program item is the first video item whose track is not timecode. There is no manual choice and no waveform window. The arrange view already snaps to the project tempo map. Nothing in this repo writes tempo markers.

## Goals / Non-Goals

**Goals:**

- Turn detected beats into REAPER tempo markers the existing grid and snap can use.
- Keep the beat-to-marker math pure and tested without REAPER.
- Run the model outside REAPER, and apply the map in one undo only after the result is valid.

**Non-Goals:**

- A beat ruler in a TCM window.
- Stem separation, drum hits, a prompt, or an MCP server.
- Guessing the meter, or offering half-time and double-time.
- Rendering a temporary mix of the whole project.

## Decisions

### The grid is the tempo map

The action deletes the project's tempo markers and writes one marker per detected beat with `SetTempoTimeSigMarker`. The segment BPM is `60 / (next - this)` and `lineartempo` is false, so the next grid line falls on the next beat. The last marker copies the previous BPM. The time signature on every marker is the project's current signature. `measurepos` and `beatpos` are set explicitly: the beat nearest the first downbeat is beat 1 (`beatpos` 0), and beats before it are the pickup of the previous bar. With no downbeat, the first beat is beat 1.

Alternative: draw beat lines in the ImGui window. Rejected. Snap would still use REAPER's map, so the window would be a second grid. Alternative: one project BPM equal to the average gap. Rejected. A song that drifts would snap between the beats.

### The model runs in a sidecar

A local Python process runs Beat This (`final0`) on the program item's source file and returns JSON beat and downbeat times. Lua starts that process with the interpreter recorded in `tools/runtime.path` and polls for the result on `defer`, so the tempo map is not touched while it runs. A missing path file is a failed analysis. The action does not search `PATH` for another Python. The sidecar receives the source path, the take start, the source duration (`item length * playback rate`), and the playback rate. It returns heard times: source time from the take start, divided by the playback rate. The planner adds the item position.

Fewer than two beats, a non-positive gap, invalid JSON, a missing interpreter, or a source that is not a file is a failed analysis. The map stays, and the user is told `Beat-Grid fehlgeschlagen`. No program item, or a program item with no audio, is `Kein Programm-Audio` and does not start the process. A second run while one is in progress does not start another process.

Alternative: call the model from Lua inside REAPER. Rejected. The embedded Lua has no torch, and a blocking call freezes the arrange view. Alternative: a cloud model. Rejected. The audio is a show, and the job is a local file. Alternative: a silent onset-detector fallback when the model is missing. Rejected. A wrong grid is worse than the failure message.

### The program item is the first video

The action selects the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. A timecode item is never selected. The action does not read an extstate key and does not open a window. On Mr24 that item is the video.

Alternative: store a manual id under `program-item` and let a window write it. Rejected. The product has no window that chooses a program item.

### The installer owns one analysis runtime

`scripts/install.sh` creates `tools/.venv` when `python3` is 3.10 or newer, installs `tools/requirements.txt` into it, and writes the absolute interpreter path to `tools/runtime.path`. Both files are gitignored. The requirements file lists the beat-grid packages. Change `program-stems` adds its packages to that same file and does not create a second virtualenv.

The installer checks that `ffmpeg` is on `PATH`. It does not install ffmpeg and it does not download model weights. The first real analysis downloads the weights. When Python is missing, `tools/runtime.path` is not written and the install report contains `analysis python-missing`. When ffmpeg is missing, the report contains `analysis ffmpeg-missing`. When both are available, the report contains `analysis ready`. In every one of those cases the theme, SWS, ReaImGui, and the cue scripts still install. `scripts/check.sh` does not create the virtualenv and does not download weights.

Alternative: download the weights during install. Rejected. The download is large and the cue list does not need it. Alternative: call whatever `python3` REAPER inherits. Rejected. REAPER does not start with this checkout's `PATH`. Alternative: stop the installer when Python or ffmpeg is missing. Rejected. The theme and the cue list stay usable without the analysis.

### Messages are REAPER dialogs

Each failure is one `MB` dialog with the spec's German sentence. A successful run shows no dialog. The undo block is named `TCM: Beat-Grid`.

## Risks / Trade-offs

- [Beat This locks onto half or double time] → This slice does not correct it. The undo block restores the previous map. A later action can offer half and double.
- [The first run downloads model weights] → The installer leaves that download to the first real analysis. Until the recorded interpreter can import the model, the action fails with `Beat-Grid fehlgeschlagen`. The check script does not download weights.
- [Video needs ffmpeg] → The sidecar uses ffmpeg for a video source. A missing ffmpeg is an analysis failure, and the map stays.
- [Take reverse, per-take stretch markers, or a non-file source] → The action reports `Beat-Grid fehlgeschlagen` and does not guess.
- [Replacing a hand-built tempo map] → One undo restores it. The action does not ask first.
- [A pickup before the first downbeat] → `measurepos` and `beatpos` place beat 1 on the downbeat, so bar lines do not slide onto the pickup.

## Migration Plan

Existing projects keep their tempo map until the user runs the action. Removing the action leaves whatever map the last successful run wrote. The action writes no program-item key.

## Open Questions

None. The analysis runtime is one virtualenv in the checkout, recorded for the actions by the installer.
