# Spec Delta

## ADDED Requirements

### Requirement: The user can drag a side-by-side boundary
Side by side MUST show a boundary between each pair of neighboring executor columns. Dragging a boundary MUST move width from one of those columns to the other. While the pointer is over a boundary, or while that boundary is being dragged, the pointer MUST show the horizontal resize cursor. Every other visible column MUST keep its share. The columns MUST stay in executor order.

#### Scenario: The pointer shows the resize cursor
- **WHEN** the pointer is over a side-by-side boundary, or that boundary is being dragged
- **THEN** the pointer shows the horizontal resize cursor

#### Scenario: The left column grows
- **WHEN** side by side shows Main and Wash at equal width and the user drags their boundary so Main gains 40 pixels
- **THEN** Main is 40 pixels wider and Wash is 40 pixels narrower

#### Scenario: A third column stays
- **WHEN** side by side shows Main, Wash, and Spot and the user drags the boundary between Main and Wash
- **THEN** Spot keeps its width

#### Scenario: The order stays
- **WHEN** the executors are Main then Wash and the user drags their boundary
- **THEN** Main stays left of Wash

#### Scenario: A filtered column comes back
- **WHEN** the user has made Wash wider, search hides Wash, and the user clears the search
- **THEN** Wash returns at that wider share

### Requirement: Side by side keeps every column on screen
Every visible executor column MUST stay inside the row. A column MUST stay at least 96 pixels wide unless the row is narrower than 96 pixels for each visible column, in which case the visible columns MUST share the row. One visible column MUST fill the row and MUST show no boundary. No visible column MUST show no boundary and no message.

#### Scenario: A drag stops at the minimum
- **WHEN** side by side shows Main and Wash in a row wide enough for both to be 96 pixels, and the user drags Wash down toward nothing
- **THEN** Wash stays at least 96 pixels wide and Main stays on screen

#### Scenario: A narrow row shares
- **WHEN** side by side shows Main and Wash and the row is 100 pixels wide
- **THEN** each column is 47 pixels wide, the boundary between them is 6 pixels, and both stay on screen

#### Scenario: One column fills the row
- **WHEN** side by side shows only Main
- **THEN** Main fills the row and no boundary is shown

#### Scenario: No executor shows nothing
- **WHEN** side by side has no visible executor
- **THEN** no boundary is shown and the user sees no message

### Requirement: Side-by-side widths belong to the open window
The cue window owns one width weight per executor name while it is open. A name with no weight MUST start as an equal share. Closing the window MUST drop the weights. The project MUST NOT store them. Dragging MUST NOT write a marker, move the play position, or add an undo step. The list layout and tabs MUST show no such boundary.

#### Scenario: The window opens even
- **WHEN** the user opens the cue window and chooses side by side for Main and Wash
- **THEN** Main and Wash have equal width

#### Scenario: Closing drops the widths
- **WHEN** the user makes Wash wider, closes the cue window, and opens it again
- **THEN** Main and Wash have equal width

#### Scenario: A drag writes nothing
- **WHEN** the user drags a side-by-side boundary
- **THEN** every marker name and every marker id stays unchanged and the play position stays

#### Scenario: Tabs have no boundary
- **WHEN** the user chooses the tab layout
- **THEN** no side-by-side boundary is shown

#### Scenario: A renamed executor starts even
- **WHEN** the user has made Drums wider and the folder track is renamed to Kit outside the window
- **THEN** Kit starts at an equal share and no marker changes

#### Scenario: Another project tab leaves the widths
- **WHEN** the cue window shows one project, the user has made Wash wider, and another project tab becomes active
- **THEN** the weights stay and no marker in either project changes
