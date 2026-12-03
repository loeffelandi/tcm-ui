# Spec Delta

## ADDED Requirements

### Requirement: Escape clears the cue selection
While the cue window is focused, no text field is being edited, no menu is open, and at least one cue is selected, Escape MUST clear that selection. The window owns the selection, keyed by marker id. That Escape MUST NOT run in REAPER. When no cue is selected, Escape MUST run in REAPER and the selection MUST stay empty.

#### Scenario: Escape clears every selected cue
- **WHEN** the shown cues are selected and the user presses Escape
- **THEN** no cue is selected and REAPER does not receive that Escape

#### Scenario: Escape with nothing selected runs in REAPER
- **WHEN** no cue is selected and the user presses Escape
- **THEN** no cue is selected and REAPER receives that Escape

#### Scenario: Escape leaves an edited field without clearing
- **WHEN** a cue is selected, its name is being edited, and the user presses Escape
- **THEN** the field stops editing and that cue stays selected

#### Scenario: An open menu keeps the selection
- **WHEN** a cue menu is open, cues are selected, and the user presses Escape
- **THEN** those cues stay selected

#### Scenario: An unfocused window ignores Escape
- **WHEN** the cue window is not focused, a cue is selected, and the user presses Escape
- **THEN** that cue stays selected

#### Scenario: A missing key query does nothing
- **WHEN** the window cannot query keys, a cue is selected, and the user presses Escape
- **THEN** that cue stays selected and no message is shown

### Requirement: A plain toolbar click clears the cue selection
A plain click on the toolbar row that lands on no control MUST clear the window's cue selection. A click on Search, the filter, a layout icon, Live, Jump, Time clash, Help, or Settings MUST leave the selection unchanged. A click that closes an open menu MUST leave it unchanged. Command-click and shift-click on the empty toolbar MUST leave it unchanged.

#### Scenario: The empty toolbar clears the selection
- **WHEN** cues are selected and the user plain-clicks the toolbar row between its controls
- **THEN** no cue is selected

#### Scenario: A toolbar control keeps the selection
- **WHEN** cues are selected and the user clicks Live
- **THEN** those cues stay selected

#### Scenario: Dismissing a menu keeps the selection
- **WHEN** a cue menu is open, cues are selected, and the user clicks the empty toolbar
- **THEN** those cues stay selected

#### Scenario: Command-click on the empty toolbar keeps the selection
- **WHEN** cues are selected and the user command-clicks the empty toolbar
- **THEN** those cues stay selected

### Requirement: A clear drops every selected cue
The window owns the selection, keyed by marker id. A clear MUST remove every selected id, from one through many, including an id that is not shown, a negative id, and an id whose marker was removed outside the window. Two items that share one id are one entry. A missing marker MUST NOT be recreated. The user MUST see no message. Cues in another open project MUST stay unchanged.

#### Scenario: A hidden cue is cleared too
- **WHEN** two shown cues and one cue hidden by search are selected and the user presses Escape
- **THEN** none of the three is selected

#### Scenario: A negative id is cleared quietly
- **WHEN** a selected cue's marker id is negative and the user presses Escape
- **THEN** that cue is not selected and no message is shown

#### Scenario: A deleted marker is not restored
- **WHEN** a selected cue's marker was removed outside the window and the user presses Escape
- **THEN** that cue is not selected, the marker is not recreated, and no message is shown

#### Scenario: A shared marker id is one entry
- **WHEN** two cue items share one selected marker id and the user presses Escape
- **THEN** that id is not selected and both items stay

#### Scenario: Another project stays
- **WHEN** the cue window shows one project, another project tab is open, and the user presses Escape
- **THEN** only the shown project's selection is cleared

### Requirement: A clear leaves the show untouched
Clearing the selection MUST NOT change a marker, a cue field, the play position, or the last-played mark, MUST NOT change the arrange item selection, and MUST NOT add an undo step. It MUST clear the shift-click range start. A read of the selection MUST NOT write to the project.

#### Scenario: Markers and playback stay
- **WHEN** cues are selected and the user presses Escape
- **THEN** every marker name and cue field is unchanged, the play position and the last-played mark are unchanged, and no undo step is added

#### Scenario: Arrange items stay selected
- **WHEN** arrange cue items are selected, cues in the window are selected, and the user presses Escape
- **THEN** the arrange item selection is unchanged and the window selection is empty

#### Scenario: The range start is gone
- **WHEN** the user presses Command-A and then Escape
- **THEN** the shift-click range start is clear

## MODIFIED Requirements

### Requirement: Shift-click extends the selection
Shift-click MUST select every visible cue from the range start to the clicked cue, in the order shown, and MUST keep that range selected. The range start is the cue of the last plain click, or the first shown cue after Command-A. After the selection is cleared, the next shift-click MUST select only the clicked cue. When nothing is shown, the next shift-click MUST select only the clicked cue. Shift-click MUST NOT start editing a field.

#### Scenario: Shift-click takes the rows between
- **WHEN** the user clicks the cue at 2 seconds and shift-clicks the cue at 8 seconds
- **THEN** every visible cue from 2 seconds through 8 seconds is selected

#### Scenario: Shift-click after Command-A starts at the top
- **WHEN** the user presses Command-A and then shift-clicks the third shown cue
- **THEN** the selection is the first shown cue through that third cue

#### Scenario: Shift-click after a clear selects one cue
- **WHEN** the user presses Command-A, presses Escape, and then shift-clicks a cue
- **THEN** only that cue is selected

### Requirement: An idle cue window passes REAPER shortcuts
While the cue window is focused, no text field is being edited, and no menu is open, a REAPER main shortcut MUST run in REAPER, except the Escape that clears a cue selection. The cue list MUST NOT use space, Enter, or the arrow keys to move between its controls.

#### Scenario: Space starts and stops playback
- **WHEN** the cue window is focused, no text field is being edited, no menu is open, and the user presses space
- **THEN** REAPER starts or stops playback and no cue field changes

#### Scenario: Arrow keys stay with REAPER
- **WHEN** the cue window is focused, no text field is being edited, no menu is open, and the user presses an arrow key
- **THEN** the cue list does not move a highlight from one control to another

#### Scenario: The Escape that clears a selection stays in the window
- **WHEN** a cue is selected, the window is focused, no text field is being edited, no menu is open, and the user presses Escape
- **THEN** REAPER does not receive that Escape
