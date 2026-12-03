# Proposal

## Why

A cue's fields used to be written in the item notes, which is the text the notes window edits. They were moved out of the notes, so that window is empty and a save there cannot change the cue. The notes should show the fields again, and a save in that window should update the cue list.

## What Changes

- A cue item's notes carry the cue block again: the timecode command, the cue number, the cue name, the fade, and the delay. The marker id and the cue command stay stored and are not listed. Text that is not one of those lines stays.
- Editing a field in the cue list updates that line. Saving the notes applies the saved lines to the cue. The cue list, the marker name, and the item line follow. Cancelling the notes window, or typing that has not been saved onto the item, changes nothing.
- An empty saved line clears that field. A missing line is written back and does not clear the field. Notes with no field lines get the block written back from the stored fields, and the cue is not deleted.
- The notes do not list the marker id. Saving a marker line does not retarget the cue, and it does not create or delete a marker.
- **BREAKING:** The cue list no longer strips the cue block out of the notes. When REAPER is showing item notes, that block is visible on the item. The item line stays the cue number and the cue name.

Out of scope: editing the cue time or the executor from the notes, a cue-command column in the cue list, turning REAPER's item-notes display on or off, and changing which marker a cue owns.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The notes carry the cue block and stay aligned with the cue list. A saved notes edit updates the cue. The one-time move that strips fields out of the notes is removed.
- `executor-timeline`: The item line stays the cue number and the cue name, and the item notes are allowed to show the cue block.

## Impact

- Cue field storage and the cue-list refresh in `src/cue_fields.lua` and `src/reaper_host.lua`.
- `tests/cue_fields_test.lua`, `tests/cue_host_test.lua`, and the arrange checks that expect the field lines to be absent from the notes.
- The cue-editor requirement that moves legacy note fields once, and the executor-timeline requirement that the field lines are not drawn.
