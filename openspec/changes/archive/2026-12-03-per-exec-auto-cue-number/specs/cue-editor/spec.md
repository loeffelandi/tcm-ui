# Spec Delta

## ADDED Requirements

### Requirement: A new cue takes the next free whole number
A cue created on an executor, with no numbered cue on that executor at a later time, MUST get the smallest whole number that is greater than every earlier numbered cue on that executor and is not already used there. With no earlier numbered cue, that number MUST be 1. Numbered cues on every sub-track of the executor count. A numbered cue is one whose cue number is a whole number or a decimal with at most three digits after the point. The stored text MUST have no decimal point.

#### Scenario: The first cue on Main is 1
- **WHEN** a cue is created on Main and Main has no numbered cue
- **THEN** the new cue number is 1

#### Scenario: A cue after 4 is 5
- **WHEN** Main has cue 4 and a cue is created after it
- **THEN** the new cue number is 5 and cue 4 is unchanged

#### Scenario: A cue after 2.4 is 3
- **WHEN** the last numbered cue on Main is 2.4 and a cue is created after it
- **THEN** the new cue number is 3

#### Scenario: A used whole number is skipped
- **WHEN** Main has cue 3 at 1 second and cue 2.4 at 5 seconds, and a cue is created after 2.4
- **THEN** the new cue number is 4

#### Scenario: A sub-track shares the executor
- **WHEN** Main has cue 2 on its Drums sub-track and a cue is created later on its Other sub-track
- **THEN** the new cue number is 3

#### Scenario: Another executor starts at 1
- **WHEN** Main has cue 4 and a cue is created on Wash
- **THEN** the Wash cue number is 1

#### Scenario: A non-numeric cue number is ignored
- **WHEN** the only cue on Main has cue number Hit and a cue is created after it
- **THEN** the new cue number is 1

### Requirement: A cue between two numbers takes the first free slot
A created cue between two numbered cues on the same executor MUST get the smallest free number at the coarsest step that fits strictly between the previous and next number. The steps are 1, then 0.1, then 0.01, then 0.001. The previous number is the greatest numbered value at the latest earlier time. The next number is the smallest numbered value at the earliest later time. When none fits, the cue number MUST stay empty.

#### Scenario: A whole number fits between 2 and 5
- **WHEN** Main has cue 2 and cue 5 and a cue is created between them
- **THEN** the new cue number is 3

#### Scenario: The first insert between 2 and 3 is 2.1
- **WHEN** Main has cue 2 and cue 3 and a cue is created between them
- **THEN** the new cue number is 2.1

#### Scenario: The next tenth is 2.2
- **WHEN** Main has cues 2, 2.1, and 3, and a cue is created between 2.1 and 3
- **THEN** the new cue number is 2.2

#### Scenario: A hundredth fits before 2.1
- **WHEN** Main has cues 2, 2.1, and 3, and a cue is created between 2 and 2.1
- **THEN** the new cue number is 2.01

#### Scenario: A thousandth fits before 2.01
- **WHEN** Main has cues 2, 2.01, and 3, and a cue is created between 2 and 2.01
- **THEN** the new cue number is 2.001

#### Scenario: The next thousandth is 2.002
- **WHEN** Main has cue 2 at 3.11 seconds, cue 2.001 at 3.15 seconds, cue 2.01 at 3.20 seconds, cue 2.1 at 3.29 seconds, and cue 3 at 5 seconds, and a cue is created at 3.17 seconds
- **THEN** the new cue number is 2.002

#### Scenario: No grandMA number fits before 2.001
- **WHEN** Main has cue 2 and cue 2.001 and a cue is created between them
- **THEN** the new cue number is empty

#### Scenario: The same earlier time uses its greatest number
- **WHEN** two Main cues at 2 seconds are numbered 2 and 2.5, the next numbered cue is 4, and a cue is created between those times
- **THEN** the new cue number is 3

#### Scenario: An out-of-order gap has no number
- **WHEN** the previous numbered cue is 5, the next numbered cue is 3, and a cue is created between them
- **THEN** the new cue number is empty

#### Scenario: Another executor does not block the slot
- **WHEN** Main has cues 2 and 3, Wash has cue 2.1, and a cue is created on Main between 2 and 3
- **THEN** the new cue number is 2.1

### Requirement: A new numbered cue with no name is named from the number
When a created cue receives a number and its cue name is empty, the name MUST be the word Cue, one space, and that number. A created cue that receives no number MUST keep an empty name. A whole number MUST be written with no decimal point, and trailing zeros MUST be omitted.

#### Scenario: The first cue is named Cue 1
- **WHEN** a cue is created on Main and Main has no numbered cue
- **THEN** the cue name is "Cue 1" and the marker name is `{Main} 1 Cue 1`

#### Scenario: A thousandth keeps three places
- **WHEN** the assigned number is 2.001 and the new cue has no name
- **THEN** the cue number is 2.001 and the cue name is "Cue 2.001"

#### Scenario: Trailing zeros are omitted
- **WHEN** the assigned number falls on 2.1 and the new cue has no name
- **THEN** the cue number is 2.1 and the cue name is "Cue 2.1"

#### Scenario: No number leaves the name empty
- **WHEN** a created cue stays without a number
- **THEN** the cue name is empty

### Requirement: A missing cue number shows its own warning
A cue with an empty cue number, whose command is neither Off nor Kill, MUST show the warning icon on the Cue cell while that cell is not being edited. The tooltip MUST be exactly "Cue number is missing". Off and Kill with an empty cue number MUST NOT show that icon.

#### Scenario: One empty number warns
- **WHEN** one Main cue has an empty cue number and an empty command
- **THEN** its Cue cell shows the warning icon and the tooltip is "Cue number is missing"

#### Scenario: Two empty numbers are not duplicates
- **WHEN** two Main cues both have an empty cue number and an empty command, and the user hovers either warning
- **THEN** the tooltip is "Cue number is missing"

#### Scenario: Off stays quiet
- **WHEN** a Main cue has command Off and an empty cue number
- **THEN** its Cue cell shows no warning icon

#### Scenario: Kill stays quiet
- **WHEN** a Main cue has command Kill and an empty cue number
- **THEN** its Cue cell shows no warning icon

## MODIFIED Requirements

### Requirement: A new cue does not invent cue fields
A cue created by the action MUST start with an empty command, fade, and delay. The system MUST NOT copy the new marker id into the cue number. Its cue number and cue name follow the executor numbering rules. A cue created on a track that is not inside an executor MUST keep an empty cue number and an empty cue name.

#### Scenario: Empty fields under Main
- **WHEN** the action creates a cue on a track under "Main" and Main has no numbered cue
- **THEN** the marker name is `{Main} 1 Cue 1`, the command, fade, and delay are empty, and the cue number is not the new marker id

#### Scenario: Outside an executor stays empty
- **WHEN** the action creates a cue on a track that is not inside an executor
- **THEN** the marker name is empty and the cue number is empty

### Requirement: The menu adds a cue above or below
The menu MUST offer Add above and Add below. Each MUST create one cue on the clicked cue's track, with one marker, using the executor numbering rules. Command, fade, and delay MUST be empty. Add above MUST place it halfway to the previous visible cue, or one second earlier when none is earlier. Add below MUST place it halfway to the next visible cue, or one second later. The new marker id MUST NOT be copied into the cue number. Other marker names MUST stay unchanged.

#### Scenario: Add above sits between two cues
- **WHEN** cues at 2 seconds and 8 seconds have no numbered cue number and the user adds above the cue at 8 seconds
- **THEN** a new cue is at 5 seconds on that same track, its cue number is 1, and its cue name is "Cue 1"

#### Scenario: Add below the last cue
- **WHEN** the last cue is at 8 seconds, the executor has no numbered cue, and the user adds below it
- **THEN** a new cue is at 9 seconds, its cue number is 1, and its cue name is "Cue 1"

#### Scenario: Add above takes the slot between 2 and 3
- **WHEN** one executor has cue 2 at 2 seconds and cue 3 at 8 seconds and the user adds above the cue at 8 seconds
- **THEN** the new cue is at 5 seconds, its cue number is 2.1, and its cue name is "Cue 2.1"

### Requirement: A repeated cue number shows a warning
When a cue has a non-empty cue number that appears on at least one other cue of the same executor, the Cue cell MUST show a warning icon while that cell is not being edited. An empty cue number MUST NOT count as a repeated number. Cues on another executor with the same number MUST NOT count.

#### Scenario: Same number on one executor
- **WHEN** two cues on executor Main both have cue number 1
- **THEN** each Cue cell shows the warning icon

#### Scenario: Empty is not a duplicate
- **WHEN** two cues on executor Main both have an empty cue number
- **THEN** neither tooltip says that a cue number also appears on this executor

#### Scenario: Another executor does not count
- **WHEN** a cue on Main has cue number 1 and a cue on Wash has cue number 1
- **THEN** neither Cue cell shows the warning icon for that number alone

### Requirement: The warning lists the other times
Hovering the warning icon of a repeated cue number MUST say that this cue number also appears on this executor, and MUST list every other time of a cue on the same executor with the same cue number. The hovered cue's own time MUST NOT appear. Times MUST use the same hours, minutes, seconds, and frames form as the Time column.

#### Scenario: Two other calls
- **WHEN** three Main cues at 2.000, 5.000, and 8.000 all have cue number 1, and the user hovers the warning on the cue at 5.000
- **THEN** the tooltip is "Cue number 1 also appears on this executor at 00:00:02:00 and 00:00:08:00"
