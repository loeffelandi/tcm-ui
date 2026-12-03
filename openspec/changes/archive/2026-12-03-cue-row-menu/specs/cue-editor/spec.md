# Spec Delta

## MODIFIED Requirements

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be time, delta, Executor, Cue, Name, Command, Fade, and Delay. The list MUST NOT show a Color column or a checkbox column. The time heading MUST read `Time (s)`. The delta heading MUST show Δ and either `prev` or `next`, and MUST NOT be the word Delta. The command heading MUST read Command.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** Time (s) is in the time column, the delta symbol is in the next column, Executor is in the executor column, and Command is in the command column

### Requirement: The list shows and sets the colors
The cue list MUST NOT show a Color column. A cue color MUST tint the row and MUST stay visible in the Name cell while the row is selected. The Executor column MUST show the executor color and the child track color by the split rule. The user MUST set the cue color from the row menu and the executor color from the Executor cell. Setting a color MUST NOT rewrite the marker name.

#### Scenario: Set a cue color
- **WHEN** the user sets a cue's own color to red
- **THEN** the Name cell shows red for that cue and the marker name is unchanged

#### Scenario: An empty cue color stays empty
- **WHEN** a cue has no color of its own and its executor is green
- **THEN** the row has no cue tint and the Executor cell shows that green

#### Scenario: The executor column sets the track color
- **WHEN** the user sets the Executor column of Main to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

### Requirement: The user can reorder the columns
The user MUST be able to drag any column heading to another place. The list MUST leave that order in place. No column is pinned.

#### Scenario: A heading moves
- **WHEN** the user drags the Name heading to another place
- **THEN** Name sits in that place

### Requirement: Labeled cue list controls stay readable
Live MUST be a button labeled Live with an icon beside the word and no checkbox, and MUST look armed while live mode is on. Activating it MUST toggle live mode. The toolbar MUST NOT show Rename.

#### Scenario: Live keeps its label
- **WHEN** the cue list is open and live mode is off
- **THEN** the live control shows an icon and the word Live, shows no checkbox, and is not armed

#### Scenario: Live is the switch
- **WHEN** the user activates the Live control
- **THEN** live mode turns on and the control looks armed

#### Scenario: Rename keeps its word clear of the icon
- **WHEN** the cue list is open
- **THEN** the toolbar does not show Rename

### Requirement: The toolbar groups its controls
The toolbar MUST separate three groups with a vertical line: search with the filter, the layout icons, and Live. It MUST NOT show a name field, Interval, or Rename.

#### Scenario: A line follows the filter
- **WHEN** the cue list is open
- **THEN** a vertical line sits between the filter and List

#### Scenario: A line follows the layout
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Tabs and Live

#### Scenario: A line follows Live
- **WHEN** the cue list is open
- **THEN** Live is the last group and no name field follows it

### Requirement: The cue list toolbar stays on one row
From the left, the toolbar MUST show Search, the filter icon, List, Side by side, Tabs, and Live. The toolbar MUST NOT show Select all, Clear selection, a name field, Interval, or Rename. The settings gear MUST be the last control and MUST sit at the right edge of that row.

#### Scenario: The gear sits at the right edge
- **WHEN** the cue list is open
- **THEN** the settings gear is the rightmost control and sits at the right edge of the toolbar

#### Scenario: Rename sits with the name fields
- **WHEN** the cue list is open
- **THEN** the toolbar does not show a name field, Interval, or Rename

### Requirement: The cue list UI is English
Every visible label, heading, tooltip, and undo name in the cue list MUST be English.

#### Scenario: The command column is Command
- **WHEN** the cue list is open
- **THEN** the command heading is Command and the interval field is Interval

#### Scenario: The color action is English
- **WHEN** the user opens a cue color
- **THEN** clearing a cue color reads Clear

#### Scenario: Undo names are English
- **WHEN** the user changes a color, a time, or a rename from the cue list
- **THEN** the undo names are TCM Color, TCM Time, and TCM Rename

## REMOVED Requirements

### Requirement: The list can select and clear the visible cues
**Reason**: The header checkbox is gone. A click, Shift-click, or Command-click selects the cues.
**Migration**: Select a cue by clicking it. The header checkbox no longer exists.

### Requirement: A partial selection shows a mixed mark
**Reason**: The header checkbox that showed the mixed mark is gone.
**Migration**: The selection is the highlighted rows. There is no header mark.

## ADDED Requirements

### Requirement: A click selects that cue
A click on a cue MUST select that cue and clear every other selection. The click MUST NOT change that cue's fields. The list MUST NOT show a checkbox column.

#### Scenario: A click replaces the selection
- **WHEN** two cues are selected and the user clicks a third cue
- **THEN** only the third cue is selected

#### Scenario: The list has no checkbox column
- **WHEN** the cue list is open
- **THEN** no column is a checkbox

### Requirement: Shift-click extends the selection
Shift-click MUST select every visible cue from the last plain click to the clicked cue, in the order shown, and MUST keep that range selected. It MUST NOT start editing a field.

#### Scenario: Shift-click takes the rows between
- **WHEN** the user clicks the cue at 2 seconds and shift-clicks the cue at 8 seconds
- **THEN** every visible cue from 2 seconds through 8 seconds is selected

### Requirement: Command-click toggles one cue
Command-click MUST add the clicked cue when it is not selected and remove it when it is selected. Other selected cues MUST stay selected. It MUST NOT start editing a field.

#### Scenario: Command-click adds one cue
- **WHEN** one cue is selected and the user command-clicks another cue
- **THEN** both cues are selected

#### Scenario: Command-click removes one cue
- **WHEN** two cues are selected and the user command-clicks one of them
- **THEN** only the other cue stays selected

### Requirement: A right-click colors the row
A right-click on a cue MUST open one menu that can set that cue's own color or clear it. The color MUST tint every cell of that row except the Executor column. While the row is selected, the Name cell MUST keep that color visible. Clearing the color MUST remove that tint. Setting or clearing the color MUST NOT rewrite the marker name.

#### Scenario: The row takes the cue color
- **WHEN** the user sets a cue's color to red from its menu
- **THEN** that row is tinted red, the Executor cell is not tinted red, and the marker name is unchanged

#### Scenario: Clearing the color removes the tint
- **WHEN** a cue's row is tinted and the user clears the color from its menu
- **THEN** the row has no cue tint and the marker name is unchanged

### Requirement: A selection shares one color
When the clicked cue is selected and more than one cue is selected, the menu color MUST apply to every selected cue. When the clicked cue is not selected, the menu color MUST apply only to that cue.

#### Scenario: Three selected cues take one color
- **WHEN** three cues are selected and the user sets red from the menu of one of them
- **THEN** all three rows are tinted red and each Name cell shows red while those cues stay selected

#### Scenario: A cue outside the selection is colored alone
- **WHEN** two cues are selected and the user sets blue from the menu of a cue that is not selected
- **THEN** only that cue's row is tinted blue and the two selected cues are unchanged

### Requirement: The menu renames the same cues
When more than one cue is selected and the clicked cue is among them, the menu MUST show Name, Interval, and Rename. Otherwise the menu MUST NOT show those fields. Rename MUST use the existing rename rules and MUST apply to every selected cue.

#### Scenario: One cue has no rename fields
- **WHEN** one cue is selected and the user opens its menu
- **THEN** the menu does not show Name, Interval, or Rename

#### Scenario: Rename from the menu counts up
- **WHEN** six cues are selected, the interval in the menu is empty, and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1" through "Bump 6"

### Requirement: The toolbar leaves rename off the row
The toolbar MUST NOT show Name, Interval, or Rename.

#### Scenario: The toolbar has no rename fields
- **WHEN** the cue list is open
- **THEN** the toolbar does not show Name, Interval, or Rename

### Requirement: Every column can move
The user MUST be able to drag any column heading to another place. The list MUST leave that order in place on the next draw.

#### Scenario: Name stays where it was dragged
- **WHEN** the user drags the Name heading to another place
- **THEN** Name remains in that place on the next draw

### Requirement: A cell rests as text
A cell MUST show its text without an input until that field is edited. A plain click on a cue that is not selected MUST only select it. A plain click on a field of a cue that is already selected MUST start editing that field. Shift-click and Command-click MUST NOT start editing a field.

#### Scenario: The first click only selects
- **WHEN** the user clicks a cue that is not selected
- **THEN** that cue is selected and no field is being edited

#### Scenario: The next click edits the field
- **WHEN** a cue is selected and the user clicks its name
- **THEN** the name field is being edited

### Requirement: The menu adds a cue above or below
The menu MUST offer Add above and Add below. Each MUST create one cue on the clicked cue's track with an empty cue number, cue name, command, fade, and delay, and MUST create one marker for it. Add above MUST place it halfway to the previous visible cue, or one second earlier when none is earlier. Add below MUST place it halfway to the next visible cue, or one second later. The new marker id MUST NOT be copied into the cue number. Other marker names MUST stay unchanged.

#### Scenario: Add above sits between two cues
- **WHEN** cues are at 2 seconds and 8 seconds and the user adds above the cue at 8 seconds
- **THEN** a new empty cue is at 5 seconds on that same track

#### Scenario: Add below the last cue
- **WHEN** the last cue is at 8 seconds and the user adds below it
- **THEN** a new empty cue is at 9 seconds

### Requirement: The menu deletes the cue
The menu MUST offer Delete. Delete MUST ask in English whether to delete this cue, or these cues when more than one would be removed, and MUST remove them only after confirmation. When the clicked cue is selected and more than one cue is selected, Delete MUST remove every selected cue. When the clicked cue is not selected, Delete MUST remove only that cue. Delete MUST NOT rewrite the names of the cues that remain.

#### Scenario: Delete asks before it removes a cue
- **WHEN** the user chooses Delete and declines the question
- **THEN** the cue stays

#### Scenario: Delete removes one cue
- **WHEN** the user deletes a cue that is not selected and confirms
- **THEN** that cue's item and marker are gone and the other cues keep their names

#### Scenario: Delete removes the selection
- **WHEN** three cues are selected and the user deletes from the menu of one of them and confirms
- **THEN** all three cues are gone

### Requirement: The menu separates its groups
The menu MUST draw a horizontal separator between adding a cue and Delete, between Delete and the color controls, and between the color controls and the rename fields when those fields are shown.

#### Scenario: A multi-selection shows three separators
- **WHEN** several cues are selected and the user opens the menu of one of them
- **THEN** a separator sits between Add below and Delete, between Delete and the color, and between Clear and Name
