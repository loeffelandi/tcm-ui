# Spec Delta

## REMOVED Requirements

### Requirement: The selected track sets the executor color

**Reason**: A selected child sets that child's color. Sending it to the folder made the track action and the cue-list menu disagree.
**Migration**: The folder still sets the executor color. A child sets only that child's color and leaves markers unchanged. The picker window stays.

## ADDED Requirements

### Requirement: The selected track sets its own color
An action on the selected track MUST set that track's color. The folder track MUST set the executor color. A child track MUST set that child's color and MUST leave the folder color, the marker names, and the marker colors unchanged. A track outside a folder MUST set its own color and MUST NOT rewrite a marker name.

#### Scenario: The folder sets the executor color
- **WHEN** the selected track is the Main folder and the user sets the color to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

#### Scenario: A child sets its own color
- **WHEN** the selected track is Drums under Main and the user sets the color to red
- **THEN** the Drums track color is red, the Main folder color is unchanged, and every marker name and marker color stays unchanged

#### Scenario: A track outside a folder keeps the markers
- **WHEN** the selected track is not an executor and the user sets its color
- **THEN** that track's color changes and every marker name stays unchanged
