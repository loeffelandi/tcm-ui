# Spec Delta

## MODIFIED Requirements

### Requirement: The toolbar groups its controls
The toolbar MUST separate three groups with a vertical line: search with the filter, the layout icons, and Live with Jump. It MUST NOT show a name field, Interval, or Rename.

#### Scenario: A line follows the filter
- **WHEN** the cue list is open
- **THEN** a vertical line sits between the filter and List

#### Scenario: A line follows the layout
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Tabs and Live

#### Scenario: A line follows Live
- **WHEN** the cue list is open
- **THEN** Jump follows Live in the last group and no name field follows Jump

### Requirement: The cue list toolbar stays on one row
From the left, the toolbar MUST show Search, the filter icon, List, Side by side, Tabs, Live, and Jump. The toolbar MUST NOT show Select all, Clear selection, a name field, Interval, or Rename. The settings gear MUST be the last control and MUST sit at the right edge of that row.

#### Scenario: The gear sits at the right edge
- **WHEN** the cue list is open
- **THEN** the settings gear is the rightmost control and sits at the right edge of the toolbar

#### Scenario: Rename sits with the name fields
- **WHEN** the cue list is open
- **THEN** the toolbar does not show a name field, Interval, or Rename

#### Scenario: Jump follows Live
- **WHEN** the cue list is open
- **THEN** Jump is immediately after Live

### Requirement: These views do not rewrite markers
Changing the search, the executor filter, the layout, live mode, or jump mode MUST NOT rewrite a marker name or a marker id.

#### Scenario: A search writes nothing
- **WHEN** the user searches for "hit"
- **THEN** every marker name and every marker id stays unchanged

#### Scenario: Jump mode writes nothing
- **WHEN** the user turns jump mode on
- **THEN** every marker name and every marker id stays unchanged

## ADDED Requirements

### Requirement: Jump is an icon switch
Jump MUST show its icon and the word Jump, and MUST look armed while jump mode is on. Activating it MUST toggle jump mode. The cue list MUST open with jump mode off.

#### Scenario: Jump is an icon
- **WHEN** the cue list is open and jump mode is off
- **THEN** the Jump control shows an icon and the word Jump, shows no checkbox, and is not armed

#### Scenario: Jump is the switch
- **WHEN** the user activates the Jump control
- **THEN** jump mode turns on and the control looks armed

#### Scenario: Turning Jump on stays put
- **WHEN** playback is at 8 seconds and the user turns jump mode on
- **THEN** playback stays at 8 seconds

### Requirement: Jump mode follows one cue row
While jump mode is on, a left click on a cue row MUST move the edit cursor to that cue's time and MUST seek playback there while playback is running. A click MUST jump again when that row is already selected. The click MUST still perform its selection gesture. The cue MUST stay at that time. The marker name and the marker id MUST stay unchanged. A click inside a field that is already in edit mode MUST NOT jump.

#### Scenario: A row click seeks the cue
- **WHEN** jump mode is on, playback is running, and the user clicks the row of a cue at 10 seconds
- **THEN** playback seeks to 10 seconds, that cue is selected, and the cue stays at 10 seconds

#### Scenario: A second click seeks again
- **WHEN** jump mode is on, the row of the cue at 10 seconds is already selected, playback is running, and the user clicks it again
- **THEN** playback seeks to 10 seconds and the cue stays at 10 seconds

#### Scenario: Shift-click seeks the clicked row
- **WHEN** jump mode is on, playback is running, and the user shift-clicks the row of a cue at 10 seconds
- **THEN** playback seeks to 10 seconds and the shifted range stays selected

#### Scenario: A field in edit mode stays put
- **WHEN** jump mode is on, playback is at 8 seconds, and the user clicks inside the Name field that is already in edit mode
- **THEN** playback stays at 8 seconds

### Requirement: Jump mode off leaves playback
While jump mode is off, a left click on a cue row MUST NOT move the play position and MUST NOT rewrite a marker name or a marker id.

#### Scenario: Playback stays
- **WHEN** jump mode is off, playback is at 8 seconds, and the user clicks the row of a cue at 30 seconds
- **THEN** playback stays at 8 seconds, that cue is selected, and that marker name and id stay unchanged

### Requirement: The row triangle ignores jump mode
The Jump to cue triangle MUST move the edit cursor to that cue and MUST seek playback there while playback is running, whether jump mode is on or off.

#### Scenario: The triangle jumps while jump mode is off
- **WHEN** jump mode is off and the user activates Jump to cue on a cue at 10 seconds while playback is running
- **THEN** playback seeks to 10 seconds and the cue stays at 10 seconds

#### Scenario: The triangle jumps while jump mode is on
- **WHEN** jump mode is on and the user activates Jump to cue on a cue at 4 seconds while playback is running
- **THEN** playback seeks to 4 seconds and the cue stays at 4 seconds
