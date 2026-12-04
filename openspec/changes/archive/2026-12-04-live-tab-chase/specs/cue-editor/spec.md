# Spec Delta

## MODIFIED Requirements

### Requirement: Live mode keeps the marked cue in view
While live mode is on and a cue is marked, the list layout and side by side MUST keep that cue visible. While tab chase is on, the tab layout MUST open the marked cue's executor tab. The open tab MUST keep a marked cue visible when that cue belongs to it. Selecting one cue item MUST show that cue until the marked cue changes. In the tab layout while tab chase is off, that selection MUST open the cue's tab, and a later marked cue on another executor MUST NOT change it.

#### Scenario: The marked cue moves on
- **WHEN** live mode is on, the layout is the list, and the marked cue changes to a cue that was outside the visible part of the list
- **THEN** that cue is shown

#### Scenario: A clicked item holds until the mark moves
- **WHEN** live mode is on, the layout is the list, a cue is marked, and the user selects a different cue item in the arrange view
- **THEN** the list shows the selected cue, and it shows the marked cue again when that mark changes

#### Scenario: Side by side ignores tab chase
- **WHEN** live mode is on, the layout is side by side, tab chase is off, and the marked cue changes to a cue outside the visible part of its column
- **THEN** that column shows the cue

#### Scenario: The open tab keeps its own marked cue
- **WHEN** live mode is on, tab chase is off, the open tab is Wash, and the marked cue changes to a Wash cue that was outside the visible part of that tab
- **THEN** Wash stays open and that cue is shown

#### Scenario: Another executor does not take the tab
- **WHEN** live mode is on, tab chase is off, the open tab is Wash, and the marked cue changes to a cue on Spot
- **THEN** Wash stays open and the Wash table stays at its scroll position

#### Scenario: Tab chase still holds a clicked item
- **WHEN** live mode is on, tab chase is on, the marked cue is on Spot, and the user selects one Wash cue item
- **THEN** the Wash tab is shown until the marked cue changes, and then the marked cue's tab is shown

#### Scenario: A manual tab does not hold
- **WHEN** live mode is on, tab chase is on, the marked cue is on Spot, and the user opens the Wash tab
- **THEN** the Spot tab is shown

### Requirement: These views do not rewrite markers
Changing the search, the executor filter, the layout, live mode, jump mode, or tab chase MUST NOT rewrite a marker name or a marker id.

#### Scenario: A search writes nothing
- **WHEN** the user searches for "hit"
- **THEN** every marker name and every marker id stays unchanged

#### Scenario: Jump mode writes nothing
- **WHEN** the user turns jump mode on
- **THEN** every marker name and every marker id stays unchanged

#### Scenario: Tab chase writes nothing
- **WHEN** the user turns tab chase off
- **THEN** every marker name and every marker id stays unchanged and the play position stays

### Requirement: Each layout shows the selected cue
The list layout MUST scroll its table to the selected cue item. Side by side MUST scroll the column that contains that cue. Tabs MUST show that cue's executor tab and scroll that table.

#### Scenario: Tabs opens the executor
- **WHEN** the layout is tabs, another executor's tab is shown, and the user selects one cue item of a different executor
- **THEN** that executor's tab is shown and that cue is in view

#### Scenario: Side by side scrolls one column
- **WHEN** the layout is side by side and the user selects one cue item in one column
- **THEN** that column shows the cue

#### Scenario: Live mode still opens the clicked executor
- **WHEN** the layout is tabs, live mode is on, the marked cue is on Spot, and the user selects one cue item on Wash
- **THEN** the Wash tab is shown and that cue is in view

#### Scenario: Live mode off opens the clicked executor
- **WHEN** the layout is tabs, live mode is off, Spot is the open tab, and the user selects one cue item on Wash
- **THEN** the Wash tab is shown and that cue is in view

## ADDED Requirements

### Requirement: Tab chase is a window switch
The cue window owns one tab-chase switch, shown in the tab layout and labeled Chase. It MUST start on when the window opens and MUST end when the window closes. The project MUST NOT store it. Changing layout or live mode MUST NOT reset it. Turning it MUST NOT write a marker, move the play position, change the marked cue, or add an undo step.

#### Scenario: The window starts chasing
- **WHEN** the user opens the cue window, chooses the tab layout, and turns live mode on
- **THEN** the Chase switch is on and the marked cue's executor tab is shown

#### Scenario: Turning chase off leaves the tab
- **WHEN** live mode is on, the open tab is Wash, and the user turns Chase off while the marked cue is on Spot
- **THEN** Wash stays open

#### Scenario: Turning chase on catches the marked cue
- **WHEN** the open tab is Wash, the marked cue is on Spot, and the user turns Chase on
- **THEN** the Spot tab is shown

#### Scenario: The switch survives the layout
- **WHEN** the user turns Chase off and then chooses the list layout and the tab layout again
- **THEN** Chase stays off

#### Scenario: Closing drops the switch
- **WHEN** the user turns Chase off, closes the cue window, and opens it again
- **THEN** Chase is on

#### Scenario: No marked cue leaves the tab
- **WHEN** live mode is on, Chase is on, and no cue is marked
- **THEN** the open tab stays and the user sees no message

#### Scenario: A cue with no executor tab
- **WHEN** live mode is on, Chase is on, and the marked cue has no executor tab
- **THEN** the open tab stays and the user sees no message

#### Scenario: No executor tabs
- **WHEN** the tab layout has no tabs and the user turns Chase off and on
- **THEN** the user sees no message and no marker changes

#### Scenario: A hidden cue does not open a tab
- **WHEN** search hides the marked cue, live mode is on, and Chase is on
- **THEN** the open tab stays and the search text stays

#### Scenario: Another project tab leaves the switch
- **WHEN** the cue window shows one project, the user turns Chase off, and another project tab becomes active
- **THEN** Chase stays off and no marker in either project changes
