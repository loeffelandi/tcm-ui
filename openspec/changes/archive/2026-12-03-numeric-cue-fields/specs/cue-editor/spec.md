# Spec Delta

## ADDED Requirements

### Requirement: A lone Cue edit accepts only a number
When only one cue is selected, or the edited cue is not selected, the Cue cell MUST accept only an empty value, a non-negative number with at most three digits after the separator, or that number with a trailing separator and no further digits. A point or a comma is the separator. Any other character, a second separator, and a fourth decimal digit MUST NOT appear.

#### Scenario: Three decimal digits stay
- **WHEN** the user types 12.345 into a lone Cue cell
- **THEN** the cell shows 12.345

#### Scenario: A comma can be typed
- **WHEN** the user types 2,5 into a lone Cue cell
- **THEN** the cell shows 2,5 while it is being edited

#### Scenario: A trailing separator can be typed
- **WHEN** the user types 2. into an empty lone Cue cell
- **THEN** the cell shows 2.

#### Scenario: A letter does not appear
- **WHEN** the user types a into an empty lone Cue cell
- **THEN** the cell stays empty

#### Scenario: A fourth decimal digit does not appear
- **WHEN** a lone Cue cell shows 1.001 and the user types another digit
- **THEN** the cell still shows 1.001

#### Scenario: A slash does not appear on one cue
- **WHEN** one cue is selected and the user types a slash into its Cue cell
- **THEN** the slash does not appear

### Requirement: A lone Cue commit stores a point
A commit of a lone Cue edit MUST store an empty value as empty. A number MUST be stored with a point, with no leading zeros, no trailing separator, and no trailing zeros. A whole number MUST have no decimal point. A commit that is not empty and not a number MUST leave the stored cue number unchanged, and the cell MUST then show that stored value.

#### Scenario: A comma is stored as a point
- **WHEN** the user commits 2,50 in a lone Cue cell
- **THEN** the stored cue number is 2.5

#### Scenario: A trailing separator stores the whole number
- **WHEN** the user commits 2. in a lone Cue cell
- **THEN** the stored cue number is 2

#### Scenario: Leading zeros are dropped
- **WHEN** the user commits 02 in a lone Cue cell
- **THEN** the stored cue number is 2

#### Scenario: A lone separator leaves the stored number
- **WHEN** the stored cue number is 4 and the user commits a lone separator
- **THEN** the stored cue number is still 4 and the cell shows 4

### Requirement: Fade and Delay accept only a number
The Fade cell and the Delay cell MUST accept only an empty value, a non-negative number with at most two digits after the separator, or that number with a trailing separator and no further digits. This MUST hold when one cue is edited and when several cues are selected. A point or a comma is the separator. Any other character, a second separator, and a third decimal digit MUST NOT appear.

#### Scenario: Two decimal digits stay in Fade
- **WHEN** the user types 1.25 into Fade
- **THEN** the cell shows 1.25

#### Scenario: A third decimal digit does not appear
- **WHEN** Fade shows 1.25 and the user types another digit
- **THEN** the cell still shows 1.25

#### Scenario: Fade rejects a letter
- **WHEN** the user types a into an empty Fade cell
- **THEN** the cell stays empty

#### Scenario: Fade rejects a minus
- **WHEN** the user types a minus into an empty Fade cell
- **THEN** the cell stays empty

#### Scenario: A second separator does not appear
- **WHEN** Fade shows 1.2 and the user types another point
- **THEN** the cell still shows 1.2

#### Scenario: Delay uses the same rule
- **WHEN** the user types 0,5 into Delay
- **THEN** the cell shows 0,5 while it is being edited

### Requirement: A fade or delay commit stores a point
A commit of Fade or Delay MUST store an empty value as empty and MUST clear that field. A number MUST be stored with a point, with no leading zeros, no trailing separator, and no trailing zeros. A whole number MUST have no decimal point. A commit that is not empty and not a number MUST leave the stored value unchanged, and the cell MUST then show that stored value. The same value MUST be written to every selected cue when several cues are selected.

#### Scenario: Fade 2,50 is stored as 2.5
- **WHEN** the user commits 2,50 in Fade on a cue whose marker name is `{Main}`
- **THEN** that marker name includes `[fade=2.5]`

#### Scenario: A whole fade has no point
- **WHEN** the user commits 2.00 in Fade on a cue whose marker name is `{Main}`
- **THEN** that marker name includes `[fade=2]`

#### Scenario: An empty fade clears it
- **WHEN** the user clears Fade on a cue whose marker name is `{Main} [fade=2]`
- **THEN** the marker name is `{Main}`

#### Scenario: asdf stays until a number replaces it
- **WHEN** Fade shows asdf and the user leaves the cell without a number
- **THEN** the stored fade is still asdf and the cell shows asdf

#### Scenario: Clearing asdf removes it
- **WHEN** Fade shows asdf and the user clears Fade
- **THEN** the stored fade is empty

#### Scenario: One delay for two cues
- **WHEN** two cues are selected and the user commits 0,5 in Delay
- **THEN** both markers include `[delay=0.5]`

### Requirement: A selection Cue edit accepts numbering syntax
When more than one cue is selected and the edited cue is among them, the Cue cell MUST accept empty or numbering syntax: a number of at most three decimal digits, an optional `x` or `X` with a whole block, and an optional slash with a step of that same form. Spaces around `x`, `X`, and the slash are part of that syntax. A trailing separator MUST be accepted while editing. A point or a comma is the separator. Any other character MUST NOT appear.

#### Scenario: A slash step can be typed
- **WHEN** four cues are selected and the user types 1/0.5 into the Cue cell
- **THEN** the cell shows 1/0.5

#### Scenario: A comma step can be typed
- **WHEN** four cues are selected and the user types 1/0,5 into the Cue cell
- **THEN** the cell shows 1/0,5 while it is being edited

#### Scenario: A block can be typed
- **WHEN** four cues are selected and the user types 5.2x2 into the Cue cell
- **THEN** the cell shows 5.2x2

#### Scenario: A letter does not appear in a selection
- **WHEN** four cues are selected and the user types H into the Cue cell
- **THEN** the cell does not show H

#### Scenario: A fourth decimal digit does not appear in a selection
- **WHEN** several cues are selected, the Cue cell shows 1.001, and the user types another digit
- **THEN** the cell still shows 1.001

### Requirement: A non-number Cue edit changes nothing
When more than one cue is selected and the edited cue is among them, a Cue edit that is not empty and is not a number or numbering syntax MUST leave every selected cue number unchanged. An empty edit MUST clear those cue numbers.

#### Scenario: Empty clears the selection
- **WHEN** four cues are selected and the user clears the Cue cell
- **THEN** every selected cue number is empty

#### Scenario: Letters leave the numbers unchanged
- **WHEN** four cues are selected, their cue numbers are 1, 2, 3, and 4, and the user types Hit
- **THEN** the cue numbers stay 1, 2, 3, and 4

## MODIFIED Requirements

### Requirement: The Cue column counts across the selection
When more than one cue is selected and the edited cue is among them, a Cue edit MUST number every selected cue from the typed syntax, including the first, in time order. A comma in a number MUST be read as a point. `X` MUST be read as `x`. The undo MUST be TCM Number. The row menu MUST NOT show Renumber.

#### Scenario: Four cues count from 1
- **WHEN** four cues are selected, the edited cue is among them, and the user types 1 into the Cue cell
- **THEN** the cue numbers in time order are 1, 2, 3, and 4

#### Scenario: Time order wins over click order
- **WHEN** the selected cues are at 10 seconds and at 2 seconds, and the user types 1 into the Cue cell of either
- **THEN** the cue at 2 seconds has cue number 1 and the cue at 10 seconds has cue number 2

#### Scenario: A slash sets the step from the cell
- **WHEN** four cues are selected and the user types 1/0.5 into the Cue cell
- **THEN** the cue numbers in time order are 1, 1.5, 2, and 2.5

#### Scenario: A comma sets the same step
- **WHEN** four cues are selected and the user types 1/0,5 into the Cue cell
- **THEN** the cue numbers in time order are 1, 1.5, 2, and 2.5

#### Scenario: A step without a block counts straight through
- **WHEN** four cues are selected and the user types 5.2/0.2 into the Cue cell
- **THEN** the cue numbers in time order are 5.2, 5.4, 5.6, and 5.8

#### Scenario: A block without a step uses 1
- **WHEN** four cues are selected and the user types 5.2x2 into the Cue cell
- **THEN** the cue numbers in time order are 5.2, 6.2, 5.2, and 6.2

#### Scenario: A capital X is the same block
- **WHEN** four cues are selected and the user types 5.2X2 into the Cue cell
- **THEN** the cue numbers in time order are 5.2, 6.2, 5.2, and 6.2

#### Scenario: A block repeats from the cell
- **WHEN** four cues are selected and the user types 11.2 x4/0.2 into the Cue cell
- **THEN** the cue numbers in time order are 11.2, 11.4, 11.6, and 11.8

#### Scenario: The row menu has no Renumber
- **WHEN** the user opens a cue menu
- **THEN** the menu does not show Renumber

## REMOVED Requirements

### Requirement: A non-number Cue edit copies the text
**Reason**: A cue number is a number. Letters are no longer copied onto every selected cue.
**Migration**: Clear the Cue cell to empty the selection. Type a number or numbering syntax to number it.
