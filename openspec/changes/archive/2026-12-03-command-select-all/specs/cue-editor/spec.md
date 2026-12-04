# Spec Delta

## ADDED Requirements

### Requirement: Command-A selects the shown cues
While the cue window is focused, no text field is being edited, and no menu is open, Command-A MUST select every cue that window is showing and MUST leave every other cue unselected. The window owns that selection, keyed by marker id. Command-A MUST NOT change a marker, a cue field, the play position, or the last-played mark, and MUST NOT add an undo step.

#### Scenario: A filtered list selects the shown cues
- **WHEN** the list shows two of three cues and the user presses Command-A
- **THEN** those two cues are selected and the hidden cue is not

#### Scenario: Another tab stays unselected
- **WHEN** Tabs shows one executor and another executor has cues, and the user presses Command-A
- **THEN** only the open tab's cues are selected

#### Scenario: An empty list clears the selection
- **WHEN** the list shows no cues, one cue was selected, and the user presses Command-A
- **THEN** nothing is selected

#### Scenario: A second press stays selected
- **WHEN** the shown cues are already selected and the user presses Command-A again
- **THEN** those same cues stay selected

#### Scenario: A deleted marker is not restored
- **WHEN** a selected cue's marker was removed outside the window and the user presses Command-A
- **THEN** that cue is not selected and no marker is recreated

#### Scenario: A row without a marker id is skipped
- **WHEN** a shown row has no marker id and the user presses Command-A
- **THEN** that row is not selected and no message is shown

#### Scenario: A negative marker id is selected
- **WHEN** a shown cue's marker id is negative and the user presses Command-A
- **THEN** that cue is selected and no message is shown

#### Scenario: Another project is left alone
- **WHEN** the cue window shows one project and another project tab is open, and the user presses Command-A
- **THEN** only the shown project's shown cues change selection

#### Scenario: A missing key query does nothing
- **WHEN** the window cannot query keys and the user presses Command-A
- **THEN** the selection is unchanged and no message is shown

### Requirement: Command-A leaves a text field alone
While a text field in the cue window is being edited, Command-A MUST select that field's text and MUST NOT change which cues are selected.

#### Scenario: A name field keeps the cue selection
- **WHEN** one cue is selected, its name is being edited, and the user presses Command-A
- **THEN** the name text is selected and that cue stays the only selected cue

### Requirement: Command-A stays in the cue window
Command-A that selects the shown cues MUST NOT be sent to the REAPER main window. While the cue window is not focused, or a cue menu is open, Command-A MUST NOT change the cue selection.

#### Scenario: Arrange items stay as they were
- **WHEN** the cue window is focused, no text field is being edited, no menu is open, and the user presses Command-A
- **THEN** the shown cues are selected and the arrange item selection is unchanged

#### Scenario: A menu ignores Command-A
- **WHEN** a cue menu is open and the user presses Command-A
- **THEN** the cue selection is unchanged

#### Scenario: An unfocused window ignores Command-A
- **WHEN** the cue window is not focused and the user presses Command-A
- **THEN** the cue selection is unchanged

## MODIFIED Requirements

### Requirement: Shift-click extends the selection
Shift-click MUST select every visible cue from the range start to the clicked cue, in the order shown, and MUST keep that range selected. The range start is the cue of the last plain click, or the first shown cue after Command-A. When nothing is shown, the next shift-click MUST select only the clicked cue. Shift-click MUST NOT start editing a field.

#### Scenario: Shift-click takes the rows between
- **WHEN** the user clicks the cue at 2 seconds and shift-clicks the cue at 8 seconds
- **THEN** every visible cue from 2 seconds through 8 seconds is selected

#### Scenario: Shift-click after Command-A starts at the top
- **WHEN** the user presses Command-A and then shift-clicks the third shown cue
- **THEN** the selection is the first shown cue through that third cue
