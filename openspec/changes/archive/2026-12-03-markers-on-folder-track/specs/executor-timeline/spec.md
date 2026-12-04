# Spec Delta

## Purpose

Shows project markers that are not yet arranged as cue items on the executor folder track, so the user can add overview tracks in REAPER and drag the items there.

## REMOVED Requirements

### Requirement: The executor has a marker sub-track

**Reason**: A generated child named "Marker" is not where unlinked markers should land. The folder track is that place.
**Migration**: Stop creating the child. Leave any child that already exists, and leave items already linked to a marker on their current track.

### Requirement: Unlinked markers land on the marker track

**Reason**: The landing track is the executor folder, not a child named "Marker".
**Migration**: Place unlinked markers on the folder track. Do not rewrite marker names or ids.

### Requirement: Moving to another sub-track keeps the marker

**Reason**: The scenario starts from a "Marker" child that landing no longer creates.
**Migration**: Keep the marker id and stored name when the user moves a landed item from the folder track onto a sub-track they created.

## ADDED Requirements

### Requirement: Unlinked markers land on the folder track
The system MUST place each project marker that is not already linked to a cue item as an item on the executor folder track. Landing MUST NOT create a track for that purpose. The item position MUST be the marker time. The item MUST link that marker id. The stored marker name and id MUST stay unchanged.

#### Scenario: Mr24 markers sit on Main
- **WHEN** the executor "Main" has sub-tracks "Drums" and "Other", the project has the 40 Mr24 markers, and none of them are linked to a cue item
- **THEN** the "Main" folder track has 40 items at those marker times, each linked to its marker id, the 40 marker names are unchanged, "Drums" and "Other" remain, and no child track is added

#### Scenario: An empty marker name still lands
- **WHEN** a marker has an empty name and is not linked to a cue item
- **THEN** the executor folder track has an item at that marker's time linked to that marker id

#### Scenario: A linked cue stays where it is
- **WHEN** a cue item on "Drums" is already linked to a marker and markers are landed
- **THEN** that item stays on "Drums" and no second item is created for that marker

#### Scenario: A named executor lands on its folder
- **WHEN** a marker name contains the executor "Wash" and a folder "Wash" exists
- **THEN** the item is placed on the "Wash" folder track

#### Scenario: No executor yet
- **WHEN** the project has unlinked markers and no executor folder
- **THEN** landing creates a folder named "Main", places those items on that folder track, and creates no child track

### Requirement: Moving onto a user sub-track keeps the marker
Moving a landed item from the executor folder track onto a sub-track the user created MUST keep the linked marker id and the stored marker name.

#### Scenario: From Main onto a new sub-track
- **WHEN** a landed item moves from "Main" onto a sub-track the user added under "Main"
- **THEN** the same marker id stays linked to that item and the marker name is unchanged
