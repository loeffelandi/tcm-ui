# Spec Delta

## MODIFIED Requirements

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be Zeit, Delta, Executor, Cue, Name, Befehl, Fade, and Delay.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** the heading Zeit is in the time column, Delta is in the next column, Executor is in the executor column, and Befehl is in the command column

### Requirement: The user can choose the layout
The user MUST be able to show the visible cues as one table, as one column per executor side by side, or as one tab per executor. A column and an open tab MUST list only that executor's visible cues. Every layout's table MUST include Delta directly after Zeit. The one-table layout MUST keep the columns Zeit, Delta, Executor, Cue, Name, Befehl, Fade, and Delay.

#### Scenario: Two executors side by side
- **WHEN** the user chooses the side-by-side layout and the visible executors are "Main" and "Wash"
- **THEN** "Main" and "Wash" are shown next to each other, and each column lists only its own cues

#### Scenario: One executor in a tab
- **WHEN** the user chooses the tab layout and opens the "Wash" tab
- **THEN** the list shows the cues of "Wash" and does not show the cues of "Main"

#### Scenario: The table layout keeps the columns
- **WHEN** the user chooses the one-table layout
- **THEN** the headings Zeit, Delta, Executor, Cue, Name, Befehl, Fade, and Delay are the columns of those fields

#### Scenario: A tab still has Delta
- **WHEN** the user chooses the tab layout
- **THEN** Delta is the column immediately after Zeit

## ADDED Requirements

### Requirement: Delta is the gap to the previous cue
Cues are ordered by time, and a shared time is ordered by marker id. Delta MUST be this cue's time minus the preceding cue's time in that order. The value MUST be seconds with three decimal places and MUST NOT add a project offset. Search and the executor filter MUST NOT change the preceding cue.

#### Scenario: Two seconds later
- **WHEN** the preceding cue is at 5 seconds and this cue is at 7 seconds
- **THEN** this cue's delta is 2.000

#### Scenario: The same time
- **WHEN** two cues share the time 5 seconds
- **THEN** the cue with the greater marker id has the delta 0.000

#### Scenario: A hidden cue still counts
- **WHEN** a cue at 5 seconds is hidden by search and the next cue is at 7 seconds
- **THEN** the cue at 7 seconds shows the gap from the cue at 5 seconds

### Requirement: The first cue has an empty delta
The earliest cue MUST show an empty delta. Editing that cell MUST NOT move the cue.

#### Scenario: The first cue
- **WHEN** a cue is the earliest cue in the song
- **THEN** its delta cell is empty

#### Scenario: Editing the first delta does nothing
- **WHEN** the user types 2 into the earliest cue's delta
- **THEN** that cue stays at its time

### Requirement: Editing a delta moves that cue
Editing a later cue's delta to a number MUST move that cue item and its marker to the preceding cue's time plus that number, and MUST keep the marker id and the marker name. Other cues MUST stay at their times.

#### Scenario: Open the gap to 3 seconds
- **WHEN** the preceding cue is at 5 seconds and the user sets this cue's delta to 3
- **THEN** this cue's item and marker are at 8 seconds and the marker id and name are unchanged

#### Scenario: The following cue stays
- **WHEN** cues are at 5, 7, and 10 seconds and the user sets the middle cue's delta to 3
- **THEN** the middle cue is at 8 seconds and the cue at 10 seconds stays at 10 seconds

#### Scenario: A negative delta moves the cue earlier
- **WHEN** the preceding cue is at 5 seconds and the user sets this cue's delta to -1
- **THEN** this cue is at 4 seconds and its marker id is unchanged

#### Scenario: A selection does not share the delta
- **WHEN** two cues are selected and the user sets the delta on one of them
- **THEN** only that cue moves

### Requirement: A delta that is not a number does not move the cue
A delta that is not a number MUST leave the cue at its time.

#### Scenario: Text in the delta
- **WHEN** the user sets a cue's delta to "soon"
- **THEN** that cue stays at its time

### Requirement: Live mode keeps the delta as a gap
While live mode is on, the Delta column MUST keep showing the gap between cues. The countdown MUST stay in the Zeit column.

#### Scenario: Live mode does not replace the delta
- **WHEN** live mode is on and a cue is 2 seconds after the preceding cue
- **THEN** the Delta column shows 2.000
