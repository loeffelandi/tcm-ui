# Spec Delta

## MODIFIED Requirements

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be time, delta, Executor, Cue, Name, Command, Fade, and Delay. The list MUST NOT show a Color column or a checkbox column. The time heading MUST read Time. The delta heading MUST show Δ and either `prev` or `next`, and MUST NOT be the word Delta. The command heading MUST read Command.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** Time is in the time column, the delta symbol is in the next column, Executor is in the executor column, and Command is in the command column

### Requirement: The user can choose the layout
The user MUST be able to show the visible cues as one table, as one column per executor side by side, or as one tab per executor. A column and an open tab MUST list only that executor's visible cues. Every layout's table MUST include the delta column directly after time. The one-table layout MUST keep the columns color, time, delta, Executor, Cue, Name, Command, Fade, and Delay. The time heading MUST read Time and the delta heading MUST show Δ with `prev` or `next` in every layout.

#### Scenario: Two executors side by side
- **WHEN** the user chooses the side-by-side layout and the visible executors are "Main" and "Wash"
- **THEN** "Main" and "Wash" are shown next to each other, and each column lists only its own cues

#### Scenario: One executor in a tab
- **WHEN** the user chooses the tab layout and opens the "Wash" tab
- **THEN** the list shows the cues of "Wash" and does not show the cues of "Main"

#### Scenario: The table layout keeps the columns
- **WHEN** the user chooses the one-table layout
- **THEN** the headings Color, Time, the delta symbol, Executor, Cue, Name, Command, Fade, and Delay are the columns of those fields

#### Scenario: A tab still has Delta
- **WHEN** the user chooses the tab layout
- **THEN** the delta column is immediately after Time

### Requirement: Delta is the gap to the previous cue
Cues are ordered by time, and a shared time is ordered by marker id. In prev mode, delta MUST be this cue's time minus the preceding cue's time. In next mode, delta MUST be the following cue's time minus this cue's time. The value MUST omit a leading zero unit and MUST NOT add a project offset. Search and the executor filter MUST NOT change the neighbor. Opening the list MUST start in prev mode. Switching mode MUST NOT move a cue.

#### Scenario: Two seconds later
- **WHEN** the preceding cue is at 5 seconds and this cue is at 7 seconds
- **THEN** this cue's delta is 02:00

#### Scenario: The same time
- **WHEN** two cues share the time 5 seconds
- **THEN** the cue with the greater marker id has the delta 00:00

#### Scenario: A hidden cue still counts
- **WHEN** a cue at 5 seconds is hidden by search and the next cue is at 7 seconds
- **THEN** the cue at 7 seconds shows the gap from the cue at 5 seconds

#### Scenario: Next is the following cue
- **WHEN** next mode is on, this cue is at 7 seconds, and the following cue is at 10 seconds
- **THEN** this cue's delta is 03:00

#### Scenario: Switching mode moves nothing
- **WHEN** the user switches between prev and next
- **THEN** every cue stays at its time

### Requirement: The first cue has an empty delta
In prev mode the earliest cue MUST show an empty delta while live mode is off, and while live mode is on and that cue is at or before the play position. While live mode is on and the earliest cue is after the play position, Delta MUST show the remaining time until that cue as hours, minutes, seconds, and frames with a leading minus. In next mode the latest cue MUST show an empty delta. Editing an empty delta MUST NOT move the cue.

#### Scenario: The first cue
- **WHEN** a cue is the earliest cue in the song and the mode is prev
- **THEN** its delta cell is empty

#### Scenario: The earliest cue counts down
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 1 second
- **THEN** its Delta shows -03:00

#### Scenario: The earliest cue has been reached
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 4 seconds
- **THEN** its delta cell is empty

#### Scenario: Editing the first delta does nothing
- **WHEN** the user types 2 into the earliest cue's delta while the mode is prev
- **THEN** that cue stays at its time

#### Scenario: The last cue in next mode
- **WHEN** next mode is on and a cue is the latest cue
- **THEN** its delta cell is empty and typing 2 there does not move it

### Requirement: Live mode shows the countdown
Live mode MUST be a switch. While it is on, every cue after the play position MUST show the remaining time until that cue in Delta as hours, minutes, seconds, and frames with a leading minus. Zeit MUST show that cue's time as the same clock. A cue at or before the play position MUST show its cue time in Zeit and its gap in Delta. While live mode is off, Zeit MUST show the cue time and Delta MUST show the gap. Live mode MUST NOT add a project offset. An unset frame rate MUST use 30.

#### Scenario: Two seconds remain
- **WHEN** live mode is on, the frame rate is 30, the play position is 8 seconds, and a cue is at 10.2 seconds
- **THEN** that cue's Delta shows -02:06 and its Zeit shows 00:00:10:06

#### Scenario: Every later cue counts down
- **WHEN** live mode is on, the frame rate is 30, the play position is 8 seconds, and later cues are at 10.2 seconds and 12 seconds
- **THEN** those Delta cells show -02:06 and -04:00

#### Scenario: The marked cue keeps its time
- **WHEN** live mode is on, the preceding cue is at 2 seconds, the marked cue is at 5 seconds, and the play position is 8 seconds
- **THEN** the marked cue shows 00:00:05:00 in Zeit and 03:00 in Delta

#### Scenario: A passed cue keeps its gap
- **WHEN** live mode is on, cues are at 2 seconds and 5 seconds, and the play position is 8 seconds
- **THEN** the cue at 2 seconds shows an empty Delta and the cue at 5 seconds shows 03:00

#### Scenario: Live mode is off
- **WHEN** live mode is off, the frame rate is 30, the preceding cue is at 5 seconds, and this cue is at 10.2 seconds
- **THEN** Zeit shows 00:00:10:06 and Delta shows 05:06

#### Scenario: A tab counts down too
- **WHEN** live mode is on, the tab layout is open, the frame rate is 30, the play position is 8 seconds, and a cue in that tab is at 10.2 seconds
- **THEN** that cue's Delta shows -02:06 and its Zeit shows 00:00:10:06

### Requirement: The countdown stays beside a running fade
A cue that has not reached the play position MUST keep its countdown in Delta while another cue's fade bar is showing. That cue's Zeit cell MUST show its cue time. The running cue MUST keep its cue time.

#### Scenario: The next cue still counts down
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, the play position is 12 seconds, and the next cue is at 20 seconds
- **THEN** the cue at 20 seconds shows -08:00 in Delta and 00:00:20:00 in Zeit, and the cue at 10 seconds shows its cue time

### Requirement: The delta heading states the direction
The delta heading MUST show `Δ prev` or `Δ next`. Hovering it in prev mode MUST show `Time after the previous cue`. Hovering it in next mode MUST show `Time before the next cue`. Activating the heading MUST switch the mode.

#### Scenario: Prev is labeled
- **WHEN** the cue list is open
- **THEN** the delta heading shows Δ prev, and hovering it shows Time after the previous cue

#### Scenario: Next is labeled
- **WHEN** the user activates the delta heading
- **THEN** the heading shows Δ next, and hovering it shows Time before the next cue

## ADDED Requirements

### Requirement: A duplicate cue lists other times as a clock
The duplicate-cue tooltip MUST name each other time as hours, minutes, seconds, and frames.

#### Scenario: Two other calls use the clock
- **WHEN** the other times are 2 seconds and 8 seconds
- **THEN** the tooltip includes 00:00:02:00 and 00:00:08:00
