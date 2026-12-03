# Spec Delta

## MODIFIED Requirements

### Requirement: The executor column splits the two colors
When both colors are set, the left edge MUST be the executor color and the right edge MUST be the track color. A centered band MUST blend from the executor color to the track color and MUST leave a solid run of each color. One set color MUST fill the cell. Neither color MUST leave the cell unfilled. A cue on the executor track MUST use that color for the whole cell. Setting the executor color MUST NOT rewrite the marker name.

#### Scenario: Both colors split the cell
- **WHEN** a cue sits on "Drums" under "Main", Main is blue, and Drums is red
- **THEN** the left edge is blue, the right edge is red, a solid blue run remains on the left, a solid red run remains on the right, and the blend between them is centered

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

## ADDED Requirements

### Requirement: The split cell blends across the middle
When both the executor color and the child track's color are set, the left edge of the Executor cell MUST be the executor color and the right edge MUST be the track color. A band centered on the middle MUST blend from the executor color to the track color. Outside that band each color MUST stay solid, and the band MUST leave a solid run of each color.

#### Scenario: The edges keep their colors
- **WHEN** a cue sits on Drums under Main, Main is blue, and Drums is red
- **THEN** the left edge of the Executor cell is blue and the right edge is red

#### Scenario: The blend stays in the middle
- **WHEN** a cue sits on Drums under Main, Main is blue, and Drums is red
- **THEN** a solid blue run remains on the left, a solid red run remains on the right, and the blend between them is centered
