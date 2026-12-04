# project-frame-rate Specification

## Purpose

Shows the open project's frame rate on the cue list and lets the user set it to 25 or 30 frames per second.

## Requirements

### Requirement: The cue list shows the project frame rate
The cue list MUST show the open project's frame rate in the settings menu. The control MUST be labeled Framerate. The toolbar MUST NOT show it.

#### Scenario: The project is 30
- **WHEN** the project frame rate is 30 and the user opens the settings menu
- **THEN** the Framerate control shows 30

#### Scenario: The project is 25
- **WHEN** the project frame rate is 25 and the user opens the settings menu
- **THEN** the Framerate control shows 25

#### Scenario: Another rate stays visible
- **WHEN** the project frame rate is 24 and the user opens the settings menu
- **THEN** the Framerate control shows 24

#### Scenario: The toolbar has no frame rate
- **WHEN** the cue list is open and the settings menu is closed
- **THEN** the toolbar does not show Framerate

### Requirement: The user can set 25 or 30
The cue list MUST let the user set the project frame rate to 25 or to 30. Both rates MUST be non-drop. After the choice, the project MUST report that rate.

#### Scenario: Switch to 25
- **WHEN** the project frame rate is 30 and the user chooses 25
- **THEN** the project frame rate is 25 and it is not drop frame

#### Scenario: Switch to 30
- **WHEN** the project frame rate is 25 and the user chooses 30
- **THEN** the project frame rate is 30 and it is not drop frame

### Requirement: Setting the rate leaves the cues
Setting the frame rate MUST NOT move a cue, change an item length, or rewrite a marker name.

#### Scenario: A cue stays at five seconds
- **WHEN** a cue is at 5 seconds with the marker name `{Main}` and the user sets the frame rate to 25
- **THEN** that cue is still at 5 seconds and the marker name is still `{Main}`

### Requirement: A missing rate is 30
When the project reports no positive frame rate, the extension MUST set the project frame rate to 30. Opening the cue list MUST NOT replace a positive rate the project already has. The Framerate control in the settings menu MUST show the rate the project has after that.

#### Scenario: No rate becomes 30
- **WHEN** the project reports no positive frame rate and the user opens the cue list
- **THEN** the project frame rate is 30

#### Scenario: The menu shows that 30
- **WHEN** the user then opens the settings menu
- **THEN** the Framerate control shows 30

#### Scenario: An existing 25 stays
- **WHEN** the project frame rate is 25 and the user opens the cue list without choosing a rate
- **THEN** the project frame rate is still 25

### Requirement: A non-25/30 rate is flagged
When the open project's frame rate is not exactly 25 or 30, the cue window MUST show a visible warning that the timecode display uses the nearest whole rate and does not support drop-frame. The warning MUST clear when the rate becomes 25 or 30. Edits MUST stay allowed while the warning shows.

#### Scenario: 29.97 shows the warning
- **WHEN** the project frame rate is 29.97 and the cue window is open
- **THEN** a visible warning names the rounded display and the missing drop-frame support, and the clock uses 30

#### Scenario: 24 shows the warning
- **WHEN** the project frame rate is 24 and the cue window is open
- **THEN** the warning shows and the clock uses 24

#### Scenario: Switching to 25 clears it
- **WHEN** the rate is 29.97 and the user sets 25 in the settings menu
- **THEN** the warning is gone

#### Scenario: Edits stay allowed
- **WHEN** the warning shows and the user edits a cue time
- **THEN** the edit applies as usual

#### Scenario: A missing rate stays silent
- **WHEN** the project reports no positive frame rate
- **THEN** the existing rule sets 30 and no warning shows
