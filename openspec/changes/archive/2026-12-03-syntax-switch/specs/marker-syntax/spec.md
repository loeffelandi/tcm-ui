# Spec Delta

## ADDED Requirements

### Requirement: The project chooses a marker syntax
The cue list MUST offer Syntax with the choices grandMA2 and grandMA3. The choice MUST be stored with the project. A project with no stored choice MUST be grandMA2. Opening the list MUST NOT rewrite a marker.

#### Scenario: A new project is grandMA2
- **WHEN** the project has no stored syntax and the user opens the cue list
- **THEN** Syntax shows grandMA2 and every marker name is unchanged

#### Scenario: The choice survives reopening
- **WHEN** the user sets Syntax to grandMA3 and opens the cue list again
- **THEN** Syntax shows grandMA3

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
