# Spec Delta

## ADDED Requirements

### Requirement: A collapsed frame keeps the list alive
Collapsing, expanding, or clipping the cue window MUST NOT stop the deferred loop or raise an ImGui stack error. After the window is expanded again the list MUST draw the current cues.

#### Scenario: Collapse and expand
- **WHEN** the user collapses the cue window and expands it again
- **THEN** the list draws again with the current cues and no ImGui error is shown

#### Scenario: A frame that draws nothing
- **WHEN** a frame returns before it can draw the window body
- **THEN** the next frame still draws and no frame is left open

### Requirement: A frame error keeps the list recoverable
When a frame raises an error, the system MUST close the open ImGui frame, show one readable message, and draw again on the next frame. After three consecutive failed frames the system MUST stop the loop and report that the list stopped.

#### Scenario: One transient error
- **WHEN** one frame raises an error
- **THEN** the error is shown once and the following frame draws the list again

#### Scenario: Repeated errors
- **WHEN** three frames in a row raise an error
- **THEN** the loop stops and a message says that the cue list stopped

### Requirement: Undo records only real changes
An undo step MUST exist only when a user change wrote something. Entering a cell and leaving it with unchanged text MUST NOT add a step. A fade-handle drag MUST become one undo step. An edit that raises an error MUST close its undo block and MUST NOT leave a half-applied change. An action that finds nothing to change MUST NOT add a step.

#### Scenario: A cell is opened and left
- **WHEN** the user clicks into a cue cell and clicks out without changing the text
- **THEN** no undo step is added and the marker and item are not rewritten

#### Scenario: A fade handle is dragged
- **WHEN** the user drags a cue item's fade handle in the arrange
- **THEN** the whole drag is one undo step whose name is English

#### Scenario: An edit fails
- **WHEN** an edit raises an error after it began
- **THEN** the undo block is closed and the project shows no half-applied edit

#### Scenario: An action has nothing to do
- **WHEN** the new-cue, color, mode, or arrange action finds no selected track or no change
- **THEN** no undo step is added

### Requirement: A typed edit is never discarded
A text the user typed into a cue cell MUST be written, or the field MUST stay open. Leaving the field, opening another field, switching layout, tab, search, filter, or live mode, and closing the window MUST NOT drop a changed value.

#### Scenario: Click from one field into another
- **WHEN** the user types a cue name, then clicks another field of the same row
- **THEN** the cue name is written and the other field opens for editing

#### Scenario: View change while a field is open
- **WHEN** the user switches layout, tab, search, filter, or live mode while a field holds changed text
- **THEN** the changed value is written before the new view draws

#### Scenario: Close the window while a field is open
- **WHEN** the user closes the cue window while a field holds changed text
- **THEN** the changed value is written before the window closes

#### Scenario: An unchanged field
- **WHEN** the user opens a field and leaves it without changing the text
- **THEN** no write and no undo step happen

### Requirement: An unparseable time stays editable
When a Time or Delta cell holds text the parser cannot read, the field MUST stay open with that text and MUST show an English message that names the accepted form. The cue MUST NOT move and the text MUST NOT be replaced by the stored value.

#### Scenario: An invalid time
- **WHEN** the user types `99:99` into a Time cell and leaves the field
- **THEN** the cue does not move, the cell still shows `99:99`, and an English message names the accepted form

#### Scenario: A valid time after a rejection
- **WHEN** the user replaces `99:99` with a valid time and leaves the field
- **THEN** the cue moves and the message clears

### Requirement: The window edits one project
The cue window MUST edit only the REAPER project it shows, which is the project at index 0. When another project tab becomes active, the window MUST NOT change that project and MUST state which project it edits. Returning to the bound project MUST restore editing.

#### Scenario: Another project tab becomes active
- **WHEN** the user activates a different project tab while the cue window is open
- **THEN** the window shows that it edits the first project and refuses edits

#### Scenario: The bound project returns
- **WHEN** the user activates the project the window was opened in
- **THEN** the cue list edits that project again
