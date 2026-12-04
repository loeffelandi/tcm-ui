# Spec Delta

## ADDED Requirements

### Requirement: Settings offers Land markers
The settings menu MUST contain a Land markers control. Framerate and Syntax MUST stay in that menu.

#### Scenario: The gear shows Land markers
- **WHEN** the user opens the settings gear
- **THEN** the menu shows Land markers, Framerate, and Syntax

### Requirement: Land markers runs the landing again
Activating Land markers while the window's project is the active project MUST land that project's unlinked markers and MUST hide the ruler marker lane. The marker id is the key, and that project owns the marker. A pass that creates items MUST be one undo step named TCM Show markers. A pass that creates nothing MUST add no undo step and MUST show no error.

#### Scenario: The button places markers that are still on the ruler
- **WHEN** the window's project is active, it has unlinked markers and no executor, and the user activates Land markers
- **THEN** one plain track named Main holds one item per marker, the ruler marker lane is hidden, and one undo step named TCM Show markers covers the pass

#### Scenario: The button does nothing when every marker is linked
- **WHEN** the window's project is active, every marker is already stored on a cue item, and the user activates Land markers
- **THEN** no track is created, no item is created, no undo step is added, the ruler marker lane is hidden, and the user sees no error

#### Scenario: A marker whose item was deleted
- **WHEN** a cue item that stored a marker id is gone, the marker remains, and the user activates Land markers on the active project
- **THEN** one new item stores that same marker id

### Requirement: Land markers ignores another project tab
While a project tab other than the one the window shows is active, activating Land markers MUST change neither project, MUST leave the ruler marker lane as it was, and MUST show no error.

#### Scenario: The button is used on another tab
- **WHEN** another project tab is active and the user activates Land markers
- **THEN** neither project changes, the ruler marker lane stays as it was, and the user sees no error
