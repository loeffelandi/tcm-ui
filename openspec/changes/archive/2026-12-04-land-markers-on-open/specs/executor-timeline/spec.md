# Spec Delta

## ADDED Requirements

### Requirement: Opening the cue list lands unlinked markers
When the cue list opens, the system MUST land each unlinked marker of the project the list shows. The marker id is the key, and that project owns the marker. A marker is unlinked when no cue item in that project stores that id. Opening the list MAY write. A pass that creates items MUST be one undo step named TCM Show markers.

#### Scenario: Markers land on Main
- **WHEN** the cue list opens on a project that has unlinked markers, a video track, and no executor
- **THEN** one plain track named Main holds one item per marker at that marker's time, each item stores its marker id, the marker names are unchanged, the video track has no landed item, and one undo step named TCM Show markers covers the pass

#### Scenario: A named executor keeps its markers
- **WHEN** the cue list opens on a project whose folder Wash exists and an unlinked marker names the executor Wash
- **THEN** the item is on the Wash track and no track named Main is created

#### Scenario: A linked marker is not duplicated
- **WHEN** the cue list opens and a cue item already stores that marker id
- **THEN** no second item is created for that id

#### Scenario: An item deleted outside the window
- **WHEN** a cue item that stored a marker id is gone, the project marker with that id remains, and the cue list opens
- **THEN** one new item stores that same marker id

#### Scenario: A bad marker id is skipped
- **WHEN** one marker id is missing, false, or not a positive number, and another marker has a positive id
- **THEN** only the positive id is landed and the user sees no error

### Requirement: Opening the cue list hides the marker lane
When the cue list opens on the project it shows, the system MUST hide the ruler marker lane. The markers MUST remain in that project. When the lane cannot be hidden, the landed items MUST remain and the user MUST see no error.

#### Scenario: The lane hides and the markers stay
- **WHEN** the cue list opens on a project that has markers
- **THEN** the ruler marker lane is hidden and those marker ids still exist

#### Scenario: The lane stays when it cannot be hidden
- **WHEN** the cue list opens and the ruler marker lane cannot be hidden
- **THEN** the landed items remain and the user sees no error

### Requirement: An empty landing adds no undo step
When the project the cue list shows has no unlinked marker, opening the list MUST NOT create a track or an item and MUST NOT add an undo step. The ruler marker lane MUST still be hidden.

#### Scenario: Nothing to land
- **WHEN** the cue list opens on a project with no unlinked marker
- **THEN** no track is created, no item is created, no undo step is added, and the ruler marker lane is hidden

### Requirement: Another project tab is left unchanged
While a project tab other than the one the cue list shows is active, the list MUST NOT land markers into either project and MUST NOT hide or show the ruler marker lane.

#### Scenario: Another tab is active
- **WHEN** the cue list is open and the user activates a different project tab
- **THEN** neither project gains a track or an item from landing, and the ruler marker lane stays as it was
