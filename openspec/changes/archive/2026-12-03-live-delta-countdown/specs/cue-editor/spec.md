# Spec Delta

## MODIFIED Requirements

### Requirement: Live mode shows the countdown
Live mode MUST be a switch. While it is on, every cue after the play position MUST show the remaining time until that cue in Delta, with one decimal place, a leading minus, and a trailing s. Zeit MUST show that cue's time with three decimal places. A cue at or before the play position MUST show its cue time in Zeit and its gap in Delta. While live mode is off, Zeit MUST show the cue time and Delta MUST show the gap. Live mode MUST NOT add a project offset.

#### Scenario: Two seconds remain
- **WHEN** live mode is on, the play position is 8 seconds, and a cue is at 10.2 seconds
- **THEN** that cue's Delta shows -2.2s and its Zeit shows 10.200

#### Scenario: Every later cue counts down
- **WHEN** live mode is on, the play position is 8 seconds, and later cues are at 10.2 seconds and 12 seconds
- **THEN** those Delta cells show -2.2s and -4.0s

#### Scenario: The marked cue keeps its time
- **WHEN** live mode is on, the preceding cue is at 2 seconds, the marked cue is at 5 seconds, and the play position is 8 seconds
- **THEN** the marked cue shows 5.000 in Zeit and 3.000 in Delta

#### Scenario: A passed cue keeps its gap
- **WHEN** live mode is on, cues are at 2 seconds and 5 seconds, and the play position is 8 seconds
- **THEN** the cue at 2 seconds shows an empty Delta and the cue at 5 seconds shows 3.000

#### Scenario: Live mode is off
- **WHEN** live mode is off, the preceding cue is at 5 seconds, and this cue is at 10.2 seconds
- **THEN** Zeit shows 10.200 and Delta shows 5.200

#### Scenario: A tab counts down too
- **WHEN** live mode is on, the tab layout is open, the play position is 8 seconds, and a cue in that tab is at 10.2 seconds
- **THEN** that cue's Delta shows -2.2s and its Zeit shows 10.200

### Requirement: Delta is the gap to the previous cue
Cues are ordered by time, and a shared time is ordered by marker id. Delta MUST be this cue's time minus the preceding cue's time in that order. The value MUST be seconds with three decimal places and MUST NOT add a project offset. Search and the executor filter MUST NOT change the preceding cue. That gap is what Delta shows while live mode is off, and while live mode is on for a cue at or before the play position.

#### Scenario: Two seconds later
- **WHEN** live mode is off, the preceding cue is at 5 seconds, and this cue is at 7 seconds
- **THEN** this cue's delta is 2.000

#### Scenario: The same time
- **WHEN** live mode is off and two cues share the time 5 seconds
- **THEN** the cue with the greater marker id has the delta 0.000

#### Scenario: A hidden cue still counts
- **WHEN** live mode is off, a cue at 5 seconds is hidden by search, and the next cue is at 7 seconds
- **THEN** the cue at 7 seconds shows the gap from the cue at 5 seconds

### Requirement: The first cue has an empty delta
The earliest cue MUST show an empty delta while live mode is off, and while live mode is on and that cue is at or before the play position. While live mode is on and the earliest cue is after the play position, Delta MUST show the remaining time until that cue. Editing that cell MUST NOT move the cue.

#### Scenario: The first cue
- **WHEN** live mode is off and a cue is the earliest cue in the song
- **THEN** its delta cell is empty

#### Scenario: The earliest cue counts down
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 1 second
- **THEN** its Delta shows -3.0s

#### Scenario: The earliest cue has been reached
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 4 seconds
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

#### Scenario: A countdown cell still takes a gap
- **WHEN** live mode is on, the preceding cue is at 5 seconds, this cue's Delta shows a countdown, and the user sets this cue's delta to 3
- **THEN** this cue's item and marker are at 8 seconds and the marker id and name are unchanged

### Requirement: A delta that is not a number does not move the cue
A delta that is not a number MUST leave the cue at its time.

#### Scenario: Text in the delta
- **WHEN** the user sets a cue's delta to "soon"
- **THEN** that cue stays at its time

#### Scenario: The countdown text is not a gap
- **WHEN** the user leaves a cue's delta as "-2.2s"
- **THEN** that cue stays at its time

### Requirement: The countdown stays beside a running fade
A cue that has not reached the play position MUST keep its countdown in Delta while another cue's fade bar is showing. That cue's Zeit cell MUST show its cue time. The running cue MUST keep its cue time.

#### Scenario: The next cue still counts down
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, the play position is 12 seconds, and the next cue is at 20 seconds
- **THEN** the cue at 20 seconds shows -8.0s in Delta and 20.000 in Zeit, and the cue at 10 seconds shows its cue time

## ADDED Requirements

### Requirement: A live Delta edit keeps the typed text
While the user is editing a Delta cell, the countdown MUST NOT replace the text in that cell.

#### Scenario: The countdown does not overwrite typing
- **WHEN** live mode is on, a Delta cell shows a countdown, and the user types into that cell
- **THEN** the cell shows the typed text

## REMOVED Requirements

### Requirement: Live mode keeps the delta as a gap
**Reason**: The countdown moves from Zeit into Delta for every cue after the play position.
**Migration**: Follow "Live mode shows the countdown" and "The first cue has an empty delta".
