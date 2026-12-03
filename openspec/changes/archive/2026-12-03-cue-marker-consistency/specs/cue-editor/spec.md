# Spec Delta

## ADDED Requirements

### Requirement: A cue whose marker is gone stays visible as unlinked
When a cue item stores a marker id that no project marker has, the row MUST stay visible and MUST be marked unlinked. Editing its fields, time, or color MUST be refused with an English message.

#### Scenario: The marker was deleted in REAPER
- **WHEN** a cue item stores marker id 19 and no project marker has id 19
- **THEN** the row says it is unlinked and no marker is created

#### Scenario: An edit on an unlinked row
- **WHEN** the user edits the cue name of an unlinked row
- **THEN** nothing is written and the row reports that the marker is missing

### Requirement: Re-create marker restores the link
The row menu MUST offer Re-create marker for an unlinked row. Re-create MUST create a project marker at the item time with the canonical name from the stored fields, link the new marker id to the item, and use one undo step.

#### Scenario: Re-create the marker
- **WHEN** the user chooses Re-create marker on an unlinked row
- **THEN** a marker exists at the item time with the canonical name from the stored fields and the item links it

#### Scenario: Undo the re-creation
- **WHEN** the user undoes a Re-create marker step
- **THEN** the item is unlinked again and the created marker is gone

### Requirement: An item without a marker id is not a cue
An item that carries cue fields but no marker id MUST NOT be drawn as a cue and MUST NOT take part in the timeline plan.

#### Scenario: The marker line is missing
- **WHEN** an item carries cue fields but no marker id
- **THEN** the cue list does not draw it and the timeline plan does not use it

### Requirement: One marker belongs to one cue
The first cue item that carries a marker id MUST own that marker. A later item with the same id MUST NOT become a second row. The window MUST report how many such duplicate items it ignored. Deleting the owner MUST keep the marker while another item still references its id; that item MUST own the marker on the next scan.

#### Scenario: A copied cue item
- **WHEN** two items carry marker id 19
- **THEN** one row shows cue 19 and the window reports one ignored duplicate

#### Scenario: The owner is deleted
- **WHEN** the owner of a shared marker id is deleted and the other item still carries that id
- **THEN** the marker stays and the other item owns it on the next scan

### Requirement: A failed marker write is reported
When adding or updating a project marker fails, the system MUST NOT cache a marker that does not exist. The row MUST be marked unlinked and the user MUST see that the write failed. A new cue MUST NOT look linked when its marker could not be created.

#### Scenario: The marker cannot be added
- **WHEN** the marker add returns a failure while creating a cue
- **THEN** the item is reported as unlinked and no marker id is stored

### Requirement: A legacy field move is one undo step
When an item still carries cue fields in its notes, the system MUST move those fields to the item extended state at most once. The move MUST be one undo step with an English name, MUST keep note text that is not a cue field, and MUST NOT change the marker name or the item time.

#### Scenario: The first read of a legacy item
- **WHEN** a cue item carries its fields in notes and the cue list reads it
- **THEN** the extended state carries the fields, the other note text stays, and one undo step named in English covers the move

#### Scenario: The second read
- **WHEN** the same item is read again
- **THEN** no second undo step is added and the stored fields are unchanged

## MODIFIED Requirements

### Requirement: The menu deletes the cue
The menu MUST offer Delete. Delete MUST ask in English whether to delete this cue, or these cues when more than one would be removed, and MUST remove them only after confirmation. When the clicked cue is selected and more than one cue is selected, Delete MUST remove every selected cue. When the clicked cue is not selected, Delete MUST remove only that cue. Delete MUST NOT rewrite the names of the cues that remain. A marker MUST be removed only when no other cue item references its id.

#### Scenario: Delete asks before it removes a cue
- **WHEN** the user chooses Delete and declines the question
- **THEN** the cue stays

#### Scenario: Delete removes one cue
- **WHEN** the user deletes a cue that is not selected and confirms
- **THEN** that cue's item and marker are gone and the other cues keep their names

#### Scenario: Delete removes the selection
- **WHEN** three cues are selected and the user deletes from the menu of one of them and confirms
- **THEN** all three cues are gone

#### Scenario: A shared marker stays
- **WHEN** the user deletes the owner of a marker id that a second item still carries
- **THEN** the item is gone and the marker stays
