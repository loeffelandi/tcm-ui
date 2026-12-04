# Proposal

## Why

Cues need to land on the music, and REAPER already snaps to its own tempo map. A Timecode Mate session usually has the song as one program item and no separated drum tracks, so the grid has to be generated from that item. This is the first slice of that analysis. Placing cues from a prompt stays later.

## What Changes

- A REAPER action, labeled `TCM: Beat-Grid`, reads the program item's audio and replaces the project's tempo markers with one marker per detected beat.
- The program item is the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. A timecode item is never the source. There is no manual choice.
- Beat times are project times. An audio offset inside the item, and a playback rate other than 1, are included.
- The project's time signature stays. The first detected downbeat is beat 1 of a bar. With no downbeat, the first beat is beat 1.
- The action does not change whether snap is on. With snap on, a beat-grid snap lands on a detected beat.
- The replacement is one undo. Cues, project markers, items, and marker names stay.
- No program audio, or a failed analysis, leaves the tempo map as it was and tells the user.
- `scripts/install.sh` prepares one analysis virtualenv at `tools/.venv` when Python 3.10 or newer is available, installs `tools/requirements.txt` into it, and records that interpreter's absolute path in `tools/runtime.path`. The action starts the sidecar with that interpreter.
- The installer does not download model weights and does not install ffmpeg. A missing Python or a missing ffmpeg still leaves the theme, SWS, ReaImGui, and the cue scripts installed. The install report then contains `analysis python-missing` or `analysis ffmpeg-missing`. When both are available it contains `analysis ready`.
- `scripts/check.sh` does not create the virtualenv and does not download weights.
- Out of scope: snare and kick hits, stem separation, a prompt, an MCP server, meter detection, half-time and double-time correction, a manual program-item choice, and a second grid drawn in a TCM window.

## Capabilities

### New Capabilities

- `beat-grid`: Generate the open project's beat grid from the program item so REAPER can snap to the detected beats.

### Modified Capabilities

## Impact

- New action beside the existing TCM actions. The cue list does not gain this control.
- A local analysis process outside REAPER reads the program audio and returns beat and downbeat times. REAPER writes the tempo map.
- The arrange view's grid and `SnapToGrid` follow that map. Cue items are not moved.
- `scripts/install.sh` gains the shared analysis virtualenv. Stem packages, added by change `program-stems`, install into that same virtualenv.
