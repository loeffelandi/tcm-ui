# Spec Delta

## MODIFIED Requirements

### Requirement: The list shows and sets the colors
The Color column MUST show only that cue's own color and MUST be empty when the cue has none. The Executor column MUST show the executor color and the child track color by the split rule. The user MUST be able to set the cue color from the Color column and the executor color from the Executor column. Setting a color MUST NOT rewrite the marker name.

#### Scenario: Set a cue color
- **WHEN** the user sets a cue's own color to red
- **THEN** the Color column shows red for that cue and the marker name is unchanged

#### Scenario: An empty cue color stays empty
- **WHEN** a cue has no color of its own and its executor is green
- **THEN** the Color column is empty and the Executor cell shows that green

#### Scenario: The executor column sets the track color
- **WHEN** the user sets the Executor column of Main to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

## ADDED Requirements

### Requirement: The executor column names the track
The Executor column MUST show the executor name. When the cue sits on a child track, that name MUST be the executor, a slash, and the track name. A cue on the executor track MUST show only the executor name.

#### Scenario: A child track is named beside the executor
- **WHEN** a cue sits on "Drums" under "Main"
- **THEN** the Executor cell reads "Main/Drums"

#### Scenario: A cue on the executor track has no slash
- **WHEN** a cue sits on the "Main" track
- **THEN** the Executor cell reads "Main"

### Requirement: The executor column splits the two colors
When both the executor color and the child track's color are set, the Executor cell MUST show the executor color on the left half and the track color on the right half. When only one of those colors is set, that color MUST fill the cell. When neither is set, the cell MUST stay unfilled. A cue on the executor track MUST use that color for the whole cell. Setting the executor color from this column MUST NOT rewrite the marker name.

#### Scenario: Both colors split the cell
- **WHEN** a cue sits on "Drums" under "Main", Main is blue, and Drums is red
- **THEN** the left half of the Executor cell is blue and the right half is red

#### Scenario: Only the executor color fills the cell
- **WHEN** a cue sits on "Drums" under "Main", Main is blue, and Drums has no color
- **THEN** the Executor cell is blue across its whole width

#### Scenario: Only the track color fills the cell
- **WHEN** a cue sits on "Drums" under "Main", Drums is red, and Main has no color
- **THEN** the Executor cell is red across its whole width

#### Scenario: The executor track uses one color
- **WHEN** a cue sits on the "Main" track and Main is blue
- **THEN** the Executor cell is blue across its whole width

#### Scenario: Neither color leaves the cell empty
- **WHEN** a cue sits on "Drums" under "Main" and neither track has a color
- **THEN** the Executor cell has no color fill

#### Scenario: The column still sets the executor color
- **WHEN** the user sets the Executor cell of Main to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged
