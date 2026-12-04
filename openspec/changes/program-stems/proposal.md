# Proposal

## Why

A Timecode Mate session usually has the song as one program item and no separated drum tracks. Local stem models can put vocals, the kit, and kick and snare on their own tracks, lined up with that item. Cue placement on those hits stays a later change.

## What Changes

- A REAPER action, labeled `TCM: Stems`, reads the program item and adds a folder track `TCM Stems`.
- The folder holds `Vocals`, `Drums`, `Kick`, `Snare`, `Toms`, `Cymbals`, `Bass`, and `Other`. `Drums` is the whole kit. `Kick`, `Snare`, `Toms`, and `Cymbals` come from that kit.
- Each stem is one audio item. It starts with the program item and lasts as long as the program item on the timeline. Audio the program item does not play is not in the stem.
- The program item is the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. A timecode item is never the source. There is no manual choice.
- The stem folder is not an executor. Sync does not turn its items into cues. Landing does not place cues on it, and a project whose only folder is `TCM Stems` still gets `Main` when markers are landed.
- A later successful run replaces these stem items and does not add a second folder. Tracks outside the folder stay.
- The run is one undo. Cues, project markers, the tempo map, the snap toggle, and the program item stay.
- No program audio leaves the project unchanged and tells the user `Kein Programm-Audio`. A failed mix split writes nothing and tells the user `Stems fehlgeschlagen`. A failed kit split still keeps the four mix stems and tells the user `Drum-Split fehlgeschlagen`.
- The action starts its sidecar with the interpreter recorded in `tools/runtime.path`. A missing path file is a failed mix split. The stem packages are added to the same `tools/requirements.txt` and installed into the same `tools/.venv` that `scripts/install.sh` creates for the beat grid. The installer does not create a second virtualenv, does not download model weights, and does not install ffmpeg.
- Out of scope: placing cues on hits, the beat grid, a prompt, an MCP server, guitar and piano stems, and editing the stem audio.

## Capabilities

### New Capabilities

- `program-stems`: Split the program item into aligned stem tracks, including kick and snare, without treating those tracks as an executor.

### Modified Capabilities

## Impact

- New action beside the existing TCM actions. The cue list does not gain this control.
- A local analysis process outside REAPER writes the stem audio. REAPER adds the folder and the items.
- The executor scan skips the `TCM Stems` folder. Existing executor folders still sync and land as they do now.
- `scripts/install.sh` installs the stem packages into the shared analysis virtualenv. A missing Python or ffmpeg still leaves the theme, SWS, ReaImGui, and the cue scripts installed.
