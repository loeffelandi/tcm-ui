# Spec Delta

## MODIFIED Requirements

### Requirement: A right-click colors the row
A right-click on a cue MUST open one menu. The menu MUST show Color and MUST NOT show a color wheel or a Clear control. Choosing Color MUST open the Color modal and MUST NOT write a color. The color MUST tint every cell of that row except the Executor column. While the row is selected, the Name cell MUST show the same selection highlight as the Cue cell. Clearing the color from the Color modal MUST remove that tint. Setting or clearing the color MUST NOT rewrite the marker name.

#### Scenario: The menu shows Color
- **WHEN** the user right-clicks a cue
- **THEN** the menu shows Color and does not show a color wheel or Clear

#### Scenario: The row takes the cue color
- **WHEN** the user sets a cue's color to red from its Color modal
- **THEN** that row is tinted red, the Executor cell is not tinted red, and the marker name is unchanged

#### Scenario: A selected Name cell shows the highlight
- **WHEN** a cue's row is tinted red and that cue is selected
- **THEN** the Name cell shows the same selection highlight as the Cue cell

#### Scenario: An unselected Name cell shows the cue color
- **WHEN** a cue's row is tinted red and that cue is not selected
- **THEN** the Name cell is tinted red

#### Scenario: Clearing the color removes the tint
- **WHEN** a cue's row is tinted and the user clears the color from its Color modal
- **THEN** the row has no cue tint and the marker name is unchanged

### Requirement: A selection shares one color
When the clicked cue is selected and more than one cue is selected, the Color modal MUST apply to every selected cue in the open project. When the clicked cue is not selected, the Color modal MUST apply only to that cue. Those cues are fixed when Color is chosen.

#### Scenario: Three selected cues take one color
- **WHEN** three cues are selected and the user sets red from the Color modal of one of them
- **THEN** all three rows are tinted red

#### Scenario: A selected Name cell does not stay red
- **WHEN** three cues are tinted red and stay selected
- **THEN** each Name cell shows the selection highlight

#### Scenario: A cue outside the selection is colored alone
- **WHEN** two cues are selected and the user sets blue from the Color modal of a cue that is not selected
- **THEN** only that cue's row is tinted blue and the two selected cues are unchanged

#### Scenario: A later selection change stays out
- **WHEN** the Color modal is open for one cue and the user selects other cues before setting red
- **THEN** only the cue the modal was opened for is tinted red

## ADDED Requirements

### Requirement: The Color modal shows the old and the new color
A cue is keyed by its marker id, and the cue list owns that cue's color. The modal is closed or open. Choosing Color opens it. Closing it returns it to closed. Opening it MUST NOT write. Old is that cue's own color when the modal opens and stays fixed while it is open. New starts equal to Old.

#### Scenario: Old and New start on the cue color
- **WHEN** a cue's own color is red and the user opens its Color modal
- **THEN** Old and New both show red, and the cue stays red

#### Scenario: No own color starts empty
- **WHEN** a cue has no color of its own and the user opens its Color modal
- **THEN** Old and New are empty, not black, and not the executor color

#### Scenario: The first change writes New
- **WHEN** Old is red and the user chooses blue in the open modal
- **THEN** New shows blue, the cue's own color is blue, and Old still shows red

#### Scenario: Closing without a change writes nothing
- **WHEN** the user opens the Color modal and closes it without choosing a color
- **THEN** the cue's own color is unchanged

#### Scenario: A color edited outside stays out of Old
- **WHEN** the modal is open and the marker color is changed outside the cue list
- **THEN** Old stays the color from when the modal opened

#### Scenario: The modal has no number fields
- **WHEN** the Color modal is open
- **THEN** it does not show red, green, and blue number fields

### Requirement: One color drag is one undo
A picker change while the modal is open MUST be one undo named TCM Color. That undo MUST end when the modal closes. Clear MUST end that undo when one is open, write no own color as its own TCM Color undo, and leave the modal open. Opening the menu MUST NOT write.

#### Scenario: A drag is one undo
- **WHEN** the user sets blue and then green in one open modal and then closes it
- **THEN** one undo named TCM Color restores the color from before that modal

#### Scenario: Clear is its own undo
- **WHEN** the user sets blue in the modal and then clears it
- **THEN** New is empty, the cue has no own color, the modal stays open, and a separate TCM Color undo restores blue

#### Scenario: The menu writes nothing
- **WHEN** the user opens the menu and does not choose Color
- **THEN** no cue color changes and no TCM Color undo is added

### Requirement: A missing marker is skipped
A cue is keyed by its marker id. A nil id, a false id, a negative id, and a marker that is gone MUST be skipped. The user MUST see no error. The modal MUST stay open. Other cues chosen with it MUST still take the color. A write in the open project MUST leave every other project unchanged.

#### Scenario: A deleted marker is skipped
- **WHEN** the modal was opened for two cues and one marker is deleted before the user sets red
- **THEN** the remaining cue is red, the modal stays open, and the user sees no error

#### Scenario: A bad id is skipped
- **WHEN** a chosen cue has a nil, false, or negative marker id and the user sets red
- **THEN** that cue is skipped, any other chosen cue is red, and the user sees no error

#### Scenario: Another project stays
- **WHEN** the user sets a cue color in the open project
- **THEN** cues in another project keep their colors
