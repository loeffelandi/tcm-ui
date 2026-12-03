# Spec Delta

## MODIFIED Requirements

### Requirement: The item shows the cue number and name
A cue item MUST show one line with the cue number and, when the cue has a name, the cue name. A cue with only a number MUST show the number. A cue with only a name MUST show the name. A cue with neither MUST show no line. The item notes MUST carry the cue block, and that block is what is shown when item notes are visible. The item line MUST stay the cue number and the cue name.

#### Scenario: Number and name
- **WHEN** a cue number is 4 and the cue name is hit
- **THEN** the item line is "4 hit"

#### Scenario: Number only
- **WHEN** a cue number is 4 and the cue name is empty
- **THEN** the item line is "4"

#### Scenario: Name only
- **WHEN** the cue number is empty and the cue name is hit
- **THEN** the item line is "hit"

#### Scenario: Neither number nor name
- **WHEN** the cue number and the cue name are empty
- **THEN** the item shows no line

#### Scenario: The field lines are not drawn
- **WHEN** a cue number is 4 and the cue name is hit
- **THEN** the item line is "4 hit"

#### Scenario: The notes carry the field lines
- **WHEN** a cue number is 4, the cue name is hit, and item notes are visible
- **THEN** the item line is "4 hit" and the notes show the `cue_number` and `cue_name` lines
