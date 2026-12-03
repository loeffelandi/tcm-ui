# Tasks

## 1. Classify the link between item and marker

- [x] 1.1 Add `src/cue_links.lua` with a pure `classify(items, markers)` that returns the linked cues, the missing-marker cues, the duplicate count, and the items without a marker id. The first item in track order owns an id; a later item with that id is a duplicate. Add `tests/cue_links_test.lua` for linked, missing, duplicate, no-id, and empty input. Run the new test and `sh scripts/check.sh`.
- [x] 1.2 Use the classifier in `src/reaper_host.lua` `scan_project`. Store `link` on each row, the duplicate count on the snapshot, and skip items without a marker id. Run `sh scripts/check.sh` and confirm the Mr24 fixture still yields 40 rows.

## 2. Show and repair an unlinked cue

- [x] 2.1 Make `apply_cue_fields`, `apply_cue_time`, and `set_cue_color` return `accepted = false, reason = "unlinked"` for a row that is not linked. Add `host.relink_cue` that creates a marker at the item time from the stored fields, writes the new id, and runs in one undo block. Verify with a focused test if the fake host exists; otherwise verify in REAPER that an edit on a deleted marker reports the missing marker and Re-create restores a linked row.
- [x] 2.2 Add the unlinked state and the Re-create marker entry to the row menu in `scripts/tcm-cues.lua`. Show the ignored duplicate count in the toolbar or status line. Verify in REAPER: delete a marker, reopen the list, confirm the row state, the refused edit, Re-create, and one undo step; copy a cue item and confirm the duplicate count.
- [x] 2.3 Change `delete_cue` to skip the marker delete when another cue in the snapshot carries the same id. Verify in REAPER: copy a cue item, delete the owning row, confirm the marker stays and the other item owns it after the next scan.

## 3. Report a failed marker write

- [x] 3.1 Return `nil` from `add_marker` on a negative id, return the result of `SetProjectMarker3` from `set_marker`, and call `remember_marker` only after a success. Make `add_cue_item` refuse a `nil` marker id. Extend the host test or verify in REAPER with a simulated failure that the row reports unlinked and no marker is cached.

## 4. Plan the new cue length inside a batch

- [x] 4.1 Set a `structure_dirty` flag in `add_cue_item` and let `capture` honor it while a batch is open. Verify in REAPER: add above and below between cues with a 4 second gap and confirm the new item length follows the executor plan, not half a second. Run `sh scripts/check.sh`.

## 5. Land nothing on an empty project

- [x] 5.1 Make `marker_landing.plan` add "Main" only when at least one unlinked marker exists, and return early from `land_markers` when there is no planned item. Add the empty-project case to `tests/marker_landing_test.lua`. Run `sh scripts/check.sh`.

## 6. Make the legacy field move undoable

- [x] 6.1 Turn `read_cue_fields` into a read that reports a needed move instead of writing. In `scan_project`, collect the moves and apply them in one `Undo_BeginBlock("TCM Migrate")`/`EndBlock` after the item loop. Skip the move while `batch > 0` and retry on the next quiet scan. Verify in REAPER with an item whose notes carry the fields: one undo step, other notes kept, marker name and time unchanged, and a second open adds no step.

## 7. Decision record

- [x] 7.1 Create an ADR with `adr new` that records the rule that a read never creates or deletes a marker and that repair is an explicit, undoable action. Name the rejected alternative (reconcile during the scan) and the cost (stale rows until the user repairs). Link it to ADR 0002 with `adr link` as related. Keep status Proposed until the change is accepted.

## 8. Checks

- [x] 8.1 Run `sh scripts/check.sh` and record the result. The main `cue-editor` and `executor-timeline` specs are updated by `openspec archive` after verification. `sh scripts/check.sh` passed: every `tests/*_test.lua` printed ok, including `cue_links_test.lua`, `cue_host_test.lua`, and `marker_landing_test.lua`.
