# Spec Delta

## ADDED Requirements

### Requirement: The row menu explains the syntax
The row menu MUST show a Help menu. That menu MUST show that test 1 counts up, that test 1x2 repeats a block of names, that 11 counts by 1, that a slash sets the step, and that 11x2/0.5 and 11.2 x4/0.2 repeat a block of numbers.

#### Scenario: Help is in the row menu
- **WHEN** the user opens a cue menu
- **THEN** the menu shows Help

#### Scenario: Help shows both syntaxes
- **WHEN** the user opens Help
- **THEN** it shows test 1, test 1x2, 11x2/0.5, and 11.2 x4/0.2

### Requirement: The row menu offers renumbering
When more than one cue is selected and the clicked cue is among them, the menu MUST show a Renumber item and MUST NOT show a Step field or a Start field. Choosing Renumber MUST open a modal with one syntax field and Renumber. Otherwise the menu MUST NOT show a Renumber item. The toolbar MUST NOT show Renumber.

#### Scenario: The menu shows Renumber
- **WHEN** six cues are selected and the user opens the menu of one of them
- **THEN** the menu shows Renumber and does not show Step or Start

#### Scenario: The renumber modal is one field
- **WHEN** the user chooses Renumber
- **THEN** a modal shows one syntax field and Renumber

#### Scenario: One cue has no renumber item
- **WHEN** one cue is selected and the user opens its menu
- **THEN** the menu does not show Renumber

#### Scenario: The toolbar has no renumber control
- **WHEN** the cue list is open
- **THEN** the toolbar does not show Renumber

### Requirement: Renumber does not change a rename
A rename MUST keep its current rules. A renumber syntax MUST NOT change the names a rename writes.

#### Scenario: A renumber syntax still renames by one
- **WHEN** six cues are selected and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 3", "Bump 4", "Bump 5", and "Bump 6"

### Requirement: Renumbering uses the same cues as rename
Renumber MUST apply to the same cues as the menu syntax field, and to no other cue.

#### Scenario: A cue outside the selection stays
- **WHEN** two cues are selected, a third cue is not, and the user renumbers from the menu of one selected cue
- **THEN** the third cue number is unchanged

#### Scenario: A cue outside the selection is renumbered alone
- **WHEN** two cues are selected and the user renumbers from the menu of a cue that is not selected
- **THEN** the two selected cue numbers are unchanged

### Requirement: Renumbering follows time
Renumber MUST take its cues in time order. The syntax MUST supply the start, and the earliest cue MUST receive that start.

#### Scenario: The earlier cue receives the start
- **WHEN** the selected cues are at 10 seconds and at 2 seconds and the user renumbers them with "11"
- **THEN** the cue at 2 seconds has cue number 11 and the cue at 10 seconds has cue number 12

### Requirement: Renumbering leaves the other fields
Renumber MUST NOT change a cue name, command, fade, delay, color, or marker id.

#### Scenario: The name stays while the number counts
- **WHEN** two selected cues are named "hit" and "lamp" and the user renumbers them with "11"
- **THEN** the names are still "hit" and "lamp", the marker ids are unchanged, and the cue numbers in time order are 11 and 12

### Requirement: A plain start counts by one
A renumber whose text is a whole or decimal number MUST count by 1 from that number. A whole result MUST be written with no decimal point. Any other result MUST be written as the exact decimal sum, with trailing zeros omitted.

#### Scenario: Six cues count from 1
- **WHEN** six cues are selected and the user renumbers them with "1"
- **THEN** the cue numbers in time order are 1, 2, 3, 4, 5, and 6

### Requirement: A slash sets the step
A renumber whose text is a number, a slash, and a step of at least 0.01 MUST add that step for each following cue. A whole result MUST be written with no decimal point. Any other result MUST be written as the exact decimal sum, with trailing zeros omitted.

#### Scenario: Hundredths from 1
- **WHEN** six cues are selected and the user renumbers them with "1/0.01"
- **THEN** the cue numbers in time order are 1, 1.01, 1.02, 1.03, 1.04, and 1.05

#### Scenario: Tenths cross a whole number
- **WHEN** three cues are selected and the user renumbers them with "1.5/0.5"
- **THEN** the cue numbers in time order are 1.5, 2, and 2.5

### Requirement: An x repeats a block of steps
A renumber whose text is a start, x, a whole number N of at least 1, a slash, and a step of at least 0.01 MUST write N values spaced by that step and then start again. Spaces around the x MUST be allowed. A missing step MUST count as 1. A whole result MUST be written with no decimal point. Any other result MUST be written as the exact decimal sum, with trailing zeros omitted.

#### Scenario: Two halves from 11
- **WHEN** two cues are selected and the user renumbers them with "11x2/0.5"
- **THEN** the cue numbers in time order are 11 and 11.5

#### Scenario: Four steps from 11.2
- **WHEN** four cues are selected and the user renumbers them with "11.2 x4/0.2"
- **THEN** the cue numbers in time order are 11.2, 11.4, 11.6, and 11.8

#### Scenario: A block of four repeats
- **WHEN** six cues are selected and the user renumbers them with "11.2 x4/0.2"
- **THEN** the cue numbers in time order are 11.2, 11.4, 11.6, 11.8, 11.2, and 11.4

### Requirement: A rejected renumber syntax changes nothing
A step below 0.01, a step of zero, a negative step, or a syntax that is not a number MUST leave every selected cue number unchanged.

#### Scenario: A thousandth is rejected
- **WHEN** six cues are selected and the user renumbers them with "1/0.009"
- **THEN** every selected cue number is unchanged

#### Scenario: Zero is rejected
- **WHEN** six cues are selected and the user renumbers them with "1/0"
- **THEN** every selected cue number is unchanged

#### Scenario: A negative step is rejected
- **WHEN** six cues are selected and the user renumbers them with "1/-1"
- **THEN** every selected cue number is unchanged

#### Scenario: A word is rejected
- **WHEN** six cues are selected and the user renumbers them with "abc"
- **THEN** every selected cue number is unchanged

### Requirement: Renumbering is one undo named TCM Renumber
Pressing Renumber MUST be one undo, and that undo MUST be named TCM Renumber.

#### Scenario: One undo restores the numbers
- **WHEN** six selected cues each have cue number 4, the user renumbers them with "1", and then undoes once
- **THEN** every cue number is 4 again and that undo is named TCM Renumber

## MODIFIED Requirements

### Requirement: The menu renames the same cues
When more than one cue is selected and the clicked cue is among them, the menu MUST show one syntax field and MUST NOT show a Rename item, a Name field, or an Interval field. Enter in that field MUST rename every selected cue. Otherwise the menu MUST NOT show the syntax field.

#### Scenario: One cue has no rename fields
- **WHEN** one cue is selected and the user opens its menu
- **THEN** the menu does not show the syntax field, Rename, Name, or Interval

#### Scenario: Rename from the menu counts up
- **WHEN** six cues are selected and the user enters "Bump 1" in the syntax field
- **THEN** the cue names in time order are "Bump 1" through "Bump 6"

### Requirement: Rename copies a name that has no number
A rename whose text does not end in a whole number, and does not end in a whole number followed by x and a whole number of at least 1, MUST give every selected cue that exact cue name.

#### Scenario: Six cues named Bump
- **WHEN** six cues are selected and the user renames them to "Bump"
- **THEN** every selected cue is named "Bump"

### Requirement: Rename counts up from a trailing number
A rename whose text ends in a whole number, and does not end in x and a whole number, MUST give the selected cues that text, then the same words with the number increased by one for each following cue. The cues MUST be taken in time order.

#### Scenario: Bump 1 through Bump 6
- **WHEN** six cues are selected and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 3", "Bump 4", "Bump 5", and "Bump 6"

#### Scenario: Earlier cue gets the first number
- **WHEN** the selected cues are at 10 seconds and at 2 seconds and the user renames them to "Bump 1"
- **THEN** the cue at 2 seconds is named "Bump 1" and the cue at 10 seconds is named "Bump 2"

#### Scenario: Three names count up
- **WHEN** three cues are selected and the user renames them to "test 1"
- **THEN** the cue names in time order are "test 1", "test 2", and "test 3"

### Requirement: An interval without a number adds nothing
A rename that does not end in a whole number, and does not end in a whole number followed by x and a whole number of at least 1, MUST give every selected cue that exact cue name.

#### Scenario: Hit with interval 2
- **WHEN** six cues are selected and the user renames them to "Hit"
- **THEN** every selected cue is named "Hit"

### Requirement: An interval repeats from the typed number
A rename that ends in a whole number, x, and a whole number N of at least 1 MUST start at the first number, use the next N numbers, and then start at that number again. The cues MUST be taken in time order.

#### Scenario: One and two
- **WHEN** six cues are selected and the user renames them to "Bump 1x2"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 1", "Bump 2", "Bump 1", and "Bump 2"

#### Scenario: Bump 3 repeats with the next number
- **WHEN** six cues are selected and the user renames them to "Bump 3x2"
- **THEN** the cue names in time order are "Bump 3", "Bump 4", "Bump 3", "Bump 4", "Bump 3", and "Bump 4"

#### Scenario: Three names repeat a block of two
- **WHEN** three cues are selected and the user renames them to "test 1x2"
- **THEN** the cue names in time order are "test 1", "test 2", and "test 1"
