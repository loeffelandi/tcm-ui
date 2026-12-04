# marker-syntax Specification

## Purpose

Marker syntax turns cue fields into the REAPER marker name that TimecodeMAte v2.1 reads, and reads that name back, in whatever order the parts appear.

## Requirements

### Requirement: Parse a marker name in any order
The system MUST parse a marker name into executor, cue number, cue name, cue command, fade, delay, and timecode command. Executor, timecode command, cue command, fade, and delay MUST be accepted in any order. A bare number MUST be the cue number only when it appears before the first cue-name word. A number that appears after the cue name has started MUST stay part of the cue name. A missing part MUST parse as empty.

#### Scenario: Manual example with reordered parts
- **WHEN** the marker name is `<Go> 1 {blinders}`
- **THEN** the executor is "blinders", the timecode command is Go, the cue number is 1, and the cue name, cue command, fade, and delay are empty

#### Scenario: Cue name and cue command
- **WHEN** the marker name is `smoke [Top Executor smoke]`
- **THEN** the cue name is "smoke" and the cue command is "Top Executor smoke"

#### Scenario: Decimal cue number is not the marker number
- **WHEN** the marker name is `3.5` and the marker number is 5
- **THEN** the cue number is 3.5

#### Scenario: Fade and delay allow spaces around the equals sign
- **WHEN** the marker name is `2 up [delay = 1.5]`
- **THEN** the cue number is 2, the cue name is "up", and the delay is 1.5

#### Scenario: Empty name
- **WHEN** the marker name is empty
- **THEN** every parsed field is empty

#### Scenario: Leading number in a plain name
- **WHEN** the marker name is `2 bump 1` and the marker number is 3
- **THEN** the cue number is 2, the cue name is "bump 1", and the marker number stays 3

#### Scenario: A later number stays in the cue name
- **WHEN** the marker name is `bump 1` and the marker number is 8
- **THEN** the cue number is empty and the cue name is "bump 1"

#### Scenario: Decimal cue number in a plain name
- **WHEN** the marker name is `50.5 wushh` and the marker number is 13
- **THEN** the cue number is 50.5, the cue name is "wushh", and the marker number stays 13

### Requirement: Write a canonical marker name
The system MUST write present fields in this order: `{executor}`, `<command>`, cue number, cue name, `[cue command]`, `[fade=X]`, `[delay=Y]`. Empty fields MUST be omitted. Fade and delay MUST be written without spaces around `=`. The timecode command MUST be written as Go, Goto, Top, On, Off, or Kill.

#### Scenario: Canonical form of a reordered name
- **WHEN** the parsed name is `<Go> 1 {blinders}` and the system writes it back
- **THEN** the marker name is `{blinders} <Go> 1`

#### Scenario: Fade is written without spaces
- **WHEN** the fade is 0, the executor is "Wash pos", and the cue number is 0.1
- **THEN** the marker name is `{Wash pos} 0.1 [fade=0]`

### Requirement: Timecode commands
The system MUST accept only Go, Goto, Top, On, Off, and Kill, in any letter case, and MUST store the canonical spelling. Any other command MUST be rejected and MUST leave the marker name unchanged.

#### Scenario: Off event
- **WHEN** the marker name is `<Off>`
- **THEN** the timecode command is Off and the cue number is empty

#### Scenario: Unknown command
- **WHEN** the user sets the timecode command to "Flash"
- **THEN** the system rejects the edit and the marker name stays as it was

### Requirement: Event-only commands do not invent a cue
For Top, On, Off, and Kill, the system MUST leave the cue number empty unless the user set one, and MUST NOT write the marker number into the name.

#### Scenario: Off keeps no cue number
- **WHEN** the marker number is 13, the timecode command is Off, and the user has not set a cue number
- **THEN** the written marker name is `<Off>`

### Requirement: The marker number is not a cue number
The system MUST NOT change the REAPER marker number when the cue number changes. The system MUST NOT copy the marker number into the cue number. The system MUST write a cue number only when one is set.

#### Scenario: Editing the cue number keeps the marker id
- **WHEN** marker number 5 has its cue number set to 3.5
- **THEN** the marker number is still 5 and the written name contains `3.5`

#### Scenario: Unset cue number stays empty
- **WHEN** marker number 1 is named `Hero`
- **THEN** the parsed cue number is empty, the cue name is "Hero", and the written name does not contain `1`

### Requirement: The Mr24 session reads as plain names
The system MUST parse the 40 marker names stored in `docs/Mr 24h/Mr24.RPP` as plain names. A name that starts with a number MUST yield that cue number and the remaining words as the cue name. Every other name MUST yield an empty cue number and that whole name as the cue name. The marker number MUST be ignored when choosing the cue number. Executor, cue command, fade, delay, and timecode command MUST be empty for every marker in this session.

#### Scenario: Mr24 marker list
- **WHEN** those 40 markers are parsed
- **THEN** the cue number and cue name for each marker, given as marker number, position in seconds, and name, are:
  - 1 at 1.099s, `Hero`: empty, `Hero`
  - 3 at 3.750s, `2 bump 1`: 2, `bump 1`
  - 4 at 4.156s, `3 bump 2`: 3, `bump 2`
  - 5 at 5.225s, `swush`: empty, `swush`
  - 6 at 6.533s, `Bump`: empty, `Bump`
  - 8 at 8.446s, `bump 1`: empty, `bump 1`
  - 9 at 8.657s, `bump 2`: empty, `bump 2`
  - 10 at 8.928s, `bump 3`: empty, `bump 3`
  - 11 at 9.031s, `bump 4`: empty, `bump 4`
  - 12 at 11.842s, `Pad Bump`: empty, `Pad Bump`
  - 15 at 17.572s, `13 bump 1`: 13, `bump 1`
  - 2 at 17.893s, `14 bump 2`: 14, `bump 2`
  - 7 at 18.402s, `15 bump 3`: 15, `bump 3`
  - 17 at 19.495s, `bump`: empty, `bump`
  - 18 at 20.113s, `bump r800`: empty, `bump r800`
  - 19 at 24.043s, empty name: empty, empty
  - 20 at 24.881s, empty name: empty, empty
  - 21 at 25.062s, empty name: empty, empty
  - 22 at 25.445s, empty name: empty, empty
  - 23 at 27.668s, empty name: empty, empty
  - 24 at 28.549s, empty name: empty, empty
  - 25 at 30.320s, `Move Down`: empty, `Move Down`
  - 28 at 33.152s, `reduce`: empty, `reduce`
  - 29 at 35.058s, `rolling Noise`: empty, `rolling Noise`
  - 30 at 35.824s, `wuushhhh`: empty, `wuushhhh`
  - 31 at 38.047s, `add beat`: empty, `add beat`
  - 41 at 58.481s, `reduce`: empty, `reduce`
  - 42 at 60.247s, `crash + restore`: empty, `crash + restore`
  - 43 at 72.060s, `slight roll`: empty, `slight roll`
  - 44 at 73.285s, `slight drop`: empty, `slight drop`
  - 46 at 78.453s, `restore clap`: empty, `restore clap`
  - 48 at 84.573s, `reduce`: empty, `reduce`
  - 49 at 88.893s, `build`: empty, `build`
  - 50 at 89.502s, `drop to beat`: empty, `drop to beat`
  - 13 at 92.231s, `50.5 wushh`: 50.5, `wushh`
  - 52 at 101.928s, `slight roll`: empty, `slight roll`
  - 53 at 102.449s, `slight hit`: empty, `slight hit`
  - 54 at 114.530s, `FO`: empty, `FO`
  - 55 at 118.281s, `Shining`: empty, `Shining`
  - 56 at 124.668s, `wuushhh`: empty, `wuushhh`

### Requirement: The executor is written from the track
The system MUST write `{executor}` from the marker's track when that track has an executor, and MUST omit it when the track has none.

#### Scenario: Assigned executor
- **WHEN** a marker on a track assigned to "Drums" is saved
- **THEN** the marker name contains `{Drums}`

#### Scenario: No executor
- **WHEN** a marker on a track with no executor is saved and no other fields are set
- **THEN** the marker name does not contain `{` or `}`

### Requirement: Reject text that is not valid syntax
The system MUST reject a cue command or cue name that contains a quotation mark. The system MUST reject a cue name that contains `{`, `}`, `[`, `]`, `<`, or `>`. The system MUST reject a name with more than one executor, cue number, cue command, fade, delay, or timecode command. A rejected read or edit MUST leave the stored marker name unchanged.

#### Scenario: Quotation mark in the cue command
- **WHEN** the user sets the cue command to `Go Executor "smoke"`
- **THEN** the system rejects the edit and the marker name stays as it was

#### Scenario: Two fade clauses
- **WHEN** the marker name is `1 hit [fade=1] [fade=2]`
- **THEN** the system does not apply a parse and the stored marker name stays `1 hit [fade=1] [fade=2]`

### Requirement: The project chooses a marker syntax
The cue list MUST NOT show a Syntax control. The project owns one syntax choice. A project with no stored choice MUST be grandMA2. Opening the cue list or the settings menu MUST NOT change that choice, MUST NOT rewrite a marker, and MUST add no undo step. A missing choice is not an error and the user sees no message. Another project's choice MUST stay unchanged.

#### Scenario: A new project is grandMA2
- **WHEN** the project has no stored syntax and the user opens the cue list
- **THEN** the settings menu does not show Syntax, every marker name is unchanged, and the user sees no message

#### Scenario: A new marker uses grandMA2
- **WHEN** the project has no stored syntax and a cue for the executor Lights is written with no number, name, command, fade, or delay
- **THEN** the marker name is `{Lights}`

#### Scenario: The choice survives reopening
- **WHEN** the project stores grandMA3 and the user opens the cue list again
- **THEN** the settings menu does not show Syntax and every marker name is unchanged

#### Scenario: A stored grandMA3 choice still writes grandMA3
- **WHEN** the project stores grandMA3 and a cue for the executor Lights is written with cue number 5, cue name Chorus, fade 2, and delay 0.5
- **THEN** the marker name is `5 Chorus {Lights} 2/0.5`

#### Scenario: Another project is left alone
- **WHEN** the window shows one project, another project tab is active, and the user opens the settings menu
- **THEN** neither project's syntax choice changes and no marker is rewritten

### Requirement: grandMA3 marker names
A grandMA3 marker name MUST be written as the cue number, the cue name, `{track}`, `[cue command]`, and a trailing `fade/delay`. Empty parts MUST be omitted. When fade or delay is set and the other is empty, the empty side MUST be written as 0. The timecode command MUST NOT be written into a grandMA3 name.

#### Scenario: The manual example
- **WHEN** the track is Lights, the cue number is 5, the cue name is Chorus, the fade is 2, and the delay is 0.5
- **THEN** the grandMA3 name is `5 Chorus {Lights} 2/0.5`

#### Scenario: A cue command is bracketed
- **WHEN** the cue command is Top and no fade or delay is set
- **THEN** the grandMA3 name contains `[Top]` and does not contain a slash pair

#### Scenario: Only a fade is set
- **WHEN** the fade is 2 and the delay is empty
- **THEN** the grandMA3 name ends in `2/0`

### Requirement: Switching syntax rewrites cue markers
Setting Syntax MUST rewrite each cue marker into the chosen syntax and MUST keep the marker id, the cue time, and the marker color. The executor, cue number, cue name, cue command, fade, delay, and timecode command MUST stay on the cue. A marker that is not a cue MUST keep its name. Switching back to grandMA2 MUST write the stored timecode command again.

#### Scenario: grandMA2 becomes the manual example
- **WHEN** a cue marker is `{Lights} <Go> 5 Chorus [fade=2] [delay=0.5]` and the user sets Syntax to grandMA3
- **THEN** that marker's name is `5 Chorus {Lights} 2/0.5`, its id is unchanged, and the cue command Go is still stored

#### Scenario: grandMA3 returns to grandMA2
- **WHEN** that cue is switched back to grandMA2
- **THEN** the marker name is `{Lights} <Go> 5 Chorus [fade=2] [delay=0.5]`

#### Scenario: A note marker stays
- **WHEN** a marker is not a cue and its name is Hero and the user switches syntax
- **THEN** that marker name is still Hero
