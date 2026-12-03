# executor-timeline Specification

## Purpose

Executor tracks in the REAPER arrange view, split into overview sub-tracks, and the translation of their cues into Timecode Mate markers.

## Requirements

### Requirement: An executor is a folder track
The system MUST represent an executor as one folder track in the open project. The folder track's name MUST be the Timecode Mate executor name.

#### Scenario: Main is the executor
- **WHEN** the user creates an executor named "Main"
- **THEN** the project has a folder track named "Main"

### Requirement: Sub-tracks are overview rows
The system MUST allow any number of sub-tracks inside an executor folder. A sub-track name MUST NOT be used as the Timecode Mate executor. The sub-tracks MUST stay children of that folder so REAPER can collapse them.

#### Scenario: Drums and other under Main
- **WHEN** the executor "Main" has sub-tracks "Drums" and "Other"
- **THEN** both sub-tracks are children of "Main", and neither name is the executor

### Requirement: A cue is an item on an executor track
The system MUST store a cue as an item on the executor folder track or on one of its sub-tracks. The item position MUST be the cue time. The cue MUST carry a cue number, cue name, timecode command, cue command, fade, and delay, and any of those fields MAY be empty.

#### Scenario: A cue on Drums
- **WHEN** the user places a cue at 2 seconds on the sub-track "Drums"
- **THEN** that sub-track has an item at 2 seconds for that cue

### Requirement: Sync writes one marker per cue
When the user syncs, the system MUST write one project marker per cue at that cue's time. The marker name MUST be the canonical Timecode Mate name for the cue fields, with the executor set to the folder name. Syncing again MUST update that same marker. A marker that does not belong to a cue MUST be left unchanged.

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

### Requirement: Moving a cue inside one executor keeps the marker
Moving a cue from one sub-track to another sub-track of the same executor MUST leave the marker's executor unchanged. After the next sync, the marker MUST still use the folder name.

#### Scenario: Move from Drums to Other
- **WHEN** a synced cue moves from "Drums" to "Other" under "Main" and the user syncs again
- **THEN** the same marker still carries the executor "Main"

### Requirement: Renaming the executor rewrites its markers
Renaming the folder track MUST cause the next sync to rewrite every marker of that executor's cues with the new executor name.

#### Scenario: Main becomes Wash
- **WHEN** the folder "Main" is renamed to "Wash" and the user syncs
- **THEN** each of its cue markers uses the executor "Wash"

### Requirement: Deleting a cue deletes its marker
When a cue item is gone, the next sync MUST delete the marker that belonged to it and MUST NOT delete markers that belong to remaining cues or to no cue.

#### Scenario: Remove one cue
- **WHEN** one synced cue is deleted, another cue remains, and the 40 Mr24 markers are present, and the user syncs
- **THEN** the deleted cue's marker is gone, the remaining cue's marker remains, and the 40 Mr24 markers remain

### Requirement: Moving the item moves its marker
When a landed item's position changes, the system MUST move the linked marker to that position and MUST keep the marker id and the stored marker name. Changing the item length MUST NOT change the marker time.

#### Scenario: Drag later in the song
- **WHEN** a landed item linked to marker 3 moves to 10 seconds
- **THEN** marker 3 is at 10 seconds and its name is unchanged

#### Scenario: A longer item does not move the marker
- **WHEN** the length of a landed item changes and its position stays the same
- **THEN** the linked marker stays at the item position

### Requirement: The ruler marker lane is hidden
The system MUST hide the ruler marker lane after landing. The project markers MUST remain in the project.

#### Scenario: Markers stay after the lane is hidden
- **WHEN** markers have been landed
- **THEN** the ruler marker lane is hidden and the landed marker ids still exist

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
