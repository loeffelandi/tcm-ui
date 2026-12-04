# Spec Delta

## ADDED Requirements

### Requirement: The toolbar offers marker export
The right end of the cue list toolbar MUST show an export control with a line icon and no label, immediately before the settings gear. Hovering it MUST show Export markers. The control MUST stay idle and MUST NOT look armed. The settings gear MUST stay the rightmost control.

#### Scenario: The export control is an icon
- **WHEN** the cue list is open
- **THEN** an icon with no label sits immediately before the settings gear, hovering it shows Export markers, and the settings gear is still the rightmost control

### Requirement: Export markers opens the save dialog
Activating the export control while the window's project is the active project MUST open REAPER's save dialog for exporting that project's markers and regions. The marker id is the key, and that project owns the markers. The control MUST NOT drop a marker because another marker has the same name.

#### Scenario: One marker opens the dialog
- **WHEN** the window's project is active, it has one marker, and the user activates the export control
- **THEN** REAPER's save dialog for exporting markers and regions opens

#### Scenario: No markers still open the dialog
- **WHEN** the window's project is active, it has no markers, and the user activates the export control
- **THEN** the same save dialog opens

#### Scenario: Many markers open one dialog
- **WHEN** the window's project is active, it has many markers, and the user activates the export control
- **THEN** one save dialog opens

#### Scenario: A repeated name is not dropped
- **WHEN** the window's project is active, two markers share a name, and the user activates the export control
- **THEN** one save dialog opens and both markers remain in the project

#### Scenario: A marker edited outside the window is still exported
- **WHEN** a marker was renamed outside the cue window, the window's project is active, and the user activates the export control
- **THEN** the save dialog opens and the marker still has that renamed name

### Requirement: The export leaves the show
Activating the export control MUST NOT change markers, items, or the selection, and MUST add no undo step. The click is a read. Cancelling the dialog MUST write no file. After the dialog closes, the control MUST be idle.

#### Scenario: Cancel writes nothing
- **WHEN** the user activates the export control and cancels the save dialog
- **THEN** no file is written, markers and items are unchanged, the selection is unchanged, no undo step is added, and the control is idle

### Requirement: Export stays on this project
While a project tab other than the one the window shows is active, activating the export control MUST NOT open the dialog and MUST NOT write a file. The existing notice that names the project the window edits MUST stay, and the control MUST NOT add a second notice.

#### Scenario: Another tab does not export
- **WHEN** another project tab is active and the user activates the export control
- **THEN** no save dialog opens, no file is written, and the only notice is the one that names the project the window edits

### Requirement: A missing export is visible
When marker export is not available, activating the control while the window's project is active MUST NOT open a dialog and MUST NOT write a file. The user MUST see the English notice "Marker export is not available." A missing export is the nil case. False and a negative id MUST NOT count as success. The project MUST stay unchanged, and the control MUST return to idle.

#### Scenario: The export action is missing
- **WHEN** the window's project is active, marker export is not available, and the user activates the export control
- **THEN** no save dialog opens, no file is written, the notice reads "Marker export is not available.", and the project is unchanged

### Requirement: A redraw does not export
Drawing the toolbar MUST NOT open the save dialog and MUST NOT write a file.

#### Scenario: A steady frame
- **WHEN** the cue list draws a frame and the user does not activate the export control
- **THEN** no save dialog opens and no file is written
