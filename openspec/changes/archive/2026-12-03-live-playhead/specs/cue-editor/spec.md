# Spec Delta

## MODIFIED Requirements

### Requirement: A live countdown uses the executor color
While live mode shows a countdown, the Delta cell MUST show a bar that fills from the right. The bar MUST use the cue's track color, or the executor color when the track has none. The countdown text MUST use the normal text color.

#### Scenario: The countdown uses the executor color
- **WHEN** live mode shows a countdown and the track has no color and the executor color is set
- **THEN** the bar uses the executor color and the countdown text uses the normal text color

## ADDED Requirements

### Requirement: Executor headers show the executor color
Side by side and Tabs MUST show a Track column and MUST NOT show the executor name in that column. The cell MUST name only the child track and MUST use only the track color. Each executor header MUST use that executor's color. In side by side the header MUST fill the column width. A tab MUST use its executor's color.

#### Scenario: Side by side fills the header
- **WHEN** the layout is side by side and an executor has a color
- **THEN** that column's header is filled with the executor color across its width and the table shows the child track without the executor name

#### Scenario: A tab uses the executor color
- **WHEN** the layout is tabs and an executor has a color
- **THEN** that tab uses the executor color and the table shows the child track without the executor name

### Requirement: A row jumps to its cue
Every cue row MUST start with a Jump to cue triangle. Activating it MUST move the edit cursor to that cue's time and MUST seek playback there while playback is running. The cue itself MUST stay where it is. The triangle on the last played cue MUST use the playhead color. Every other triangle MUST keep the idle color.

#### Scenario: Jump seeks the cue
- **WHEN** the user activates Jump to cue on a cue at 10 seconds while playback is running
- **THEN** playback seeks to 10 seconds and the cue stays at 10 seconds

#### Scenario: The last played triangle takes the playhead color
- **WHEN** a cue is the last played cue
- **THEN** its Jump to cue triangle uses the playhead color and the other triangles do not



### Requirement: A passed cue is muted
While live mode is on, a cue before the play position that is not the current cue MUST draw its text in the muted color. The current cue and later cues MUST keep the normal text color.

#### Scenario: An earlier cue is muted
- **WHEN** live mode is on, one cue is before the play position, and a later cue is the current cue
- **THEN** the earlier cue's text is muted and the current cue's text is not

### Requirement: The current cue is distinct from the selection
The last played cue MUST be drawn as a frame around its row in the playhead color. The row MUST NOT be filled with the playhead color. A selected row MUST keep the selection color. The Time cell and the Delta cell of the last played cue MUST use the play color whether or not live mode is on. A cue color MUST start at the Cue column and MUST NOT tint Time, Delta, or Executor.

#### Scenario: The playhead is not the selection
- **WHEN** the play cursor color is the same as the selection color and that cue is the last played cue
- **THEN** the row is outlined in a color that is not the selection color and the row fill is not the playhead color

#### Scenario: Live mode marks time and delta
- **WHEN** live mode is on and a colored cue is the last played cue
- **THEN** its Time and Delta cells use the play color and its Cue cell keeps the cue color

#### Scenario: Time and delta stay marked with live mode off
- **WHEN** live mode is off and a cue is the last played cue
- **THEN** its Time and Delta cells use the play color
