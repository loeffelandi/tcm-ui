# Spec Delta

## Purpose

Shows existing project markers as items on an executor marker sub-track so they can be dragged onto overview rows without losing the marker id.

## ADDED Requirements

### Requirement: The executor has a marker sub-track
The system MUST give each executor folder one child track named "Marker". Adding that track MUST leave the folder's other sub-tracks in place.

#### Scenario: Main gains a marker track
- **WHEN** the executor "Main" has sub-tracks "Drums" and "Other" and markers are landed
- **THEN** "Main" has a child track named "Marker", and "Drums" and "Other" remain children of "Main"

### Requirement: Unlinked markers land on the marker track
The system MUST place each project marker that is not already linked to a cue item as an item on the marker sub-track of its executor. The item position MUST be the marker time. The item MUST link that marker id. The stored marker name and id MUST stay unchanged.

#### Scenario: Mr24 markers become items
- **WHEN** the project has the 40 Mr24 markers, none of them are linked to a cue item, and the executor is "Main"
- **THEN** the "Marker" sub-track has 40 items at those marker times, each linked to its marker id, and the 40 marker names are unchanged

#### Scenario: An empty marker name still lands
- **WHEN** a marker has an empty name and is not linked to a cue item
- **THEN** the marker sub-track has an item at that marker's time linked to that marker id

#### Scenario: A linked cue stays where it is
- **WHEN** a cue item on "Drums" is already linked to a marker and markers are landed
- **THEN** that item stays on "Drums" and no second item is created for that marker

#### Scenario: A named executor lands on its folder
- **WHEN** a marker name contains the executor "Wash" and a folder "Wash" exists
- **THEN** the item is placed on the "Marker" sub-track of "Wash"

#### Scenario: No executor yet
- **WHEN** the project has unlinked markers and no executor folder
- **THEN** landing creates a folder named "Main" with a child track named "Marker" and places those items there

### Requirement: Moving the item moves its marker
When a landed item's position changes, the system MUST move the linked marker to that position and MUST keep the marker id and the stored marker name. Changing the item length MUST NOT change the marker time.

#### Scenario: Drag later in the song
- **WHEN** a landed item linked to marker 3 moves to 10 seconds
- **THEN** marker 3 is at 10 seconds and its name is unchanged

#### Scenario: A longer item does not move the marker
- **WHEN** the length of a landed item changes and its position stays the same
- **THEN** the linked marker stays at the item position

### Requirement: Moving to another sub-track keeps the marker
Moving a landed item from the marker sub-track to another sub-track of the same executor MUST keep the linked marker id and the stored marker name.

#### Scenario: From Marker to Drums
- **WHEN** a landed item moves from "Marker" to "Drums"
- **THEN** the same marker id stays linked to that item and the marker name is unchanged

### Requirement: The ruler marker lane is hidden
The system MUST hide the ruler marker lane after landing. The project markers MUST remain in the project.

#### Scenario: Markers stay after the lane is hidden
- **WHEN** markers have been landed
- **THEN** the ruler marker lane is hidden and the landed marker ids still exist
