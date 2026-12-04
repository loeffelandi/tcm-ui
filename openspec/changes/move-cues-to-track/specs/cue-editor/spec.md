# Spec Delta

## ADDED Requirements

### Requirement: The row menu offers Move exec and Move track
The row menu MUST offer Move exec and Move track. Opening either entry MUST NOT write a marker, move an item, create a track, or add an undo step. The Executor cell menu MUST stay the color menu and MUST NOT offer either entry.

#### Scenario: The row menu shows both entries
- **WHEN** the user right-clicks a cue
- **THEN** the menu shows Move exec and Move track

#### Scenario: Opening either entry writes nothing
- **WHEN** the user chooses Move exec or Move track
- **THEN** no marker, item, or track changes and no undo step is added

#### Scenario: The Executor cell stays a color menu
- **WHEN** the user opens the Executor cell menu
- **THEN** that menu has no Move exec entry and no Move track entry

### Requirement: Move targets match Delete
The cue is keyed by marker id, and the project the list shows owns it. When the clicked cue is selected and more than one cue is selected, the move MUST use every selected cue. Otherwise it MUST use only the clicked cue. The set MUST be fixed when the menu entry is chosen. Cues in another open project MUST stay.

#### Scenario: One clicked cue
- **WHEN** one cue is selected and the user moves from a cue that is not selected
- **THEN** only the clicked cue moves

#### Scenario: The selection moves
- **WHEN** three cues are selected and the user moves from the menu of one of them
- **THEN** those three cues move and every other cue stays

#### Scenario: The set stays fixed
- **WHEN** the user chooses Move track and the selection changes before a track is chosen
- **THEN** the cues that move are the ones selected when Move track was chosen

#### Scenario: Another project stays
- **WHEN** a second project is open and the user moves cues in the list's project
- **THEN** the second project's cues and tracks stay unchanged

### Requirement: Move exec asks for an executor, then a track
Move exec MUST open one modal. The modal MUST list each executor of the list's project in project order and MUST NOT offer a new executor. It MUST list the selected executor's own track, then each child track in project order, then New track. Selecting an executor or a track MUST NOT move a cue. Confirming an existing track MUST move the target cues onto it. Dismissing the modal MUST move nothing.

#### Scenario: Executors are listed in project order
- **WHEN** the project has Wash above Main and the user chooses Move exec
- **THEN** the modal shows Wash, then Main, and offers no new executor

#### Scenario: The modal lists that executor's tracks
- **WHEN** the user selects Main and Main has child tracks Drums then Hats
- **THEN** the modal shows Main, Drums, Hats, and New track

#### Scenario: Confirming a child track moves the cues
- **WHEN** the user selects Drums under Wash and confirms
- **THEN** the target cues sit on Drums under Wash

#### Scenario: Dismissing the modal moves nothing
- **WHEN** the user dismisses the modal
- **THEN** every cue stays on its track and no undo step is added

### Requirement: Move track stays on the clicked executor
Move track MUST open one modal that lists the clicked cue's executor's own track, then each of its child tracks in project order, then New track. It MUST NOT list another executor. Confirming an existing track MUST move the target cues onto it. When the clicked cue has no executor, Move track MUST NOT open a modal and MUST NOT write.

#### Scenario: Tracks of the clicked executor
- **WHEN** the clicked cue is on Main, Main has the child Drums, and Wash exists
- **THEN** the modal shows Main, Drums, and New track, and does not show Wash

#### Scenario: A cue with no executor
- **WHEN** the clicked cue has no executor and the user chooses Move track
- **THEN** no modal opens, no cue moves, and no track is created

### Requirement: New track creates one child
New track MUST ask for a name and a color. Confirming a name MUST create one child track under that executor, set that track's color, and move the target cues onto it. The stored name MUST drop leading and trailing spaces. The first child MUST make that executor a folder track. A cleared color MUST leave the track with no custom color. Creating the track and moving the cues MUST be one undo named TCM Move.

#### Scenario: A new child receives the cues
- **WHEN** the user confirms the name Drums and a red color under Main
- **THEN** Main has a child track named Drums, that track is red, and the target cues sit on it

#### Scenario: The first child makes a folder
- **WHEN** Main is a plain track and the user creates Drums under it
- **THEN** Main is a folder track and Drums is its child

#### Scenario: Spaces around the name are dropped
- **WHEN** the user confirms the name " Drums "
- **THEN** the track is named Drums

#### Scenario: No color leaves the track uncolored
- **WHEN** the user confirms a name and a cleared color
- **THEN** the new track has no custom color and the cues sit on it

#### Scenario: Undo removes the new track
- **WHEN** the user undoes TCM Move after creating Drums under a plain Main
- **THEN** Drums is gone, Main is a plain track, and the cues are back on Main

#### Scenario: Move track creates the child on the clicked executor
- **WHEN** the clicked cue is on Main and the user creates Hats from Move track
- **THEN** Hats is a child of Main and the target cues sit on Hats

### Requirement: The move keeps the cue and retargets the marker
The item MUST move to the chosen track at the same time. The marker id, cue number, cue name, command, fade, delay, and cue color MUST stay. When the destination executor differs, the marker name MUST use that executor and MUST keep every other field. When the executor stays, the marker name MUST stay. The selection and the play position MUST stay. The undo MUST be one TCM Move.

#### Scenario: Another executor rewrites the marker
- **WHEN** a cue at 2 seconds whose marker is `{Main} 1 hit` moves onto Wash
- **THEN** the item is on Wash at 2 seconds, the marker id is unchanged, and the marker name is `{Wash} 1 hit`

#### Scenario: The same executor keeps the marker name
- **WHEN** a cue on Main whose marker is `{Main} 1 hit` moves onto Drums under Main
- **THEN** the item is on Drums and the marker name is still `{Main} 1 hit`

#### Scenario: Several cues are one undo
- **WHEN** three selected cues move onto Drums
- **THEN** all three sit on Drums and one undo named TCM Move restores all three

#### Scenario: The play position stays
- **WHEN** the user moves a cue
- **THEN** the selection still contains that cue and the play position is unchanged

#### Scenario: A cue already on the track is not rewritten
- **WHEN** two targets move onto Drums and one of them is already on Drums
- **THEN** the one already there keeps its marker name, the other sits on Drums, and one TCM Move restores the one that moved

#### Scenario: The filter does not follow the cue
- **WHEN** the list is filtered to Main and the cue moves onto Wash
- **THEN** the filter stays Main, the cue leaves that filtered list, and the cue sits on Wash

### Requirement: A no-op move adds no undo
When every target cue already sits on the chosen track, the move MUST NOT rewrite a marker, MUST NOT create a track, and MUST NOT add an undo step.

#### Scenario: The cue is already there
- **WHEN** the only target cue already sits on Drums and the user chooses Drums
- **THEN** the cue stays, the marker name stays, and no undo step is added

### Requirement: A bad track name creates nothing
An empty name, or a trimmed name that matches that executor or one of its child tracks, MUST NOT create a track and MUST NOT move a cue. The user MUST see an English message. No undo step is added.

#### Scenario: An empty name
- **WHEN** the user confirms an empty name
- **THEN** no track is created, the cues stay, and the user sees "The track needs a name."

#### Scenario: The name is taken
- **WHEN** Drums already exists under Main and the user confirms Drums
- **THEN** no second track is created, the cues stay, and the user sees "A track with that name already exists."

#### Scenario: The name is the executor
- **WHEN** the user confirms the name Main for a track under Main
- **THEN** no track is created and the user sees "A track with that name already exists."

### Requirement: A missing cue or marker refuses the move
The marker id is the key. The whole move MUST be refused when a target marker is missing, nil, or negative, when another item that is not a target still references that marker, or when a target item is gone. Nothing is written, no undo step is added, and the user sees an English message.

#### Scenario: The marker is missing
- **WHEN** a target cue is unlinked and the user chooses a track
- **THEN** nothing is written and the user sees "The marker is missing."

#### Scenario: A negative id
- **WHEN** a target id is negative and the user chooses a track
- **THEN** nothing is written and the user sees "The marker is missing."

#### Scenario: Another item still uses the marker
- **WHEN** a second cue item that is not a target references the same marker id
- **THEN** nothing is written and the user sees "Another cue still uses this marker."

#### Scenario: The item is gone
- **WHEN** a target cue's item was removed outside the window
- **THEN** nothing is written and the user sees "The cue is gone."

### Requirement: A missing destination refuses the move
When the chosen executor or track no longer exists at confirm, the move MUST NOT create a track, MUST NOT move a cue, and MUST NOT add an undo step. The user MUST see an English message.

#### Scenario: The executor was removed
- **WHEN** the chosen executor was deleted before a track is chosen
- **THEN** no cue moves and the user sees "The executor is gone."

#### Scenario: The track was removed
- **WHEN** the chosen track was deleted before the move
- **THEN** no cue moves and the user sees "The track is gone."

### Requirement: A failed marker write leaves no half move
When writing a marker name fails, every target cue MUST stay on its previous track, no new track MUST remain, and the user MUST see "The marker write failed."

#### Scenario: The marker cannot be renamed
- **WHEN** the marker write fails while moving a cue from Main to Wash
- **THEN** the cue is still on Main, no track was added, and the user sees "The marker write failed."
