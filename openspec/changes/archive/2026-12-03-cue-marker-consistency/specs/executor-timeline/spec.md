# Spec Delta

## MODIFIED Requirements

### Requirement: Unlinked markers land on the folder track
The system MUST place each project marker that is not already linked to a cue item as an item on the executor folder track. Landing MUST NOT create a track for that purpose. The item position MUST be the marker time. The item MUST link that marker id. The stored marker name and id MUST stay unchanged. When the project has no unlinked marker, landing MUST NOT create a track and MUST NOT create an item.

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

#### Scenario: Nothing to land
- **WHEN** the project has no marker and no cue item
- **THEN** landing creates no track and no item

### Requirement: Deleting a cue deletes its marker
When a cue item is gone, the next sync MUST delete the marker that belonged to it and MUST NOT delete markers that belong to remaining cues or to no cue. A marker MUST stay when another cue item still references its id.

#### Scenario: Remove one cue
- **WHEN** one synced cue is deleted, another cue remains, and the 40 Mr24 markers are present, and the user syncs
- **THEN** the deleted cue's marker is gone, the remaining cue's marker remains, and the 40 Mr24 markers remain

#### Scenario: A shared marker stays
- **WHEN** a cue item is gone and another cue item still references its marker id
- **THEN** the marker stays and belongs to the remaining item
