# Design

## Context

See proposal.md for why. A cue's stored fields live in the item extended state `P_EXT:TCM`. `src/cue_fields.lua` strips those lines out of the item notes on read, and `capture` in `src/reaper_host.lua` writes that strip as one `TCM Migrate` undo. The cue list edits through `host.apply_cue_fields`, which writes the extended state and the marker name inside the caller's undo.

## Goals / Non-Goals

**Goals:**

- The owning item's notes keep the cue block, and a quiet refresh leaves that block equal to the stored fields.
- A cue-list edit updates the edited line inside the edit's existing undo.
- A saved notes change updates the stored fields, the marker name, and the item line as one `TCM Notes` undo.
- A refresh whose notes already match writes nothing.

**Non-Goals:**

- Retargeting a marker from the marker line, or creating and deleting markers from notes.
- A cue-command column. The cue command stays a stored field and is not a notes line.

## Decisions

### Extended state stays the stored record, notes stay the editable copy

`reconcile` compares the notes lines with the extended state. A present line updates that field. An empty line clears it. A missing line keeps the stored field. No field lines at all writes the block back and does not change the fields. The marker id and the cue command stay in the extended state and are not written into the notes. A `marker=` line found in the notes is removed. It supplies an id only when the item has none stored yet, and a negative or unparsable value does not become an id. A `cue_command=` line is removed. It is read only when the item has no stored cue yet.

Rejected: making the notes the only record. A cleared notes window would drop the cue, and every reader of the extended state would have to change. Rejected: keeping the strip, so a notes save never reaches the list.

The invariant is: after a quiet refresh, with no failed marker write pending, the owning item's command, cue number, cue name, fade, and delay lines equal the stored fields, and the notes list neither the marker id nor the cue command. A violation is a cue list and a notes window that disagree after that refresh. `tests/cue_fields_test.lua` and `tests/cue_host_test.lua` detect it.

A list edit splices lines in place and leaves every other line where it was. That write does not open an undo block.

### A refresh may write, once, as TCM Notes

`capture` applies owning-item moves when the batch count is 0. The undo block contains the extended state, the notes, the take name, and, when a stored field changed and the marker exists, the marker rename. Undoing that block restores the previous notes and the previous fields together, so the next refresh does not apply the discarded edit again. A matching refresh does not write. A batched read does not write and retries when the batch ends.

A duplicate item is not an owner. Its notes move is dropped.

A saved edit on an unlinked cue writes the fields and the notes and does not create a marker. The row stays unlinked.

When the marker exists and the rename returns false, the fields and the notes stay as they were, the row is marked unlinked, and the window shows "The marker write failed." once. The same notes text is not written again. A command, number, fade, or cue name that the existing commit rules refuse is put back on its line; the other lines in that save still apply. A cue command line is removed and leaves the stored cue command. That is not a marker-write failure.

Rejected: applying the notes on every frame. The capture already returns the last snapshot while the project state is unchanged, so this pass runs only when that state changes. The budget is zero item writes on an unchanged state, and zero writes when the notes already match. The second read in `tests/cue_host_test.lua` is the check.

### Numbers and commands use the cell rules

Cue number uses `canonical_number` with three places, fade and delay with two. An empty value clears. A non-number keeps the stored value. A command must be empty or Go, Goto, Top, On, Off, or Kill. A cue name that the marker writer rejects keeps the stored value. A cue command line is not stored from notes when the item already has a cue. The arrange follow already moves the fade-in handle from the stored fade on the next state change.

## Risks / Trade-offs

- [Undo of a restored block writes the block again] → The spec requires a missing block to come back. The field-change undo stays, because it restores notes and extended state together.
- [Item notes are visible on the item when REAPER shows them] → The item line stays the cue number and the cue name.
- [A failed rename leaves the saved notes in place] → The row shows the stored fields and stays unlinked until the notes text changes.

## Migration Plan

The next quiet refresh writes the block back onto items whose notes have no field lines and whose extended state already has the cue. One `TCM Notes` undo covers that write. Rollback is reverting this change: the previous read strips the block again and leaves the extended state. No marker is created or deleted by the migration.
