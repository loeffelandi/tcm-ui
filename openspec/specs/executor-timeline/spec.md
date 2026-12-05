# executor-timeline Specification

## Purpose

Executor tracks in the REAPER arrange view, split into overview sub-tracks, and the translation of their cues into Timecode Mate markers.

## Requirements

### Requirement: An executor is a folder track
The system MUST represent an executor with child tracks as one folder track in the open project. The folder track's name MUST be the Timecode Mate executor name. A landed executor track with no child tracks MAY stay a plain track; the system MUST still report it as an executor.

#### Scenario: Main is the executor
- **WHEN** the user creates an executor named "Main"
- **THEN** the project has a folder track named "Main"

#### Scenario: Childless Main stays plain
- **WHEN** landing creates "Main" and no child track exists under it
- **THEN** "Main" is a plain track and the cue list reports the executor "Main"

#### Scenario: Main with a child is a folder
- **WHEN** "Main" has the sub-track "Drums"
- **THEN** "Main" is a folder track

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
When a cue item is gone, the next sync MUST delete the marker that belonged to it and MUST NOT delete markers that belong to remaining cues or to no cue. A marker MUST stay when another cue item still references its id.

#### Scenario: Remove one cue
- **WHEN** one synced cue is deleted, another cue remains, and the 40 Mr24 markers are present, and the user syncs
- **THEN** the deleted cue's marker is gone, the remaining cue's marker remains, and the 40 Mr24 markers remain

#### Scenario: A shared marker stays
- **WHEN** a cue item is gone and another cue item still references its marker id
- **THEN** the marker stays and belongs to the remaining item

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
- **THEN** landing creates a track named "Main", places those items on that track, creates no child track, and "Main" stays a plain track while it has no children

#### Scenario: Nothing to land
- **WHEN** the project has no marker and no cue item
- **THEN** landing creates no track and no item

### Requirement: Moving onto a user sub-track keeps the marker
Moving a landed item from the executor folder track onto a sub-track the user created MUST keep the linked marker id and the stored marker name.

#### Scenario: From Main onto a new sub-track
- **WHEN** a landed item moves from "Main" onto a sub-track the user added under "Main"
- **THEN** the same marker id stays linked to that item and the marker name is unchanged

### Requirement: The item shows the cue number and name
A cue item MUST show one line with the cue number and, when the cue has a name, the cue name. A cue with only a number MUST show the number. A cue with only a name MUST show the name. A cue with neither MUST show no line. The item notes MUST carry the cue block, and that block is what is shown when item notes are visible. The item line MUST stay the cue number and the cue name.

#### Scenario: Number and name
- **WHEN** a cue number is 4 and the cue name is hit
- **THEN** the item line is "4 hit"

#### Scenario: Number only
- **WHEN** a cue number is 4 and the cue name is empty
- **THEN** the item line is "4"

#### Scenario: Name only
- **WHEN** the cue number is empty and the cue name is hit
- **THEN** the item line is "hit"

#### Scenario: Neither number nor name
- **WHEN** the cue number and the cue name are empty
- **THEN** the item shows no line

#### Scenario: The field lines are not drawn
- **WHEN** a cue number is 4 and the cue name is hit
- **THEN** the item line is "4 hit"

#### Scenario: The notes carry the field lines
- **WHEN** a cue number is 4, the cue name is hit, and item notes are visible
- **THEN** the item line is "4 hit" and the notes show the `cue_number` and `cue_name` lines

### Requirement: Hovering a cue item shows the other fields
Hovering a cue item MUST show the timecode command, the cue command, the fade, the delay, and the marker id.

#### Scenario: Hover shows the fields that are not on the line
- **WHEN** the mouse is over a cue whose command is Go, whose fade is 2, whose delay is 0.5, and whose marker id is 19
- **THEN** the hover shows Go, 2, 0.5, and 19

### Requirement: An executor is status or bump
An executor MUST be status or bump. The choice MUST be stored on the folder track. A missing choice MUST be status. Every sub-track MUST use the folder's choice. The folder name MUST stay the executor name. The folder track icon MUST show the choice. An action on the selected track MUST toggle the choice. A selected child track MUST toggle its folder.

#### Scenario: A new executor holds
- **WHEN** an executor has no stored choice
- **THEN** it is status

#### Scenario: Drums toggles Main
- **WHEN** the selected track is Drums under Main and the user toggles the mode
- **THEN** Main is bump and the folder name is still Main

#### Scenario: The icon shows bump
- **WHEN** Main is bump
- **THEN** the Main folder track icon shows bump

### Requirement: A status cue runs until the next cue
A status cue other than Off or Kill MUST run until the next cue of that executor. The next cue MAY sit on another sub-track. Off and Kill MUST NOT hold. The previous cue MUST end at an Off or Kill, and that Off or Kill item MUST be half a second, or the fade when the fade is longer. A span that is not positive MUST still leave an item of half a second when the fade is not longer than that. Delay MUST NOT change the length.

#### Scenario: Twenty seconds until the next cue
- **WHEN** a status cue at 10 seconds has no fade and the next cue of that executor is at 30 seconds
- **THEN** the item length is 20 seconds

#### Scenario: The next cue is on another sub-track
- **WHEN** a status cue on Drums is at 10 seconds and the next cue of that executor is on Wash at 18 seconds
- **THEN** the Drums item length is 8 seconds

#### Scenario: Off ends the hold
- **WHEN** a status cue at 10 seconds is followed by Off at 30 seconds
- **THEN** the cue item length is 20 seconds and the Off item length is half a second

#### Scenario: Two cues at the same time stay visible
- **WHEN** two status cues of one executor share a time and neither fade is longer than half a second
- **THEN** each item length is half a second

#### Scenario: Delay does not change the length
- **WHEN** a status cue has delay 5 and the next cue is 20 seconds later
- **THEN** the item length is 20 seconds

### Requirement: The last status cue runs to the program end
The last holding cue of a status executor MUST run until the program item ends. The program item MUST be the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. When the program item does not end after that cue, the item MUST be 4 seconds, or the fade when the fade is longer.

#### Scenario: One cue covers the rest of the song
- **WHEN** the only status cue is at 10 seconds, its fade is empty, and the program item ends at 100 seconds
- **THEN** the item length is 90 seconds

#### Scenario: No program end leaves four seconds
- **WHEN** the last status cue has an empty fade and the program item does not end after it
- **THEN** the item length is 4 seconds

### Requirement: A longer fade widens the item
When the fade is longer than the span the length rules give, the item MUST be as long as the fade. The item MAY overlap the next cue.

#### Scenario: Fade 10 with six seconds to the next cue
- **WHEN** a status cue has fade 10 and the next cue is 6 seconds later
- **THEN** the item length is 10 seconds

### Requirement: A bump cue is a short flash
A bump cue MUST be half a second, or the fade when the fade is longer. It MUST NOT run until the next cue or until the program end.

#### Scenario: A bump does not fill the gap
- **WHEN** a bump cue has an empty fade and the next cue is 20 seconds later
- **THEN** the item length is half a second

#### Scenario: A longer fade widens the bump
- **WHEN** a bump cue has fade 3
- **THEN** the item length is 3 seconds

### Requirement: The fade-in handle is the cue fade
The item fade-in length MUST equal the stored fade, limited by the item length. Setting the fade MUST move the handle. Dragging the handle MUST store that length as the fade and MUST keep the marker id. An empty fade or a fade of 0 MUST leave no fade-in curve.

#### Scenario: The list sets the handle
- **WHEN** the user sets a cue fade to 2 and the item is longer than 2 seconds
- **THEN** the fade-in handle is at 2 seconds

#### Scenario: The handle sets the fade
- **WHEN** the user drags a cue's fade-in handle to 3 seconds
- **THEN** the stored fade is 3 and the marker id is unchanged

#### Scenario: Fade 0 has no curve
- **WHEN** a cue fade is 0
- **THEN** the item has no fade-in curve

### Requirement: A dragged edge does not keep a custom length
A cue item MUST return to the length the mode rules give. Dragging the right edge MUST NOT leave another length. Changing the length MUST NOT move the linked marker.

#### Scenario: The edge comes back
- **WHEN** the user drags the right edge of a cue item to a length other than the rule and the position stays the same
- **THEN** the item returns to the rule length and the marker stays at the item position

### Requirement: Overlapping items are drawn one above the other
When the arrange helper starts and "Offset overlapping media items vertically" is off, the helper MUST turn that option on. Overlapping media items MUST then be drawn one above the other. Media items that do not overlap MUST stay on one row. The option applies to every track.

#### Scenario: Overlapping cues are stacked
- **WHEN** the option is off, two cue items on one track overlap, and the arrange helper starts
- **THEN** the option is on and those items are drawn one above the other

#### Scenario: Separate cues stay on one row
- **WHEN** the option is on and two cue items on one track do not overlap
- **THEN** both items are drawn on one row

### Requirement: The helper does not turn the offset off
The arrange helper MUST NOT turn "Offset overlapping media items vertically" off.

#### Scenario: A later start keeps the option
- **WHEN** the option is already on and the arrange helper starts
- **THEN** the option stays on

### Requirement: A missing offset action changes nothing
When the arrange helper cannot find the action for "Offset overlapping media items vertically", it MUST leave that option unchanged.

#### Scenario: The action is missing
- **WHEN** the action cannot be found and the option is off
- **THEN** the option stays off

### Requirement: The helper does not resize tracks
Turning the offset option on MUST NOT change any track's height.

#### Scenario: Tracks keep their height
- **WHEN** the arrange helper turns the option on
- **THEN** every track keeps its height

### Requirement: The toolbar opens the executor configuration
The cue window toolbar MUST show an `ExecConfig` button after the nudge buttons. The button MUST open a modal dialog that lists every executor of the project with its name, its mode, and its color. A project without an executor MUST show an empty-state sentence instead of an empty list.

#### Scenario: The dialog lists the executors
- **WHEN** the project has executors `Main`, `testy`, and `mc` and the user presses `ExecConfig`
- **THEN** a modal dialog lists those three names with their mode and color

#### Scenario: No executors
- **WHEN** the project has no executor and the user presses `ExecConfig`
- **THEN** the dialog says that the project has no executor

### Requirement: The dialog sets an executor's mode
Choosing `status` or `bump` for an executor in the dialog MUST set that executor's mode and MUST mark the chosen one. The change MUST be exactly one undo step named `TCM Mode`, and undo MUST NOT change any other executor.

#### Scenario: Status becomes bump
- **WHEN** the user chooses `bump` for Main in the dialog
- **THEN** Main is bump, its cue items shorten, and its track icon becomes a bolt

#### Scenario: Undo restores status
- **WHEN** the user chooses `bump` for Main and then undoes once
- **THEN** Main is status again and every other executor keeps its mode

### Requirement: The dialog sets an executor's color
Choosing a color for an executor in the dialog MUST set that executor's color. The change MUST be one undo step and MUST NOT change any marker name or any other executor.

#### Scenario: The executor turns blue
- **WHEN** the user picks blue for Main in the dialog
- **THEN** the Main folder track is blue, its marker names are unchanged, and undo restores the previous color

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

### Requirement: The cue list turns the overlap offset on at start
When the cue list starts and "Offset overlapping media items vertically" is off, the cue list MUST turn that option on before the first frame. The cue list MUST leave the option unchanged when it is already on or when the action cannot be found. The cue list MUST NOT turn the option off. The option applies to every track.

#### Scenario: A start with the option off
- **WHEN** the option is off and the cue list starts
- **THEN** the option is on

#### Scenario: A start with the option on
- **WHEN** the option is on and the cue list starts
- **THEN** the option stays on

#### Scenario: The action is missing
- **WHEN** the action for "Offset overlapping media items vertically" cannot be found and the option is off
- **THEN** the option stays off
