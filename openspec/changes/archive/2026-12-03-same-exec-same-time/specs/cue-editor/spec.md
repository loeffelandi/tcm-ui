# Spec Delta

## ADDED Requirements

### Requirement: The same frame on one executor is an error
Two or more cues on one executor whose times show the same hours, minutes, seconds, and frames MUST be one error. The clock MUST use the project frame rate, and an unset rate MUST use 30. A different frame, another executor, or an empty executor MUST NOT be that error. The cues MUST stay stored and the window MUST stay open.

#### Scenario: Two cues share a frame
- **WHEN** two cues on executor Main are at 1.000 seconds and 1.020 seconds and the frame rate is 25
- **THEN** those cues are one time error at 00:00:01:00 and both cues stay stored

#### Scenario: The next frame is separate
- **WHEN** one Main cue is at 1.000 seconds, another Main cue is at 1.040 seconds, and the frame rate is 25
- **THEN** there is no time error

#### Scenario: Another executor does not count
- **WHEN** a Main cue and a Wash cue are both at 1.000 seconds
- **THEN** there is no time error

#### Scenario: An empty executor does not count
- **WHEN** two cues with an empty executor are both at 1.000 seconds
- **THEN** there is no time error

#### Scenario: Child tracks share the executor
- **WHEN** two cues on different child tracks of Main show the same clock
- **THEN** those cues are one time error

### Requirement: The toolbar shows a time clash
While at least one time error exists, the toolbar MUST show a warning control immediately left of Help. Hovering it MUST show Time clash. Help MUST stay immediately left of the settings gear, and the gear MUST stay the rightmost control. With no time error, that control MUST be absent. Search, either filter, and the layout MUST NOT hide a time error.

#### Scenario: The warning sits left of Help
- **WHEN** a time error exists and the cue list is open
- **THEN** the warning control is immediately left of Help, Help is immediately left of the settings gear, and the gear is the rightmost control

#### Scenario: No error hides the control
- **WHEN** no two cues on one executor share a frame
- **THEN** the toolbar does not show the time-clash control

#### Scenario: A hidden cue still counts
- **WHEN** search hides both cues of a time error
- **THEN** the toolbar still shows the time-clash control

### Requirement: Choosing a time clash jumps there
Opening the control MUST list each time error once, as the executor name, a space, and the clock. More than two cues on that frame MUST stay one entry. Entries MUST be in time order, and a shared time MUST be ordered by executor name. Choosing an entry MUST move the edit cursor to the earliest cue in that error and MUST seek playback there while playback is running. Every cue MUST stay at its time.

#### Scenario: Three cues are one entry
- **WHEN** three Main cues show 00:00:01:00 and the user opens the time-clash control
- **THEN** the list contains one entry, Main 00:00:01:00

#### Scenario: Two executors share a frame
- **WHEN** Wash and Main each have a time error at 00:00:02:00 and the user opens the control
- **THEN** the entries are Main 00:00:02:00 and then Wash 00:00:02:00

#### Scenario: Jump seeks the earliest cue
- **WHEN** the clashing cues are at 1.000 seconds and 1.020 seconds, playback is running, and the user chooses that entry
- **THEN** playback seeks to 1.000 seconds and both cues stay at their times
