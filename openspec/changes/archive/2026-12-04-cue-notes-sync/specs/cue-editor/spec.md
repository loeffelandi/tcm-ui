# Spec Delta

## REMOVED Requirements

### Requirement: A legacy field move is one undo step
**Reason**: The cue block stays in the item notes. A read no longer strips those lines out.
**Migration**: Notes that already contain the block are kept. Notes with none of the field lines get the block written back from the stored fields.

## MODIFIED Requirements

### Requirement: A cue whose marker is gone stays visible as unlinked
When a cue item stores a marker id that no project marker has, the row MUST stay visible and MUST be marked unlinked. Editing its fields, time, or color from the cue list MUST be refused with an English message. Saving the owning item's notes MUST update the stored fields from the saved lines and MUST NOT create a marker. The row MUST stay unlinked.

#### Scenario: The marker was deleted in REAPER
- **WHEN** a cue item stores marker id 19 and no project marker has id 19
- **THEN** the row says it is unlinked and no marker is created

#### Scenario: An edit on an unlinked row
- **WHEN** the user edits the cue name of an unlinked row in the cue list
- **THEN** nothing is written and the row reports that the marker is missing

#### Scenario: A notes save on an unlinked cue
- **WHEN** the user saves the owning item's notes with a new cue name and marker 19 is gone
- **THEN** the row shows that cue name, the row stays unlinked, and no marker is created

## ADDED Requirements

### Requirement: The owning item notes carry the cue block
A cue is keyed by its marker id. The first item that carries that id owns the notes. Those notes MUST list the command, cue number, cue name, fade, and delay, one field on each line. A value MAY be empty. The notes MUST NOT list the marker id or the cue command. Lines that are not these fields MUST stay in their existing order.

#### Scenario: The notes show the stored fields
- **WHEN** a cue's marker id is 19, its command is Go, its cue number is 4, its cue name is hit, its fade is 2, and its delay is 0.5
- **THEN** the owning item's notes list `command=Go`, `cue_number=4`, `cue_name=hit`, `fade=2`, and `delay=0.5`, and do not list `marker=` or `cue_command=`

#### Scenario: Other note text stays
- **WHEN** the owning item's notes also contain the line "keep this"
- **THEN** that line stays, and the cue block stays

#### Scenario: A copied item is not a second editor
- **WHEN** a later item carries the same marker id and its notes are saved with another cue name
- **THEN** the cue name is unchanged and the owning item's notes are unchanged

#### Scenario: A plain item is left alone
- **WHEN** an item's notes are "just a note" and it carries no marker id
- **THEN** the notes stay "just a note" and the cue list does not show it

#### Scenario: Two cues stay independent
- **WHEN** two cues are in the open project and the user saves a new fade on one owning item
- **THEN** the other cue's notes and fade are unchanged

### Requirement: A cue-list edit updates that notes line
Editing a cue's command, cue number, cue name, fade, or delay from the cue list MUST update that field's line on the owning item. Editing the cue command MUST NOT add a cue command line. Every other line MUST stay. A missing line MUST be added. The write MUST be part of that edit's undo and MUST NOT add a second step. The edit MUST NOT move the item or change the marker id.

#### Scenario: Fade becomes 2
- **WHEN** the user sets the fade to 2 in the cue list and the notes contain "keep this"
- **THEN** the notes contain `fade=2` and "keep this", and the marker id is unchanged

#### Scenario: The same undo covers the line
- **WHEN** the user renames one cue from the Name cell
- **THEN** the notes show the new cue name and the only new undo step is the rename

### Requirement: A saved notes edit updates the cue
The cue list MUST apply notes after they have been saved onto the owning item. Text that is still only in the notes window, and cancelling that window, MUST leave the cue unchanged. A saved field line MUST update that stored field, the cue list, the marker name, and the item line. The item time and the marker id MUST stay. A save that changes no stored field MUST NOT add an undo step.

#### Scenario: Saving the fade updates the list
- **WHEN** the owning item's saved notes set `fade=2` on a `{Main}` cue whose command is Go, whose cue number is 4, and whose cue name is hit
- **THEN** the cue list shows fade 2 and the marker name is `{Main} <Go> 4 hit [fade=2]`

#### Scenario: Typing is not applied
- **WHEN** the notes window shows a new fade and the item notes have not been saved
- **THEN** the cue list still shows the stored fade

#### Scenario: Cancel leaves the cue
- **WHEN** the user cancels the notes window
- **THEN** the stored fields, the marker name, and the item time are unchanged

#### Scenario: The same save twice adds one step
- **WHEN** the saved notes already match the stored fields and the cue list refreshes
- **THEN** no undo step is added and the notes are not rewritten

### Requirement: An empty line clears and a missing line comes back
An empty saved field line MUST clear that stored field. A field line that is absent while another field line is present MUST keep the stored field, and that line MUST be written back. A marker line in the notes MUST be removed and MUST NOT change which marker the cue owns.

#### Scenario: An empty fade clears it
- **WHEN** the user saves `fade=` on a cue whose marker name is `{Main} [fade=2]`
- **THEN** the stored fade is empty and the marker name is `{Main}`

#### Scenario: A deleted fade line comes back
- **WHEN** the user saves the notes without a fade line and the stored fade is 2
- **THEN** the stored fade is 2 and the notes contain `fade=2`

#### Scenario: A marker line is left out
- **WHEN** the owning marker id is 19 and the user saves `marker=4`
- **THEN** the notes do not list `marker=`, the cue still owns marker 19, and no marker is created or deleted

### Requirement: Saving the notes is one undo
A saved notes edit that changes a stored field MUST be one undo step named TCM Notes. That step MUST cover the stored fields, the marker name, the item line, and the notes. Undoing it MUST restore the previous notes and the previous fields together. A later refresh MUST NOT apply the undone edit again.

#### Scenario: One step covers the save
- **WHEN** the user saves a new cue name in the notes
- **THEN** one undo step named TCM Notes exists

#### Scenario: Undo restores the notes and the name
- **WHEN** the user undoes that TCM Notes step
- **THEN** the notes and the cue name are the previous values, and a refresh leaves them there

### Requirement: Notes with no field lines keep the cue
When the owning notes contain none of the command, cue number, cue name, fade, or delay lines, a refresh MUST write the block from the stored fields and MUST keep the other text. The stored fields, the marker name, the marker id, and the item time MUST stay. The write MUST be one undo step named TCM Notes. A refresh that still finds none of the field lines MUST write the block again.

#### Scenario: Empty notes get the block back
- **WHEN** a cue's notes are "keep this" and the cue list refreshes
- **THEN** the notes contain the cue block and "keep this", and the cue fields are unchanged

#### Scenario: Undo does not leave the block missing
- **WHEN** the user undoes that restore and the cue list refreshes
- **THEN** the notes contain the cue block again and the cue fields are unchanged

### Requirement: A saved line uses the same field rules
A saved cue number, fade, or delay MUST be stored with the same rules as a commit in that cell. A saved command MUST be empty or one of Go, Goto, Top, On, Off, and Kill. A cue name the marker syntax rejects MUST be left unchanged. A refused line MUST be written back, and every accepted line in that save MUST still be stored. No extra error is shown for a refused line. A cue command line MUST be removed and MUST NOT change the stored cue command.

#### Scenario: A comma fade is stored as a point
- **WHEN** the user saves `fade=2,50` on a cue whose marker name is `{Main}`
- **THEN** the stored fade is 2.5 and the notes contain `fade=2.5`

#### Scenario: A bad command is put back
- **WHEN** the stored command is Go and the user saves `command=Bump` together with `fade=2`
- **THEN** the stored command is Go, the stored fade is 2, and the notes contain `command=Go`

#### Scenario: A rejected cue name is put back
- **WHEN** the stored cue name is hit and the user saves a cue name that contains `{`
- **THEN** the stored cue name is hit and the notes contain `cue_name=hit`

#### Scenario: A cue command line is left out
- **WHEN** the stored cue command is Top and the user saves `cue_command=Other`
- **THEN** the stored cue command is Top and the notes do not list `cue_command=`

### Requirement: A failed marker write is not retried
When the marker exists and its name cannot be written, the stored fields MUST stay unchanged, the saved notes MUST stay, and the row MUST be marked unlinked. The user MUST see that the marker write failed. A later refresh MUST NOT write again while the notes text is unchanged. A marker line MUST NOT create a marker, and the user sees no error for that line.

#### Scenario: The marker name cannot be written
- **WHEN** the user saves a new fade and the marker name cannot be written
- **THEN** the stored fade is unchanged, the row is unlinked, and the user sees that the marker write failed

#### Scenario: The same notes do not retry
- **WHEN** the cue list refreshes again and the notes text is unchanged
- **THEN** no further marker write is attempted and no undo step is added

#### Scenario: A negative marker line creates nothing
- **WHEN** the owning marker id is 19 and the user saves `marker=-1`
- **THEN** the notes do not list `marker=`, the cue still owns marker 19, and no marker is created
