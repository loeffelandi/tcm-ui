# Spec Delta

## Purpose

Generates the open project's beat grid from the program item so REAPER can snap edits to the detected beats.

## ADDED Requirements

### Requirement: The beat-grid action is available
The system MUST provide a REAPER action labeled `TCM: Beat-Grid`.

#### Scenario: The action is listed
- **WHEN** the user opens the REAPER action list
- **THEN** an action labeled `TCM: Beat-Grid` is present

### Requirement: The program item is the audio source
The system MUST analyze the audio played by the program item. That item MUST be the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. A timecode item MUST NOT be analyzed.

#### Scenario: Mr24 uses the video
- **WHEN** the user runs `TCM: Beat-Grid` on the Mr24 project
- **THEN** the analysis uses the video item and does not use the timecode item

#### Scenario: Timecode is not a source
- **WHEN** the only media items are timecode items and the user runs `TCM: Beat-Grid`
- **THEN** every tempo marker is unchanged and the user is told `Kein Programm-Audio`

### Requirement: A beat is a tempo marker at project time
The system MUST write one tempo marker per detected beat. A beat heard H seconds after the item starts MUST be written at the item position plus H. Source time MUST convert to heard time by dividing by the item's playback rate. Audio the item does not play MUST NOT produce a marker.

#### Scenario: The item starts at ten seconds
- **WHEN** the program item starts at 10 seconds, its playback rate is 1, and a beat is heard 2 seconds after the item starts
- **THEN** the project has a tempo marker at 12 seconds

#### Scenario: Playback rate is two
- **WHEN** the program item starts at 10 seconds, its playback rate is 2, the take starts at the beginning of the source, and a beat is 2 seconds into the source audio
- **THEN** the project has a tempo marker at 11 seconds

#### Scenario: Trimmed audio is ignored
- **WHEN** the take starts 5 seconds into the source, the item starts at 10 seconds, and the source has a beat at 0.2 seconds that the item does not play
- **THEN** the project has no tempo marker at 10.2 seconds for that beat

### Requirement: The tempo between beats is constant
The BPM at a beat MUST be 60 divided by the project time until the next beat, and that segment MUST NOT ramp. The last beat MUST keep the previous segment's BPM.

#### Scenario: Half-second beats
- **WHEN** two consecutive detected beats are 0.5 seconds apart in project time
- **THEN** the earlier beat's tempo marker has a BPM of 120 and the tempo does not ramp between them

#### Scenario: The last beat repeats the previous BPM
- **WHEN** the last two detected beats are 0.5 seconds apart in project time
- **THEN** the last beat's tempo marker has a BPM of 120

### Requirement: The time signature stays and the downbeat is beat one
The system MUST keep the project's time signature. The detected beat nearest the first downbeat MUST be beat 1 of a bar. With no downbeat, the first detected beat MUST be beat 1.

#### Scenario: The downbeat is the second beat
- **WHEN** the project is 4/4 and the first downbeat is the second detected beat
- **THEN** that second beat is beat 1 of a bar and the time signature is still 4/4

#### Scenario: No downbeat
- **WHEN** the analysis returns beats and no downbeat and the project is 4/4
- **THEN** the first beat is beat 1 of a bar and the time signature is still 4/4

### Requirement: The tempo map is replaced in one undo
A successful run MUST replace the project's tempo markers in one undo block. Undo MUST restore the tempo markers from before that run. The map MUST stay unchanged until the analysis has succeeded.

#### Scenario: Undo restores the previous map
- **WHEN** the project has one tempo marker at 120 BPM and the user runs `TCM: Beat-Grid` successfully and then undoes
- **THEN** the project again has that one tempo marker at 120 BPM

#### Scenario: The map waits for success
- **WHEN** the user runs `TCM: Beat-Grid` and the analysis has not succeeded
- **THEN** the tempo markers are the ones from before the run

### Requirement: The show and the snap toggle stay
The action MUST NOT move a cue, move or rename a project marker, or change an item position or length. It MUST NOT change whether snap is enabled.

#### Scenario: A cue stays
- **WHEN** a cue is at 5 seconds with the marker name `{Main}` and the user runs `TCM: Beat-Grid`
- **THEN** that cue is still at 5 seconds and the marker name is still `{Main}`

#### Scenario: Snap stays off
- **WHEN** snap is off and the user runs `TCM: Beat-Grid`
- **THEN** snap is still off

### Requirement: Snapping lands on a detected beat
When the grid division is one beat, snapping a project time that is nearer to one detected beat than to the others MUST land on that beat.

#### Scenario: A time near twelve seconds
- **WHEN** the grid division is one beat, detected beats include 12 seconds, and the user snaps 12.1 seconds
- **THEN** the snapped time is 12 seconds

### Requirement: A failed analysis leaves the map
When there is no program item, or the program item has no audio, the system MUST leave every tempo marker unchanged and MUST tell the user `Kein Programm-Audio`. When the analysis returns fewer than two beats, or the analysis cannot run, the system MUST leave every tempo marker unchanged and MUST tell the user `Beat-Grid fehlgeschlagen`.

#### Scenario: The program item has no audio
- **WHEN** the program item has no audio and the user runs `TCM: Beat-Grid`
- **THEN** every tempo marker is unchanged and the user is told `Kein Programm-Audio`

#### Scenario: Fewer than two beats
- **WHEN** the analysis returns fewer than two beats
- **THEN** every tempo marker is unchanged and the user is told `Beat-Grid fehlgeschlagen`

#### Scenario: The analysis cannot run
- **WHEN** the analysis cannot run
- **THEN** every tempo marker is unchanged and the user is told `Beat-Grid fehlgeschlagen`

### Requirement: The installer records one analysis interpreter
When Python 3.10 or newer is available, `scripts/install.sh` MUST create one virtualenv at `tools/.venv`, install `tools/requirements.txt` into it, and write that interpreter's absolute path to `tools/runtime.path`. The beat-grid action MUST start its sidecar with that interpreter. The installer MUST NOT download model weights.

#### Scenario: The interpreter is recorded
- **WHEN** Python 3.10 or newer is available and the user runs `scripts/install.sh`
- **THEN** `tools/runtime.path` holds the absolute path of the interpreter in `tools/.venv`

#### Scenario: The action uses that interpreter
- **WHEN** `tools/runtime.path` names an interpreter and the user runs `TCM: Beat-Grid` on a program item that has audio
- **THEN** the sidecar process is that interpreter

#### Scenario: The installer skips the weights
- **WHEN** the user runs `scripts/install.sh`
- **THEN** the installer does not download model weights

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

### Requirement: No recorded interpreter fails the grid
When `tools/runtime.path` is missing, `TCM: Beat-Grid` on a program item that has audio MUST leave every tempo marker unchanged and MUST tell the user `Beat-Grid fehlgeschlagen`.

#### Scenario: The path file is missing
- **WHEN** `tools/runtime.path` is missing, the program item has audio, and the user runs `TCM: Beat-Grid`
- **THEN** every tempo marker is unchanged and the user is told `Beat-Grid fehlgeschlagen`

### Requirement: The check script leaves the runtime alone
`scripts/check.sh` MUST NOT create `tools/.venv` and MUST NOT download model weights.

#### Scenario: The checks run
- **WHEN** the user runs `scripts/check.sh`
- **THEN** that run does not create `tools/.venv` and does not download model weights
