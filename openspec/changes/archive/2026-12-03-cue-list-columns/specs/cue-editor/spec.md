# Spec Delta

## MODIFIED Requirements

### Requirement: The list shows and sets the colors
The Color column MUST show only that cue's own color and MUST be empty when the cue has none. The Executor column MUST be filled with the folder track color. The user MUST be able to set the cue color from the Color column and the executor color from the Executor column. Setting a color MUST NOT rewrite the marker name.

#### Scenario: Set a cue color
- **WHEN** the user sets a cue's own color to red
- **THEN** the Color column shows red for that cue and the marker name is unchanged

#### Scenario: An empty cue color stays empty
- **WHEN** a cue has no color of its own and its executor is green
- **THEN** the Color column is empty and the Executor column is green

#### Scenario: The executor column sets the track color
- **WHEN** the user sets the Executor column of Main to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

### Requirement: Live mode shows a running fade in Zeit
While live mode is on, a cue with a positive fade MUST show a bar in its Zeit cell from the cue time until that fade has elapsed. The bar MUST be full at the cue time and MUST show the remaining fraction of the fade after that. The bar MUST use the executor's track color when that color is set, and the loaded theme's play-cursor color when the executor has none. The cue time MUST stay readable in that cell.

#### Scenario: The fade has just started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 10 seconds
- **THEN** the Zeit cell of that cue shows a full bar and the cue time

#### Scenario: Half of the fade remains
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 12 seconds
- **THEN** the Zeit cell shows a bar at half width and the cue time

#### Scenario: The fade has ended
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 14 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: The cue has not started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 9 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: Sustain draws the bar in the accent
- **WHEN** the executor has no color, the loaded theme's play cursor is `#6CBB89`, and live mode shows a fade bar
- **THEN** the bar is `#6CBB89`

#### Scenario: Another theme does not force the bar to green
- **WHEN** the executor has no color, live mode shows a fade bar, and the loaded theme's play cursor is not `#6CBB89`
- **THEN** the bar uses that play-cursor color and is not `#6CBB89`

#### Scenario: The running bar uses the executor color
- **WHEN** the executor track color is set and live mode shows that cue's fade bar
- **THEN** the bar uses the executor track color

## ADDED Requirements

### Requirement: The user can reorder the columns
The user MUST be able to drag a column heading to another place. The selection column MUST stay first.

#### Scenario: A heading moves
- **WHEN** the user drags the Name heading to another place
- **THEN** Name sits in that place and the selection column stays first

### Requirement: A live countdown uses the executor color
While live mode shows a countdown, that text MUST use the executor's track color when the color is set.

#### Scenario: The countdown uses the executor color
- **WHEN** live mode shows a countdown and the executor track color is set
- **THEN** the countdown text uses that color

### Requirement: The selected track sets the executor color
An action on the selected track MUST set the executor color. A track inside a folder MUST set that folder's track color. The folder track MUST set its own color. A track outside a folder MUST set its own track color and MUST NOT rewrite a marker name.

#### Scenario: A child track sets the folder
- **WHEN** the selected track is "Drums" under "Main" and the user sets the color to blue
- **THEN** the Main folder track color is blue

#### Scenario: A track outside a folder keeps the markers
- **WHEN** the selected track is not an executor and the user sets its color
- **THEN** that track's color changes and every marker name stays unchanged
