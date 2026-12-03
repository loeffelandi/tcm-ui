# Spec Delta

## ADDED Requirements

### Requirement: An executor has a color
An executor MUST have one color, stored as the folder track color. Cues of that executor that have no color of their own MUST use it.

#### Scenario: Two cues share the executor color
- **WHEN** the executor Main is green and two of its cues have no color of their own
- **THEN** both cues show green

### Requirement: A cue can have its own color
A cue MUST be able to have its own color. A cue with its own color MUST keep that color when the executor color changes. A cue with no color of its own MUST follow the executor color.

#### Scenario: The cue color wins
- **WHEN** the executor is green and the cue has its own color red
- **THEN** the cue shows red

#### Scenario: Recolor the executor
- **WHEN** a cue has no color of its own and the user changes the executor from green to blue
- **THEN** the cue shows blue

#### Scenario: An owned cue color stays
- **WHEN** a cue is red and the user changes the executor color
- **THEN** the cue stays red

### Requirement: The marker color follows the shown color
The REAPER marker color MUST be the color the cue shows. Changing the shown color MUST update that marker and MUST keep the marker id and the marker name. The option use_marker_color_as_track_id MUST stay No.

#### Scenario: Downstream sees the cue color
- **WHEN** a cue shows red
- **THEN** its marker color is red and the marker id is unchanged

#### Scenario: The track-id option stays off
- **WHEN** a marker color is written
- **THEN** use_marker_color_as_track_id is still No

### Requirement: The list shows and sets the colors
The cue list MUST show each cue's color. The user MUST be able to set the executor color and a cue's own color from the list. Setting a color MUST NOT rewrite the marker name.

#### Scenario: Set a cue color
- **WHEN** the user sets a cue's own color to red
- **THEN** the list shows red for that cue and the marker name is unchanged
