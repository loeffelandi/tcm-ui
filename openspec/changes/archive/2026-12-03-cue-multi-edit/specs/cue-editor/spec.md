# Spec Delta

## Purpose

Lets a selection of cues share a command, fade, delay, or a rename, with the list headings sitting on the fields they name.

## ADDED Requirements

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be Zeit, Executor, Cue, Name, Befehl, Fade, and Delay.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** the heading Zeit is in the time column, Executor is in the executor column, and Befehl is in the command column

### Requirement: Befehl is a command dropdown
The command field MUST be a dropdown whose choices are empty, Go, Goto, Top, On, Off, and Kill. Choosing a command MUST rewrite that marker in canonical order and MUST keep the marker id. The empty choice MUST clear the command.

#### Scenario: Choose Go
- **WHEN** the user chooses Go for a cue whose executor is "Main" and whose other fields are empty
- **THEN** the same marker id has the name `{Main} <Go>`

#### Scenario: Clear the command
- **WHEN** the user chooses the empty command for a cue whose marker name is `{Main} <Go>`
- **THEN** the same marker id has the name `{Main}`

### Requirement: A selection accepts one command, fade, or delay
The user MUST be able to select more than one cue. Setting the command, fade, or delay while more than one cue is selected MUST write that value onto every selected cue and MUST keep each marker id.

#### Scenario: One fade for two cues
- **WHEN** two cues are selected and the user sets the fade to 2
- **THEN** both markers include `[fade=2]` and both marker ids are unchanged

### Requirement: Rename copies a name that has no number
With no interval, a rename whose text does not end in a number MUST give every selected cue that exact cue name.

#### Scenario: Six cues named Bump
- **WHEN** six cues are selected, the interval is empty, and the user renames them to "Bump"
- **THEN** every selected cue is named "Bump"

### Requirement: Rename counts up from a trailing number
With no interval, a rename whose text ends in a whole number MUST give the selected cues that text, then the same words with the number increased by one for each following cue. The cues MUST be taken in time order.

#### Scenario: Bump 1 through Bump 6
- **WHEN** six cues are selected, the interval is empty, and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 3", "Bump 4", "Bump 5", and "Bump 6"

#### Scenario: Earlier cue gets the first number
- **WHEN** the selected cues are at 10 seconds and at 2 seconds, the interval is empty, and the user renames them to "Bump 1"
- **THEN** the cue at 2 seconds is named "Bump 1" and the cue at 10 seconds is named "Bump 2"

### Requirement: An interval without a number adds nothing
With an interval set, a rename whose text does not end in a whole number MUST give every selected cue that exact cue name.

#### Scenario: Hit with interval 2
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Hit"
- **THEN** every selected cue is named "Hit"

### Requirement: An interval repeats from the typed number
With an interval of N, a rename whose text ends in a whole number MUST start at that number, use the next N numbers, and then start at that number again. The cues MUST be taken in time order.

#### Scenario: One and two
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 1", "Bump 2", "Bump 1", and "Bump 2"

#### Scenario: Bump 3 repeats with the next number
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Bump 3"
- **THEN** the cue names in time order are "Bump 3", "Bump 4", "Bump 3", "Bump 4", "Bump 3", and "Bump 4"
