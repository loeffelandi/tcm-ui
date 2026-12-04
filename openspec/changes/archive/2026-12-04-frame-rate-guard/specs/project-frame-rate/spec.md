# Spec Delta

## ADDED Requirements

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
