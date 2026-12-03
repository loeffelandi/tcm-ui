# Spec Delta

## MODIFIED Requirements

### Requirement: Unlinked markers land on the folder track
The system MUST place each project marker that is not already linked to a cue item as an item on the executor folder track. Landing MUST NOT create a track for that purpose. The item position MUST be the marker time. The item MUST link that marker id. The stored marker name and id MUST stay unchanged. The marker name MUST be parsed with the project's selected syntax. When the project has no unlinked marker, landing MUST NOT create a track and MUST NOT create an item.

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

#### Scenario: grandMA3 names land with their fields
- **WHEN** the project syntax is grandMA3, a marker name is `5 Chorus {Lights} 2/0.5`, and no executor folder exists
- **THEN** the landed item has cue number 5, cue name "Chorus", executor "Lights", fade 2, and delay 0.5

### Requirement: Sync writes one marker per cue
When the user syncs, the system MUST write one project marker per cue at that cue's time. The marker name MUST be the canonical Timecode Mate name for the cue fields, with the executor set to the folder name, written in the project's selected syntax. Syncing again MUST update that same marker. A marker that does not belong to a cue MUST be left unchanged.

#### Scenario: Drums cue uses Main
- **WHEN** the user syncs a cue on "Drums" whose command is Go, whose cue number is 1, and whose cue name is "hit", and the folder is "Main"
- **THEN** the marker name is `{Main} <Go> 1 hit`

#### Scenario: Other cue uses the same executor
- **WHEN** the user syncs a cue on "Other" whose cue number is 0.1 and whose fade is 0, and the folder is "Main"
- **THEN** the marker name is `{Main} 0.1 [fade=0]`

#### Scenario: Off does not invent a cue number
- **WHEN** the user syncs a cue on "Drums" whose command is Off and whose other fields are empty
- **THEN** the marker name is `{Main} <Off>`

#### Scenario: Mr24 markers stay
- **WHEN** the project has the 40 Mr24 markers and no cues, and the user syncs
- **THEN** those 40 markers are unchanged

#### Scenario: grandMA3 sync
- **WHEN** the project syntax is grandMA3 and the user syncs a cue whose number is 5, whose name is Chorus, and whose fade is 2 and delay is 0.5 on "Lights"
- **THEN** the marker name is `5 Chorus {Lights} 2/0.5`
