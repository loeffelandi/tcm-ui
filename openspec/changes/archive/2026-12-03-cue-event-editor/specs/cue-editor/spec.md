# Spec Delta

## Purpose

Creates a cue on the selected track from a REAPER action, and edits its executor, cue, command, and fade in a list instead of the built-in region/marker manager.

## ADDED Requirements

### Requirement: The action creates a cue on the selected track
The action MUST create one cue item on the selected track at the edit cursor and MUST create one project marker for that item. The item MUST link that marker id. The item length MUST NOT be used as the fade.

#### Scenario: Drums at five seconds
- **WHEN** the selected track is "Drums" under the executor "Main", the edit cursor is at 5 seconds, and the user runs the action
- **THEN** "Drums" has a new item at 5 seconds linked to a new marker whose name is `{Main}`

#### Scenario: No selected track
- **WHEN** no track is selected and the user runs the action
- **THEN** no item is created and no marker is created

#### Scenario: A track outside an executor
- **WHEN** the selected track is not inside an executor folder and the user runs the action
- **THEN** the new item is on that track and the new marker name is empty

### Requirement: A new cue does not invent cue fields
A cue created by the action MUST start with an empty cue number, cue name, command, fade, and delay. The system MUST NOT copy the new marker id into the cue number.

#### Scenario: Empty fields under Main
- **WHEN** the action creates a cue on a track under "Main"
- **THEN** the marker name is `{Main}` and the cue number is empty

### Requirement: The cue list shows the cue fields
The system MUST show one row per cue item with the time, the executor folder name, the cue number, the cue name, the command, the fade, and the delay. The sub-track name MUST NOT appear as the executor. The list MUST open without the waveform window.

#### Scenario: Hero under Main
- **WHEN** a cue item on the "Marker" sub-track of "Main" has the cue name "Hero" and the user opens the cue list
- **THEN** that row shows the executor "Main" and the cue name "Hero", and the waveform window is not required

### Requirement: Editing a field rewrites that marker
Editing the cue number, cue name, command, fade, or delay of a row MUST rewrite that marker's name in canonical order and MUST keep the marker id. An invalid command MUST leave the stored marker name unchanged.

#### Scenario: Fade becomes 2
- **WHEN** the user sets the fade of a `{Main}` cue to 2
- **THEN** the same marker id has the name `{Main} [fade=2]`

#### Scenario: Go cue
- **WHEN** the user sets the command to Go, the cue number to 4, and the cue name to "hit" on a cue whose executor is "Main"
- **THEN** the same marker id has the name `{Main} <Go> 4 hit`

#### Scenario: Off does not invent a cue number
- **WHEN** the user sets the command to Off and leaves the cue number empty on a cue whose executor is "Main"
- **THEN** the marker name is `{Main} <Off>`

#### Scenario: A bad command is refused
- **WHEN** the user sets the command to "Bump"
- **THEN** the stored marker name is unchanged

### Requirement: Editing the time moves the item and the marker
Editing a row's time MUST move that cue item and its linked marker to the new time and MUST keep the marker id and the marker name.

#### Scenario: Move to 10 seconds
- **WHEN** the user sets a row's time to 10 seconds
- **THEN** the item and its marker are at 10 seconds and the marker id is unchanged

### Requirement: The waveform window stays parked
This change MUST NOT add the action or the cue list to the waveform window.

#### Scenario: The waveform script is untouched
- **WHEN** this change is applied
- **THEN** the waveform window script has no cue-list action and no new-cue action
