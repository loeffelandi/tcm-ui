# Spec Delta

## MODIFIED Requirements

### Requirement: The list can filter to the selected executor
The filter control MUST be an icon and MUST open a compact menu with Selected Executor and Selected Track. Only one option MUST be on. Choosing one MUST turn the other off, and choosing the active option MUST turn the filter off. Selected Executor MUST show only that executor. Selected Track MUST show only cues on that track. An option that is off MUST hide nothing. While one option is on, the icon MUST use the theme selection text on the selected-list fill.

#### Scenario: Drums selects Main
- **WHEN** Selected Executor is on and the selected track is "Drums" under "Main"
- **THEN** the list shows cues of "Main" and hides cues of other executors

#### Scenario: The filter is off
- **WHEN** neither filter is on
- **THEN** cues of every executor stay visible

#### Scenario: Selected Track keeps that track
- **WHEN** Selected Track is on and the selected track is "Drums" under "Main"
- **THEN** the list shows cues on "Drums" and hides cues on the "Main" track and on other tracks

#### Scenario: The filter icon is armed
- **WHEN** Selected Track is on
- **THEN** the filter icon shows no label and uses the loaded theme's selection text on the selected-list fill

#### Scenario: One filter clears the other
- **WHEN** Selected Executor is on and the user chooses Selected Track
- **THEN** Selected Track is on and Selected Executor is off

### Requirement: The list can select and clear the visible cues
Each cue table MUST show one checkbox in the header of the column that holds the row checkboxes. When any cue in that table is not selected, activating the header checkbox MUST select every cue in that table and MUST leave every cue outside that table as it was. When every cue in that table is selected, activating it MUST clear those cues and MUST leave every cue outside that table as it was. It MUST NOT change the last-played mark or a marker.

#### Scenario: Select all takes the visible cues
- **WHEN** the search shows two cues, other cues are hidden, and the user activates the header checkbox while those two are not both selected
- **THEN** those two cues are selected and each hidden cue keeps the selection it had

#### Scenario: Deselect all clears the checkboxes
- **WHEN** every cue in the table is selected and the user activates the header checkbox
- **THEN** no cue in that table is selected and a cue outside that table keeps its selection

#### Scenario: Select all writes nothing
- **WHEN** the user activates the header checkbox
- **THEN** every marker name and every marker id stays unchanged

## REMOVED Requirements

### Requirement: Icon-only cue list controls
**Reason**: Select all and Clear selection leave the toolbar, so that requirement no longer names the controls that stay.
**Migration**: Search, List, Side by side, and Tabs stay icon-only under "Search and layout stay icon-only". Selection moves to the table header.

### Requirement: Labeled cue list controls
**Reason**: Live is no longer an icon plus a checkbox, and Rename no longer carries an icon.
**Migration**: Selected executor, Live, and Rename follow "Labeled cue list controls stay readable".

## ADDED Requirements

### Requirement: Search and layout stay icon-only
Search, List, Side by side, and Tabs MUST each show a line icon and no label. Hovering a control MUST show that English name. An idle icon MUST use the loaded theme's text color. The icon of an armed control MUST use the loaded theme's selection text on the selected-list fill.

#### Scenario: The layout control is an icon
- **WHEN** the cue list is open
- **THEN** the side-by-side control shows an icon and no label, and hovering it shows Side by side

#### Scenario: The armed layout icon is dark
- **WHEN** Side by side is the selected layout
- **THEN** its icon uses the loaded theme's selection text on the selected-list fill

### Requirement: Labeled cue list controls stay readable
Live MUST be a button labeled Live with an icon beside the word and no checkbox, and MUST look armed while live mode is on. Activating it MUST toggle live mode. Rename MUST show an icon beside the word Rename. The icon MUST NOT cover the word.

#### Scenario: Live keeps its label
- **WHEN** the cue list is open and live mode is off
- **THEN** the live control shows an icon and the word Live, shows no checkbox, and is not armed

#### Scenario: Live is the switch
- **WHEN** the user activates the Live control
- **THEN** live mode turns on and the control looks armed

#### Scenario: Rename keeps its word clear of the icon
- **WHEN** the cue list is open
- **THEN** the Rename control shows an icon and the word Rename, and the icon does not cover the word

### Requirement: The toolbar groups its controls
The toolbar MUST separate four groups with a vertical line: search with the filter, the layout icons, Live, and the name field with Interval and Rename.

#### Scenario: A line follows the filter
- **WHEN** the cue list is open
- **THEN** a vertical line sits between the filter and List

#### Scenario: A line follows the layout
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Tabs and Live

#### Scenario: A line follows Live
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Live and the name field

### Requirement: A partial selection shows a mixed mark
The header checkbox MUST be checked only when every cue in that table is selected, unchecked when none of them are selected, and mixed when some are selected and others are not.

#### Scenario: A partial selection is mixed
- **WHEN** one cue in the table is selected and another cue in that table is not
- **THEN** the header checkbox shows a mixed mark and is not fully checked

### Requirement: The cue list toolbar stays on one row
From the left, the toolbar MUST show Search, the filter icon, List, Side by side, Tabs, Live, the name field, Interval, and Rename. The toolbar MUST NOT show Select all or Clear selection. The settings gear MUST be the last control and MUST sit at the right edge of that row.

#### Scenario: The gear sits at the right edge
- **WHEN** the cue list is open
- **THEN** the settings gear is the rightmost control and sits at the right edge of the toolbar

#### Scenario: Rename sits with the name fields
- **WHEN** the cue list is open
- **THEN** the name field, Interval, and Rename are together, after Live and before the settings gear
