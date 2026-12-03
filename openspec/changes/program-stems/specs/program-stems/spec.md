# Spec Delta

## Purpose

Splits the program item into aligned stem tracks, including kick and snare, and keeps those tracks out of the executor sync.

## ADDED Requirements

### Requirement: The stems action is available
The system MUST provide a REAPER action labeled `TCM: Stems`.

#### Scenario: The action is listed
- **WHEN** the user opens the REAPER action list
- **THEN** an action labeled `TCM: Stems` is present

### Requirement: The program item is the audio source
The system MUST split the audio played by the program item. That item MUST be the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. A timecode item MUST NOT be split.

#### Scenario: Mr24 uses the video
- **WHEN** the user runs `TCM: Stems` on the Mr24 project
- **THEN** the split uses the video item and does not use the timecode item

#### Scenario: Timecode is not a source
- **WHEN** the only media items are timecode items and the user runs `TCM: Stems`
- **THEN** the project has no `TCM Stems` folder and the user is told `Kein Programm-Audio`

### Requirement: A successful split adds eight stem tracks
A successful run MUST add one folder track named `TCM Stems`. Its children MUST be `Vocals`, `Drums`, `Kick`, `Snare`, `Toms`, `Cymbals`, `Bass`, and `Other`, in that order. Each child MUST have one audio item. `Drums` MUST be the whole drum stem. `Kick`, `Snare`, `Toms`, and `Cymbals` MUST be the split of that drum stem.

#### Scenario: Eight tracks
- **WHEN** the mix split and the kit split both succeed
- **THEN** `TCM Stems` has those eight children in that order, and each child has one audio item

### Requirement: Stem items follow the program item
Each stem item MUST start at the program item's position and MUST have the program item's length on the timeline. Audio the program item does not play MUST NOT be part of the stem. The stem item MUST still play after the project is saved and opened again.

#### Scenario: The item starts at ten seconds
- **WHEN** the program item starts at 10 seconds and its length is 30 seconds
- **THEN** every stem item starts at 10 seconds and its length is 30 seconds

#### Scenario: Playback rate is two
- **WHEN** the program item's playback rate is 2 and its length on the timeline is 30 seconds
- **THEN** every stem item's length is 30 seconds

#### Scenario: Trimmed audio is absent
- **WHEN** the take starts 5 seconds into the source
- **THEN** the stem audio starts with the audio the program item plays, and the stem item starts at the program item's position

#### Scenario: The project is opened again
- **WHEN** the user saves the project after a successful split and opens that project again
- **THEN** each stem item is still present and still plays

### Requirement: The stem folder is not an executor
`TCM Stems` MUST NOT be an executor. Sync MUST NOT create a marker from a stem item. Landing MUST NOT place a cue item on `TCM Stems` or on one of its children. When `TCM Stems` is the only folder, landing unlinked markers MUST still create `Main` and place those items on `Main`.

#### Scenario: Sync ignores the stems
- **WHEN** `TCM Stems` and an executor `Main` both exist, a cue on `Main` is synced, and the user syncs again
- **THEN** no marker is created from a stem item and the `Main` cue's marker remains

#### Scenario: Landing ignores the only stem folder
- **WHEN** `TCM Stems` is the only folder, the project has unlinked markers, and the user lands those markers
- **THEN** landing creates a folder named `Main`, places the items on `Main`, and `TCM Stems` gains no cue item

### Requirement: A later run replaces the stem items
A later successful run MUST keep a single `TCM Stems` folder and MUST replace the stem items. It MUST NOT add a second folder. A track that is not a child of `TCM Stems` MUST stay.

#### Scenario: The folder is not duplicated
- **WHEN** the user runs `TCM: Stems` successfully twice
- **THEN** the project has one `TCM Stems` folder and one item on each of the eight stem tracks

#### Scenario: Another track stays
- **WHEN** a track named `Notes` exists and the user runs `TCM: Stems`
- **THEN** the track `Notes` remains

### Requirement: The run is one undo
A run that writes stems MUST do so in one undo block. Undo MUST restore the tracks and items from before that run. Nothing from the run MUST be written before the mix split has succeeded.

#### Scenario: Undo removes the new folder
- **WHEN** the project has no `TCM Stems` folder, the user runs `TCM: Stems` successfully, and then undoes
- **THEN** the project has no `TCM Stems` folder

#### Scenario: The project waits for the mix split
- **WHEN** the user runs `TCM: Stems` and the mix split has not succeeded
- **THEN** the project has no new `TCM Stems` folder from that run

### Requirement: The show stays
The action MUST NOT move a cue, move or rename a project marker, change the tempo map, or change whether snap is enabled. It MUST NOT move the program item or change its length.

#### Scenario: A cue stays
- **WHEN** a cue is at 5 seconds with the marker name `{Main}` and the user runs `TCM: Stems`
- **THEN** that cue is still at 5 seconds and the marker name is still `{Main}`

#### Scenario: The program item stays
- **WHEN** the program item starts at 10 seconds and the user runs `TCM: Stems`
- **THEN** the program item still starts at 10 seconds

#### Scenario: Snap stays off
- **WHEN** snap is off and the user runs `TCM: Stems`
- **THEN** snap is still off

### Requirement: No program audio leaves the project
When there is no program item, or the program item has no audio, the system MUST leave the project unchanged and MUST tell the user `Kein Programm-Audio`.

#### Scenario: The program item has no audio
- **WHEN** the program item has no audio and the user runs `TCM: Stems`
- **THEN** the project has no new `TCM Stems` folder and the user is told `Kein Programm-Audio`

### Requirement: A failed mix split writes nothing
When the mix split cannot run, the system MUST leave the project unchanged and MUST tell the user `Stems fehlgeschlagen`.

#### Scenario: The mix split cannot run
- **WHEN** the mix split cannot run
- **THEN** the project is unchanged and the user is told `Stems fehlgeschlagen`

### Requirement: A failed kit split keeps the mix stems
When the mix split succeeds and the kit split cannot run, the system MUST write `Vocals`, `Drums`, `Bass`, and `Other`, MUST leave any existing `Kick`, `Snare`, `Toms`, and `Cymbals` items as they were, and MUST tell the user `Drum-Split fehlgeschlagen`.

#### Scenario: The kit split cannot run
- **WHEN** the mix split succeeds, the kit split cannot run, and the project had no kit tracks
- **THEN** `Vocals`, `Drums`, `Bass`, and `Other` exist, `Kick`, `Snare`, `Toms`, and `Cymbals` do not, and the user is told `Drum-Split fehlgeschlagen`

### Requirement: Stems use the shared analysis runtime
The stems action MUST start its sidecar with the interpreter recorded in `tools/runtime.path`. When that file is missing and the program item has audio, the system MUST leave the project unchanged and MUST tell the user `Stems fehlgeschlagen`. The stem packages MUST be listed in `tools/requirements.txt` and MUST be installed into the same `tools/.venv` that `scripts/install.sh` creates. The installer MUST NOT create a second virtualenv for stems, and MUST NOT download model weights.

#### Scenario: The action uses that interpreter
- **WHEN** `tools/runtime.path` names an interpreter and the user runs `TCM: Stems` on a program item that has audio
- **THEN** the sidecar process is that interpreter

#### Scenario: The path file is missing
- **WHEN** `tools/runtime.path` is missing, the program item has audio, and the user runs `TCM: Stems`
- **THEN** the project is unchanged and the user is told `Stems fehlgeschlagen`

#### Scenario: One virtualenv receives the stem packages
- **WHEN** Python 3.10 or newer is available and the user runs `scripts/install.sh`
- **THEN** the stem packages are installed in `tools/.venv`, `tools/runtime.path` names that environment's interpreter, and no second virtualenv is created

### Requirement: A missing analysis tool still installs REAPER
When Python 3.10 or newer is missing, or ffmpeg is missing, `scripts/install.sh` MUST still install the theme, SWS, ReaImGui, and the cue scripts. The install report MUST contain `analysis python-missing` when that Python is missing, and `analysis ffmpeg-missing` when ffmpeg is missing. When that Python and ffmpeg are both available, the report MUST contain `analysis ready`.

#### Scenario: Python is missing
- **WHEN** Python 3.10 or newer is not available and the user runs `scripts/install.sh`
- **THEN** the theme and the cue scripts are installed, `tools/runtime.path` is absent, and the install report contains `analysis python-missing`

#### Scenario: ffmpeg is missing
- **WHEN** ffmpeg is not on PATH and the user runs `scripts/install.sh`
- **THEN** the theme and the cue scripts are installed and the install report contains `analysis ffmpeg-missing`

#### Scenario: Python and ffmpeg are available
- **WHEN** Python 3.10 or newer and ffmpeg are available and the user runs `scripts/install.sh`
- **THEN** the install report contains `analysis ready`
