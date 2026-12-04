# Spec Delta

## ADDED Requirements

### Requirement: The Cue column counts across the selection
When more than one cue is selected and the edited cue is among them, a Cue edit MUST number every selected cue from the typed syntax, including the first, in time order. The undo MUST be TCM Number. The row menu MUST NOT show Renumber.

#### Scenario: Four cues count from 1
- **WHEN** four cues are selected, the edited cue is among them, and the user types 1 into the Cue cell
- **THEN** the cue numbers in time order are 1, 2, 3, and 4

#### Scenario: Time order wins over click order
- **WHEN** the selected cues are at 10 seconds and at 2 seconds, and the user types 1 into the Cue cell of either
- **THEN** the cue at 2 seconds has cue number 1 and the cue at 10 seconds has cue number 2

#### Scenario: A slash sets the step from the cell
- **WHEN** four cues are selected and the user types 1/0.5 into the Cue cell
- **THEN** the cue numbers in time order are 1, 1.5, 2, and 2.5

#### Scenario: A step without a block counts straight through
- **WHEN** four cues are selected and the user types 5.2/0.2 into the Cue cell
- **THEN** the cue numbers in time order are 5.2, 5.4, 5.6, and 5.8

#### Scenario: A block without a step uses 1
- **WHEN** four cues are selected and the user types 5.2x2 into the Cue cell
- **THEN** the cue numbers in time order are 5.2, 6.2, 5.2, and 6.2

#### Scenario: A block repeats from the cell
- **WHEN** four cues are selected and the user types 11.2 x4/0.2 into the Cue cell
- **THEN** the cue numbers in time order are 11.2, 11.4, 11.6, and 11.8

#### Scenario: The row menu has no Renumber
- **WHEN** the user opens a cue menu
- **THEN** the menu does not show Renumber

### Requirement: A non-number Cue edit copies the text
When more than one cue is selected and the edited cue is among them, a Cue edit whose text is not a number MUST give every selected cue that exact text. An empty edit MUST clear those cue numbers.

#### Scenario: Empty clears the selection
- **WHEN** four cues are selected and the user clears the Cue cell
- **THEN** every selected cue number is empty

#### Scenario: Letters copy as typed
- **WHEN** four cues are selected and the user types Hit into the Cue cell
- **THEN** every selected cue number is Hit

### Requirement: A lone Cue edit keeps one cue
When only one cue is selected, or the edited cue is not selected, a Cue edit MUST change only that cue's number.

#### Scenario: One cue keeps its typed number
- **WHEN** one cue is selected and the user types 5 into its Cue cell
- **THEN** that cue number is 5 and no other cue number changes

### Requirement: A repeated cue number shows a warning
When a cue has a non-empty cue number that appears on at least one other cue of the same executor, the Cue cell MUST show a warning icon while that cell is not being edited. An empty cue number MUST NOT show the icon. Cues on another executor with the same number MUST NOT count.

#### Scenario: Same number on one executor
- **WHEN** two cues on executor Main both have cue number 1
- **THEN** each Cue cell shows the warning icon

#### Scenario: Empty is not a duplicate
- **WHEN** two cues on executor Main both have an empty cue number
- **THEN** neither Cue cell shows the warning icon

#### Scenario: Another executor does not count
- **WHEN** a cue on Main has cue number 1 and a cue on Wash has cue number 1
- **THEN** neither Cue cell shows the warning icon for that number alone

### Requirement: The warning lists the other times
Hovering the warning icon MUST say that this cue number also appears on this executor, and MUST list every other time of a cue on the same executor with the same cue number. The hovered cue's own time MUST NOT appear. Times MUST use the same hours, minutes, seconds, and frames form as the Time column.

#### Scenario: Two other calls
- **WHEN** three Main cues at 2.000, 5.000, and 8.000 all have cue number 1, and the user hovers the warning on the cue at 5.000
- **THEN** the tooltip is "Cue number 1 also appears on this executor at 00:00:02:00 and 00:00:08:00"
