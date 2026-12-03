# cue-editor Specification

## Purpose

Creates a cue on the selected track from a REAPER action, and edits its executor, cue, command, and fade in a list instead of the built-in region/marker manager.

## Requirements

### Requirement: The action creates a cue on the selected track
The action MUST create one cue item on the selected track at the edit cursor and MUST create one project marker for that item. The item MUST link that marker id. The item length MUST NOT be used as the fade.

#### Scenario: Drums at five seconds
- **WHEN** the selected track is "Drums" under the executor "Main", the edit cursor is at 5 seconds, and the user runs the action
- **THEN** "Drums" has a new item at 5 seconds linked to a new marker whose name is `{Main}`

#### Scenario: No selected track
- **WHEN** no track is selected and the user runs the action
- **THEN** no item is created and no marker is created

#### Scenario: A track outside an executor
- **WHEN** the selected track is not inside an executor folder and the user runs the action
- **THEN** the new item is on that track and the new marker name is empty

### Requirement: A new cue does not invent cue fields
A cue created by the action MUST start with an empty cue number, cue name, command, fade, and delay. The system MUST NOT copy the new marker id into the cue number.

#### Scenario: Empty fields under Main
- **WHEN** the action creates a cue on a track under "Main"
- **THEN** the marker name is `{Main}` and the cue number is empty

### Requirement: The cue list shows the cue fields
The system MUST show one row per cue item with the time, the executor folder name, the cue number, the cue name, the command, the fade, and the delay. The sub-track name MUST NOT appear as the executor. The list MUST open without the waveform window.

#### Scenario: Hero under Main
- **WHEN** a cue item on the "Marker" sub-track of "Main" has the cue name "Hero" and the user opens the cue list
- **THEN** that row shows the executor "Main" and the cue name "Hero", and the waveform window is not required

### Requirement: Editing a field rewrites that marker
Editing the cue number, cue name, command, fade, or delay of a row MUST rewrite that marker's name in canonical order and MUST keep the marker id. An invalid command MUST leave the stored marker name unchanged.

#### Scenario: Fade becomes 2
- **WHEN** the user sets the fade of a `{Main}` cue to 2
- **THEN** the same marker id has the name `{Main} [fade=2]`

#### Scenario: Go cue
- **WHEN** the user sets the command to Go, the cue number to 4, and the cue name to "hit" on a cue whose executor is "Main"
- **THEN** the same marker id has the name `{Main} <Go> 4 hit`

#### Scenario: Off does not invent a cue number
- **WHEN** the user sets the command to Off and leaves the cue number empty on a cue whose executor is "Main"
- **THEN** the marker name is `{Main} <Off>`

#### Scenario: A bad command is refused
- **WHEN** the user sets the command to "Bump"
- **THEN** the stored marker name is unchanged

### Requirement: Editing the time moves the item and the marker
Editing a row's time MUST move that cue item and its linked marker to the new time and MUST keep the marker id and the marker name.

#### Scenario: Move to 10 seconds
- **WHEN** the user sets a row's time to 10 seconds
- **THEN** the item and its marker are at 10 seconds and the marker id is unchanged

### Requirement: The waveform window stays parked
This change MUST NOT add the action or the cue list to the waveform window.

#### Scenario: The waveform script is untouched
- **WHEN** this change is applied
- **THEN** the waveform window script has no cue-list action and no new-cue action

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be Zeit, Executor, Cue, Name, Befehl, Fade, and Delay.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** the heading Zeit is in the time column, Executor is in the executor column, and Befehl is in the command column

### Requirement: Befehl is a command dropdown
The command field MUST be a dropdown whose choices are empty, Go, Goto, Top, On, Off, and Kill. Choosing a command MUST rewrite that marker in canonical order and MUST keep the marker id. The empty choice MUST clear the command.

#### Scenario: Choose Go
- **WHEN** the user chooses Go for a cue whose executor is "Main" and whose other fields are empty
- **THEN** the same marker id has the name `{Main} <Go>`

#### Scenario: Clear the command
- **WHEN** the user chooses the empty command for a cue whose marker name is `{Main} <Go>`
- **THEN** the same marker id has the name `{Main}`

### Requirement: A selection accepts one command, fade, or delay
The user MUST be able to select more than one cue. Setting the command, fade, or delay while more than one cue is selected MUST write that value onto every selected cue and MUST keep each marker id.

#### Scenario: One fade for two cues
- **WHEN** two cues are selected and the user sets the fade to 2
- **THEN** both markers include `[fade=2]` and both marker ids are unchanged

### Requirement: Rename copies a name that has no number
With no interval, a rename whose text does not end in a number MUST give every selected cue that exact cue name.

#### Scenario: Six cues named Bump
- **WHEN** six cues are selected, the interval is empty, and the user renames them to "Bump"
- **THEN** every selected cue is named "Bump"

### Requirement: Rename counts up from a trailing number
With no interval, a rename whose text ends in a whole number MUST give the selected cues that text, then the same words with the number increased by one for each following cue. The cues MUST be taken in time order.

#### Scenario: Bump 1 through Bump 6
- **WHEN** six cues are selected, the interval is empty, and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 3", "Bump 4", "Bump 5", and "Bump 6"

#### Scenario: Earlier cue gets the first number
- **WHEN** the selected cues are at 10 seconds and at 2 seconds, the interval is empty, and the user renames them to "Bump 1"
- **THEN** the cue at 2 seconds is named "Bump 1" and the cue at 10 seconds is named "Bump 2"

### Requirement: An interval without a number adds nothing
With an interval set, a rename whose text does not end in a whole number MUST give every selected cue that exact cue name.

#### Scenario: Hit with interval 2
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Hit"
- **THEN** every selected cue is named "Hit"

### Requirement: An interval repeats from the typed number
With an interval of N, a rename whose text ends in a whole number MUST start at that number, use the next N numbers, and then start at that number again. The cues MUST be taken in time order.

#### Scenario: One and two
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 1", "Bump 2", "Bump 1", and "Bump 2"

#### Scenario: Bump 3 repeats with the next number
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Bump 3"
- **THEN** the cue names in time order are "Bump 3", "Bump 4", "Bump 3", "Bump 4", "Bump 3", and "Bump 4"

### Requirement: Search narrows the list
The cue list MUST offer a search. A cue MUST stay visible when its cue number, cue name, or command contains the search text, ignoring case. An empty search MUST NOT hide a cue by itself. The matching text MUST be highlighted in the field that matched.

#### Scenario: The name matches
- **WHEN** the list contains a cue named "hit" and the user searches for "hi"
- **THEN** that cue stays visible and the matching part of the name is highlighted

#### Scenario: An empty search shows the cues
- **WHEN** the search text is empty
- **THEN** the search hides no cue

### Requirement: The list can filter to the selected executor
The cue list MUST be able to show only the executor of the track selected in REAPER. The executor of a track inside a folder MUST be that folder. While the filter is off, or the selected track is not inside an executor, every executor MUST stay visible.

#### Scenario: Drums selects Main
- **WHEN** the filter is on and the selected track is "Drums" under "Main"
- **THEN** the list shows cues of "Main" and hides cues of other executors

#### Scenario: The filter is off
- **WHEN** the filter is off
- **THEN** cues of every executor stay visible

### Requirement: The user can choose the layout
The user MUST be able to show the visible cues as one table, as one column per executor side by side, or as one tab per executor. A column and an open tab MUST list only that executor's visible cues. The one-table layout MUST keep the columns Zeit, Executor, Cue, Name, Befehl, Fade, and Delay.

#### Scenario: Two executors side by side
- **WHEN** the user chooses the side-by-side layout and the visible executors are "Main" and "Wash"
- **THEN** "Main" and "Wash" are shown next to each other, and each column lists only its own cues

#### Scenario: One executor in a tab
- **WHEN** the user chooses the tab layout and opens the "Wash" tab
- **THEN** the list shows the cues of "Wash" and does not show the cues of "Main"

#### Scenario: The table layout keeps the columns
- **WHEN** the user chooses the one-table layout
- **THEN** the headings Zeit, Executor, Cue, Name, Befehl, Fade, and Delay are the columns of those fields

### Requirement: The last played cue is marked
The cue list MUST mark the cue with the latest time at or before the play position. A cue after the play position MUST NOT be marked. When every cue is after the play position, no cue is marked. The mark MUST stay separate from the checkbox selection.

#### Scenario: The play position is between two cues
- **WHEN** one cue is at 2 seconds, another cue is at 10 seconds, and the play position is 5 seconds
- **THEN** the cue at 2 seconds is marked and the cue at 10 seconds is not

#### Scenario: Playback has not reached a cue
- **WHEN** every cue is after the play position
- **THEN** no cue is marked

### Requirement: Live mode shows the countdown
Live mode MUST be a switch. While it is on, a cue after the play position MUST show the remaining time until that cue, with one decimal place and a leading minus. The marked cue MUST keep showing its cue time. While live mode is off, a cue MUST show its cue time. Live mode MUST NOT add a project offset.

#### Scenario: Two seconds remain
- **WHEN** live mode is on, the play position is 8 seconds, and a cue is at 10.2 seconds
- **THEN** that cue shows -2.2s

#### Scenario: The marked cue keeps its time
- **WHEN** live mode is on and the marked cue is at 5 seconds
- **THEN** that row shows the cue time and does not show a countdown

#### Scenario: Live mode is off
- **WHEN** live mode is off and a cue is after the play position
- **THEN** that row shows the cue time

### Requirement: Live mode keeps the marked cue in view
While live mode is on and a cue is marked, the list MUST keep that cue visible.

#### Scenario: The marked cue moves on
- **WHEN** live mode is on and the marked cue changes to a cue that was outside the visible part of the list
- **THEN** that cue is shown

### Requirement: The list can select and clear the visible cues
The cue list MUST offer select all and deselect all. Select all MUST select exactly the cues that are visible. Deselect all MUST clear every checkbox. Select all and deselect all MUST NOT change the last-played mark or a marker.

#### Scenario: Select all takes the visible cues
- **WHEN** the search shows two cues, other cues are hidden, and the user chooses select all
- **THEN** those two cues are selected and the hidden cues are not selected

#### Scenario: Deselect all clears the checkboxes
- **WHEN** three cues are selected and the user chooses deselect all
- **THEN** no cue is selected

#### Scenario: Select all writes nothing
- **WHEN** the user chooses select all
- **THEN** every marker name and every marker id stays unchanged

### Requirement: These views do not rewrite markers
Changing the search, the executor filter, the layout, or live mode MUST NOT rewrite a marker name or a marker id.

#### Scenario: A search writes nothing
- **WHEN** the user searches for "hit"
- **THEN** every marker name and every marker id stays unchanged
