# cue-workspace Specification

## Purpose

The cue workspace is the window inside REAPER where tracks, the song, and markers are visible together, in the same arrangement as CuePoints.

## Requirements

### Requirement: The workspace is a dockable REAPER window
The system MUST show the workspace as a window that can dock inside REAPER beside the arrange view. Opening it MUST leave the arrange view open.

#### Scenario: Open beside the arrange view
- **WHEN** the user opens the workspace while the arrange view is open
- **THEN** the workspace is visible, it can be docked in REAPER, and the arrange view is still open

### Requirement: A track row shows name, color, and executor
The track list MUST show each track as a row with a color swatch and the track name as the title. The executor MUST appear as secondary text on that row, and only when the track has one. A chip for the same track, in the same color and order, MUST appear with the timeline.

#### Scenario: Track with an executor
- **WHEN** track "Snare" is red and its executor is "Drums"
- **THEN** the row title is "Snare", the swatch and the chip are red, and "Drums" is secondary text

#### Scenario: Track without an executor
- **WHEN** track "Kick" has no executor
- **THEN** the row shows "Kick" and its swatch, and it shows no executor text

### Requirement: One shared timeline
The timeline MUST use one time axis and one lane per visible marker track, in track-list order, plus a neutral lane last when a visible marker has no track. Every lane MUST draw the same program waveform. A marker on a track MUST be a flag in that lane and color. A marker with no track MUST be a neutral flag in the neutral lane. A later marker MUST sit to the right of an earlier one. A flag MUST show the cue name when the marker has one.

#### Scenario: Flags from two tracks
- **WHEN** "Snare" has a marker at 2 seconds and "Kick" has a marker at 4 seconds
- **THEN** the Snare flag is in the Snare lane, the Kick flag is in the Kick lane, the Snare flag is left of the Kick flag, and both lanes draw the same waveform

#### Scenario: Mr24 markers have no track
- **WHEN** the workspace shows the 40 Mr24 markers and no tracks
- **THEN** the timeline shows one neutral lane with 40 neutral flags and no marker table

#### Scenario: Neutral lane follows the tracks
- **WHEN** "Snare" exists and one marker has no track
- **THEN** the Snare lane is above the neutral lane

#### Scenario: A flag shows its cue name
- **WHEN** a marker's cue name is "Hero"
- **THEN** its flag shows "Hero"

#### Scenario: Guide waveform
- **WHEN** a guide item is set
- **THEN** every visible lane draws that item's peaks behind the flags

#### Scenario: No guide item
- **WHEN** no guide item is set
- **THEN** the lanes show any flags and draw no peaks

### Requirement: The user sets the guide item
Every visible lane MUST draw the same program waveform. With no manual choice, that waveform MUST be the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. A timecode item MUST NOT be the waveform and MUST NOT be a lane. The user MUST be able to set the waveform from a selected item that is not timecode, and to clear that choice back to the automatic video.

#### Scenario: Mr24 uses the video
- **WHEN** the workspace shows the Mr24 project, the user has not chosen a program waveform, and the project contains its video item and its timecode item
- **THEN** every visible lane draws the video item's peaks and the timecode item is not drawn

#### Scenario: Set the guide from the selection
- **WHEN** a media item that is not a timecode item is selected in REAPER and the user sets it as the program waveform
- **THEN** every visible lane draws that item's peaks

#### Scenario: Timecode item is refused
- **WHEN** the timecode item is selected and the user sets it as the program waveform
- **THEN** the program waveform does not change

#### Scenario: Clear the guide
- **WHEN** the user has chosen a program waveform and then clears that choice in a project that contains a video item
- **THEN** every visible lane draws that video item's peaks

### Requirement: The playhead follows REAPER
While REAPER is playing, the playhead and the timecode readout MUST follow the play position, and the playhead MUST stay inside the visible time span. While REAPER is stopped, they MUST follow the edit cursor. The readout MUST use hours, minutes, seconds, and frames at the project frame rate, or 30 frames per second when the project has none.

#### Scenario: Playing
- **WHEN** REAPER is playing
- **THEN** the playhead and the readout match the play position, and the playhead remains visible

#### Scenario: Stopped
- **WHEN** REAPER is stopped and the edit cursor is at 1 hour
- **THEN** the playhead and the readout match that edit cursor

#### Scenario: Frame rate fallback
- **WHEN** the project frame rate is unset and the position is 1 second
- **THEN** the readout shows that second as 30 frames

### Requirement: Hiding a track hides its markers
The user MUST be able to hide or show a track from its chip or its row. Hiding a track MUST remove its lane and its flags. The track MUST remain in the list.

#### Scenario: Hide Kick
- **WHEN** the user hides "Kick"
- **THEN** the Kick lane and Kick's flags disappear, and "Kick" remains in the track list as hidden

### Requirement: The workspace regions stay visible
The workspace MUST show a track list, a timeline, and a timecode readout at the same time. The window background MUST be a dark neutral, and the text MUST be light, so a track color stays distinct from the chrome.

#### Scenario: Empty project
- **WHEN** the user opens the workspace and no tracks exist
- **THEN** the track list, timeline, and timecode readout are all visible, and the list and timeline show no tracks and no flags

### Requirement: Activating a flag selects the marker
Activating a flag MUST select that marker and move the REAPER edit cursor to that marker's time.

#### Scenario: Activate a flag
- **WHEN** the user activates the flag at 2 seconds
- **THEN** that marker is selected and the edit cursor is at 2 seconds
