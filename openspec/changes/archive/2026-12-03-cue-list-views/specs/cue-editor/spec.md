# Spec Delta

## Purpose

Finds cues in the list, shows one executor or several at once, and follows playback with the last played cue and a countdown.

## ADDED Requirements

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
