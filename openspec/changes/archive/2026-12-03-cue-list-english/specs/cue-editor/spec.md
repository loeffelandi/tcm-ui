# Spec Delta

## MODIFIED Requirements

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be color, time, delta, Executor, Cue, Name, Command, Fade, and Delay. The color heading MUST read Color. The time heading MUST read `Time (s)`. The delta heading MUST show Δ and either `prev` or `next`, and MUST NOT be the word Delta. The command heading MUST read Command.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** the heading Color is in the color column, Time (s) is in the time column, the delta symbol is in the next column, Executor is in the executor column, and Command is in the command column

### Requirement: The user can choose the layout
The user MUST be able to show the visible cues as one table, as one column per executor side by side, or as one tab per executor. A column and an open tab MUST list only that executor's visible cues. Every layout's table MUST include the delta column directly after time. The one-table layout MUST keep the columns color, time, delta, Executor, Cue, Name, Command, Fade, and Delay. The time heading MUST read `Time (s)` and the delta heading MUST show Δ with `prev` or `next` in every layout.

#### Scenario: Two executors side by side
- **WHEN** the user chooses the side-by-side layout and the visible executors are "Main" and "Wash"
- **THEN** "Main" and "Wash" are shown next to each other, and each column lists only its own cues

#### Scenario: One executor in a tab
- **WHEN** the user chooses the tab layout and opens the "Wash" tab
- **THEN** the list shows the cues of "Wash" and does not show the cues of "Main"

#### Scenario: The table layout keeps the columns
- **WHEN** the user chooses the one-table layout
- **THEN** the headings Color, Time (s), the delta symbol, Executor, Cue, Name, Command, Fade, and Delay are the columns of those fields

#### Scenario: A tab still has Delta
- **WHEN** the user chooses the tab layout
- **THEN** the delta column is immediately after Time (s)

### Requirement: Delta is the gap to the previous cue
Cues are ordered by time, and a shared time is ordered by marker id. In prev mode, delta MUST be this cue's time minus the preceding cue's time. In next mode, delta MUST be the following cue's time minus this cue's time. The value MUST be seconds with three decimal places and MUST NOT add a project offset. Search and the executor filter MUST NOT change the neighbor. Opening the list MUST start in prev mode. Switching mode MUST NOT move a cue.

#### Scenario: Two seconds later
- **WHEN** the preceding cue is at 5 seconds and this cue is at 7 seconds
- **THEN** this cue's delta is 2.000

#### Scenario: The same time
- **WHEN** two cues share the time 5 seconds
- **THEN** the cue with the greater marker id has the delta 0.000

#### Scenario: A hidden cue still counts
- **WHEN** a cue at 5 seconds is hidden by search and the next cue is at 7 seconds
- **THEN** the cue at 7 seconds shows the gap from the cue at 5 seconds

#### Scenario: Next is the following cue
- **WHEN** next mode is on, this cue is at 7 seconds, and the following cue is at 10 seconds
- **THEN** this cue's delta is 3.000

#### Scenario: Switching mode moves nothing
- **WHEN** the user switches between prev and next
- **THEN** every cue stays at its time

### Requirement: The first cue has an empty delta
In prev mode the earliest cue MUST show an empty delta while live mode is off, and while live mode is on and that cue is at or before the play position. While live mode is on and the earliest cue is after the play position, Delta MUST show the remaining time until that cue. In next mode the latest cue MUST show an empty delta. Editing an empty delta MUST NOT move the cue.

#### Scenario: The first cue
- **WHEN** a cue is the earliest cue in the song and the mode is prev
- **THEN** its delta cell is empty

#### Scenario: The earliest cue counts down
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 1 second
- **THEN** its Delta shows -3.0s

#### Scenario: The earliest cue has been reached
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 4 seconds
- **THEN** its delta cell is empty

#### Scenario: Editing the first delta does nothing
- **WHEN** the user types 2 into the earliest cue's delta while the mode is prev
- **THEN** that cue stays at its time

#### Scenario: The last cue in next mode
- **WHEN** next mode is on and a cue is the latest cue
- **THEN** its delta cell is empty and typing 2 there does not move it

### Requirement: Editing a delta moves that cue
In prev mode, editing a later cue's delta to a number MUST move that cue item and its marker to the preceding cue's time plus that number. In next mode, editing MUST move that cue to the following cue's time minus that number. The edit MUST keep the marker id and the marker name. The neighbor used as the anchor, and every other cue, MUST stay at their times.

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

#### Scenario: A countdown cell still takes a gap
- **WHEN** live mode is on, the preceding cue is at 5 seconds, this cue's Delta shows a countdown, and the user sets this cue's delta to 3
- **THEN** this cue's item and marker are at 8 seconds and the marker id and name are unchanged

#### Scenario: Next mode anchors on the following cue
- **WHEN** next mode is on, the following cue is at 10 seconds, and the user sets this cue's delta to 3
- **THEN** this cue is at 7 seconds and the cue at 10 seconds stays at 10 seconds

## ADDED Requirements

### Requirement: The delta heading states the direction
The delta heading MUST show `Δ prev` or `Δ next`. Hovering it in prev mode MUST show `Seconds after the previous cue`. Hovering it in next mode MUST show `Seconds before the next cue`. Activating the heading MUST switch the mode.

#### Scenario: Prev is labeled
- **WHEN** the cue list is open
- **THEN** the delta heading shows Δ prev, and hovering it shows Seconds after the previous cue

#### Scenario: Next is labeled
- **WHEN** the user activates the delta heading
- **THEN** the heading shows Δ next, and hovering it shows Seconds before the next cue

### Requirement: The cue list UI is English
Every visible label, heading, tooltip, and undo name in the cue list MUST be English.

#### Scenario: The command column is Command
- **WHEN** the cue list is open
- **THEN** the command heading is Command and the interval field is Interval

#### Scenario: The color action is English
- **WHEN** the user opens a cue color
- **THEN** the button that copies the executor color reads Match executor

#### Scenario: Undo names are English
- **WHEN** the user changes a color, a time, or a rename from the cue list
- **THEN** the undo names are TCM Color, TCM Time, and TCM Rename
