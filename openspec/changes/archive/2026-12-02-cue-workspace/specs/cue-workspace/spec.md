# Spec Delta

## Purpose

The cue workspace is the window inside REAPER where tracks, the song, and markers are visible together, in the same arrangement as CuePoints.

## ADDED Requirements

### Requirement: The workspace is a dockable REAPER window
The system MUST show the workspace as a window that can dock inside REAPER beside the arrange view. Opening it MUST leave the arrange view open.

#### Scenario: Open beside the arrange view
- **WHEN** the user opens the workspace while the arrange view is open
- **THEN** the workspace is visible, it can be docked in REAPER, and the arrange view is still open

### Requirement: Four regions stay visible
The workspace MUST show a track list, a timeline, a marker table, and a timecode readout at the same time. The window background MUST be a dark neutral, and the text MUST be light, so a track color stays distinct from the chrome.

#### Scenario: Empty project
- **WHEN** the user opens the workspace and no tracks exist
- **THEN** the track list, timeline, marker table, and timecode readout are all visible, and the list and timeline show no tracks and no flags

### Requirement: A track row shows name, color, and executor
The track list MUST show each track as a row with a color swatch and the track name as the title. The executor MUST appear as secondary text on that row, and only when the track has one. A chip for the same track, in the same color and order, MUST appear with the timeline.

#### Scenario: Track with an executor
- **WHEN** track "Snare" is red and its executor is "Drums"
- **THEN** the row title is "Snare", the swatch and the chip are red, and "Drums" is secondary text

#### Scenario: Track without an executor
- **WHEN** track "Kick" has no executor
- **THEN** the row shows "Kick" and its swatch, and it shows no executor text

### Requirement: One shared timeline
The timeline MUST use one time axis and one guide waveform for every track. Each marker MUST appear as a flag on that axis. A marker that has a track MUST use that track's color. A marker with no track MUST use a neutral color and MUST still appear. The system MUST NOT draw a separate waveform lane per track.

#### Scenario: Flags from two tracks
- **WHEN** "Snare" has a marker at 2 seconds and "Kick" has a marker at 4 seconds
- **THEN** both flags lie on the same time axis, the Snare flag in Snare's color and the Kick flag in Kick's color

#### Scenario: Mr24 markers have no track
- **WHEN** the workspace shows the 40 Mr24 markers and no tracks
- **THEN** the timeline shows 40 neutral flags and the marker table shows 40 rows, each with an empty track cell

#### Scenario: Guide waveform
- **WHEN** a guide item is set
- **THEN** the timeline draws that item's peaks behind the flags

#### Scenario: No guide item
- **WHEN** no guide item is set
- **THEN** the timeline shows the ruler and any flags, and it draws no peaks

### Requirement: The user sets the guide item
The user MUST be able to set the guide item from the media item selected in REAPER, and MUST be able to clear it.

#### Scenario: Set the guide from the selection
- **WHEN** a media item is selected in REAPER and the user sets it as the guide
- **THEN** the timeline draws that item's peaks

#### Scenario: Clear the guide
- **WHEN** the user clears the guide item
- **THEN** the timeline draws no peaks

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

### Requirement: The marker table lists what is visible
The marker table MUST have the columns TIME, TRACK, LABEL, and FADE. TIME MUST use the same hours-minutes-seconds-frames form as the readout. The table MUST list only markers whose tracks are visible.

#### Scenario: One visible marker
- **WHEN** a visible track "Snare" has a marker at 2 seconds with label "hit" and fade 1.5
- **THEN** the table shows that time, "Snare", "hit", and 1.5

### Requirement: Hiding a track hides its markers
The user MUST be able to hide or show a track from its chip or its row. Hiding a track MUST remove its flags and its table rows. The track MUST remain in the list.

#### Scenario: Hide Kick
- **WHEN** the user hides "Kick"
- **THEN** Kick's flags and table rows disappear, and "Kick" remains in the track list as hidden

### Requirement: A flag and its table row select each other
Activating a flag MUST select its table row and move the REAPER edit cursor to that marker's time. Activating a table row MUST select the matching flag and move the edit cursor the same way.

#### Scenario: Activate a flag
- **WHEN** the user activates the flag at 2 seconds
- **THEN** its table row is selected and the edit cursor is at 2 seconds
