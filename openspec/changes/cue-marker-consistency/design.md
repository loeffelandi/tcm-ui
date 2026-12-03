# Design

## Context

`scan_project` reads every item, trusts the stored `marker=` id, and puts the result in the snapshot. `read_markers` already returns every project marker, but the scan never compares the two. `cue_by_marker` returns the first cue with an id, `delete_cue` always deletes the marker, and `add_cue_item` re-reads the snapshot after `invalidate()`, which is a no-op inside a batch. `read_cue_fields` writes the legacy note fields into extended state while it reads. `marker_landing.plan` adds "Main" whenever no executor name exists, before it knows whether any marker will land.

## Goals / Non-Goals

**Goals:**

- A missing, duplicated, or unlinked marker is visible and cannot silently swallow an edit.
- Deleting a cue cannot orphan another cue's marker.
- A new cue gets the planned length in every path.
- Landing creates a track only when it lands an item.
- A legacy field move is undoable and happens once.

**Non-Goals:**

- Letting one item own several markers, or one marker several rows.
- Repairing duplicates automatically. The window reports them; the user decides.
- Changing the storage format.
- Changing the frame-rate default. `project-frame-rate` already specifies it.

## Decisions

**1. Link state lives in the snapshot.**
`scan_project` builds `marker_by_id` from `read_markers`, then classifies each cue item:

- `ok`: the marker id exists and no earlier item claimed it.
- `missing`: a marker id is stored but the project has no such marker.
- `duplicate`: the id was already claimed by an earlier item.

Items with cue fields and no marker id are not cues and are skipped. Duplicate items are not added to `cues`; their count is stored on the snapshot. The window shows the count, so a copied cue is reported instead of silently sharing a row identity.
Alternative rejected: key rows by item GUID. Selection, edit tokens, jump, and delete are all marker-id based; changing that identity is a separate change.

**2. Edits and deletes check the link state.**
`apply_cue_fields`, `apply_cue_time`, and `set_cue_color` return `accepted = false, reason = "unlinked"` when the cue is not `ok`, and the window shows the reason. `delete_cue` skips `DeleteProjectMarker` when another cue in the snapshot carries the same id. `relink_cue` creates a new marker at the item time, writes the new id into extended state, and runs in one undo block. The old id is dropped.
Alternative rejected: recreating missing markers during the scan. A read must not create markers, and a wrong recreation would move a cue.

**3. A structural write forces a fresh snapshot inside a batch.**
`add_cue_item` sets a `structure_dirty` flag. `capture` honors that flag even when `batch > 0`, so `lengths_for` sees the new cue. Text edits keep the batch fast path. The landing loop is made two-phase in the frame-budget change so it does not rescan per item.
Alternative rejected: appending a synthetic cue to the snapshot before planning. It duplicates the planner input shape and drifts from `scan_project`.

**4. Marker write failures are return values.**
`add_marker` returns `nil` when `AddProjectMarker2` gives a negative id. `set_marker` returns the boolean from `SetProjectMarker3`. `remember_marker` only runs after a success. `add_cue_item` refuses a `nil` marker id and creates no item.
Alternative rejected: checking the marker list after the write. It costs a full marker enumeration per edit to learn something the API already returned.

**5. Landing plans a track only for a landed item.**
`marker_landing.plan` adds "Main" only when at least one unlinked marker exists. `land_markers` returns before `ensure_folder` when `planned.items` is empty.
Alternative rejected: filtering empty tracks in `land_markers`. The plan would still claim a track that the user then has to delete.

**6. Legacy migration runs after the scan, in one guarded step.**
`read_cue_fields` reports whether it moved fields instead of writing. `scan_project` collects the moves and applies them in one `Undo_BeginBlock("TCM Migrate")`/`EndBlock` after the item loop. When `batch > 0`, the scan leaves legacy notes untouched and retries on the next quiet scan, which avoids nesting an undo block inside an edit block. Once the fields are in extended state, the notes are empty and no second move happens.
Alternative rejected: migrating on first write only. It contradicts the storage task in `arrange-executor-display`, which reads the notes and writes them across.

## Risks / Trade-offs

- Ignoring duplicate items removes them from the timeline plan until the user fixes them → the window reports the count, so the state is visible.
- Re-create assigns a new marker id, so a copied item that still carries the old id becomes missing → reported as a duplicate/missing pair; the user deletes or re-creates it.
- A scan during an open undo block postpones migration → the next frame outside a batch migrates; no data is lost.
- Forcing a snapshot on every structural write is still O(n²) across a bulk add → the frame-budget change makes landing two-phase.

## Migration Plan

No format change. Existing items migrate on their first quiet scan; the move is undoable.

## Open Questions

None.
