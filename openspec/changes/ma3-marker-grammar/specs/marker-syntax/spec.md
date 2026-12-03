# Spec Delta

## ADDED Requirements

### Requirement: grandMA3 pairs only count at the end
A grandMA3 marker name MUST read fade and delay only from its last whitespace-separated token when that token is two numbers joined by one slash. A token of that shape before the last token MUST stay in the cue name.

#### Scenario: A pair inside the name
- **WHEN** the marker name is `Hit 1/2`
- **THEN** the cue name is "Hit 1/2" and the fade and delay are empty

#### Scenario: A pair after the name
- **WHEN** the marker name is `5 Chorus 2/0.5`
- **THEN** the cue number is 5, the cue name is "Chorus", the fade is 2, and the delay is 0.5

#### Scenario: Two pairs
- **WHEN** the marker name is `5 Hit 1/2 2/0`
- **THEN** the cue name is "Hit 1/2", the fade is 2, and the delay is 0

#### Scenario: A pair after the executor
- **WHEN** the marker name is `5 Chorus {Lights} 2/0.5`
- **THEN** the executor is "Lights", the cue name is "Chorus", the fade is 2, and the delay is 0.5

## MODIFIED Requirements

### Requirement: grandMA3 marker names
A grandMA3 marker name MUST be written as the cue number, the cue name, `{track}`, `[cue command]`, and a trailing `fade/delay`. Empty parts MUST be omitted. When fade or delay is set and the other is empty, the empty side MUST be written as 0. When both are empty but the cue name's last token is two numbers joined by one slash, the name MUST end in `0/0` so the cue name reads back unchanged. The timecode command MUST NOT be written into a grandMA3 name.

#### Scenario: The manual example
- **WHEN** the track is Lights, the cue number is 5, the cue name is Chorus, the fade is 2, and the delay is 0.5
- **THEN** the grandMA3 name is `5 Chorus {Lights} 2/0.5`

#### Scenario: A cue command is bracketed
- **WHEN** the cue command is Top and no fade or delay is set
- **THEN** the grandMA3 name contains `[Top]` and does not contain a slash pair

#### Scenario: Only a fade is set
- **WHEN** the fade is 2 and the delay is empty
- **THEN** the grandMA3 name ends in `2/0`

#### Scenario: A name ends in a pair
- **WHEN** the cue name is "Hit 1/2" and no fade or delay is set
- **THEN** the grandMA3 name ends in `Hit 1/2 0/0`
- **AND** reading that name back gives the cue name "Hit 1/2" with empty fade and delay

#### Scenario: A pair in the middle of a name
- **WHEN** the cue name is "Hit 1/2 now" and the fade is 2
- **THEN** the grandMA3 name contains `Hit 1/2 now` and ends in `2/0`
