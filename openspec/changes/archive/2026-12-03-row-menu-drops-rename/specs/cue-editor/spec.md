# Spec Delta

## REMOVED Requirements

### Requirement: The menu renames the same cues
**Reason**: The Name cell already renames the selection. The menu field reads as a stray line.
**Migration**: Rename from the Name cell. The syntax is unchanged.

### Requirement: The menu separates its groups
**Reason**: That requirement draws a separator for a rename group. The menu no longer has one.
**Migration**: The menu draws a separator between adding a cue and Delete, and between Delete and the color controls.

## ADDED Requirements

### Requirement: The Name cell renames the selection
A cue is keyed by its marker id, and the cue list owns the edit. When more than one cue in the open project is selected and the edited cue is among them, Enter or leaving the Name cell MUST rename every selected cue. Otherwise that edit MUST change only that cue. The row menu MUST NOT show a text field, and opening it MUST NOT write a name. A selection rename is one undo named TCM Rename.

#### Scenario: One cue has no menu field
- **WHEN** one cue is selected and the user opens its menu
- **THEN** the menu does not show a text field and that cue's name is unchanged

#### Scenario: Rename from the Name cell counts up
- **WHEN** six cues are selected and the user enters "Bump 1" in the Name cell of one of them
- **THEN** the cue names in time order are "Bump 1" through "Bump 6" and the undo is TCM Rename

#### Scenario: A selection menu has no text field
- **WHEN** several cues are selected and the user opens the menu of one of them
- **THEN** the menu does not show a text field and no cue name changes

#### Scenario: A cue without a marker is skipped
- **WHEN** a rename includes a cue whose marker id is missing, nil, or negative
- **THEN** that cue is skipped, the other selected cues are renamed, and the user sees no error

#### Scenario: A name edited outside the window is what the cell shows
- **WHEN** a cue's marker name is changed outside the cue list
- **THEN** the next draw shows that name, and a later rename starts from it

#### Scenario: Another project stays
- **WHEN** cues are renamed in the open project
- **THEN** cues in another project keep their names

#### Scenario: Duplicate names stay
- **WHEN** three cues are selected and the user renames them to "Hit" from the Name cell
- **THEN** every selected cue is named "Hit"

### Requirement: The menu separates add, delete, and color
The menu MUST draw a horizontal separator between adding a cue and Delete, and between Delete and the color controls. The menu MUST NOT draw a separator for a rename group.

#### Scenario: A selection shows two separators
- **WHEN** several cues are selected and the user opens the menu of one of them
- **THEN** a separator sits between Add below and Delete, and between Delete and the color controls

## MODIFIED Requirements

### Requirement: Renumbering uses the same cues as rename
Renumber MUST apply to the same cues a rename from the Name cell of that cue would, and to no other cue.

#### Scenario: A cue outside the selection stays
- **WHEN** two cues are selected, a third cue is not, and the user renumbers from the Cue cell of one selected cue
- **THEN** the third cue number is unchanged

#### Scenario: A cue outside the selection is renumbered alone
- **WHEN** two cues are selected and the user renumbers from the Cue cell of a cue that is not selected
- **THEN** the two selected cue numbers are unchanged
