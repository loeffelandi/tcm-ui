# Spec Delta

## ADDED Requirements

### Requirement: An idle cue window passes REAPER shortcuts
While the cue window is focused, no text field is being edited, and no menu is open, a REAPER main shortcut MUST run in REAPER. The cue list MUST NOT use space, Enter, or the arrow keys to move between its controls.

#### Scenario: Space starts and stops playback
- **WHEN** the cue window is focused, no text field is being edited, no menu is open, and the user presses space
- **THEN** REAPER starts or stops playback and no cue field changes

#### Scenario: Arrow keys stay with REAPER
- **WHEN** the cue window is focused, no text field is being edited, no menu is open, and the user presses an arrow key
- **THEN** the cue list does not move a highlight from one control to another

### Requirement: A cue text field keeps keystrokes
While the search field or a cue cell is being edited, keystrokes MUST go to that field and MUST NOT run the REAPER shortcut for that key. Escape MUST leave the field.

#### Scenario: Space types into the search field
- **WHEN** the search field is being edited and the user presses space
- **THEN** the search text gains a space and playback does not start or stop

#### Scenario: Escape returns the next shortcut to REAPER
- **WHEN** a cue cell is being edited and the user presses Escape
- **THEN** the cell stops editing, and the next space press starts or stops playback

### Requirement: An open cue menu keeps keystrokes
While a cue-list menu is open, keystrokes MUST stay in the menu and MUST NOT run the REAPER shortcut for that key.

#### Scenario: Space does not play while a menu is open
- **WHEN** a cue-list menu is open and the user presses space
- **THEN** playback does not start or stop

### Requirement: Command-Backspace deletes the selection from the cue window
While the cue window is focused and no text field is being edited, Command-Backspace MUST start the same confirmation as the menu Delete action for the selected cues.

#### Scenario: Command-Backspace asks before it removes cues
- **WHEN** cues are selected, no text field is being edited, and the user presses Command-Backspace
- **THEN** REAPER asks whether to delete those cues
