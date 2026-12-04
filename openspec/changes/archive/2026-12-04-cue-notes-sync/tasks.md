# Tasks

## 1. Keep the cue block in the notes

- [x] 1.1 Replace the strip in `src/cue_fields.lua` with reconcile and an in-place splice. A present line updates that field, an empty line clears it, a missing line keeps the stored field, and no field lines writes the block back. The marker line stays the stored id. A list edit updates lines without opening an undo block. Verify with `tests/cue_fields_test.lua` for round-trip, a legacy block that stays, a plain note, a comma fade, a refused command, a missing fade line, and other text that stays in order. Run `sh scripts/check.sh`.

## 2. Apply a saved block on refresh

- [x] 2.1 In `capture`, apply an owning item's move as one `TCM Notes` undo when the batch count is 0. Write the extended state, the notes, the take name, and the marker name when a stored field changed and the marker exists. A matching refresh and a batched read write nothing. A duplicate item's notes do not change the owner. Verify in `tests/cue_host_test.lua`: the legacy block stays and is one `TCM Notes` step, a second read adds none, a list edit does not add `TCM Notes`, and undoing the notes and the extended state together is not applied again. Run `sh scripts/check.sh`.

## 3. Failed rename and a missing marker

- [x] 3.1 When the marker rename returns false, leave the stored fields and the notes, mark the row unlinked, and show "The marker write failed." once. The same notes text is not written again. A saved edit on an unlinked cue updates the fields and creates no marker. Wire the notice into the cue window. Verify both paths in `tests/cue_host_test.lua`. Run `sh scripts/check.sh`.
