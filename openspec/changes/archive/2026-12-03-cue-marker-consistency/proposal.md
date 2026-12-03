# Proposal

## Why

A cue is one project marker plus one media item, but the two can drift apart. Deleting a marker in REAPER leaves a row that looks editable and silently drops every field edit. Copying a cue item copies its marker id, so two items claim one marker. A cue added from the row menu inside a batch gets a fallback length because the snapshot predates the item. Landing an empty project creates a "Main" track with nothing in it. Moving legacy item notes to extended state writes the project during a read, without an undo step.

## What Changes

- The scan reconciles stored marker ids with the project markers. A cue whose marker is gone stays visible, is marked unlinked, refuses edits, and offers Re-create marker. An item with cue fields but no marker id is not a cue and does not join the timeline plan.
- One marker id belongs to one cue item. A second item with the same id does not get a second row; the window reports how many such items it ignored.
- Delete removes a marker only when no other cue item references it.
- A failed marker add or update is reported and leaves the row unlinked instead of caching a marker that does not exist.
- Adding a cue above or below uses the executor timeline length also when the add runs inside one undo block.
- Landing a project with no unlinked marker creates no track.
- Moving legacy note fields to extended state is one undo step with an English name, happens at most once per item, and keeps other note text.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: an unlinked or duplicated cue is visible and safe, a failed marker write is reported, the menu keeps a shared marker, and a legacy field move is undoable.
- `executor-timeline`: landing an empty project creates no track, and deleting a cue keeps a marker that another cue still references.

## Impact

- `src/reaper_host.lua`: `scan_project`, `read_cue_fields`, `apply_cue_fields`, `add_cue_item`, `delete_cue`, `add_marker`, `set_marker`, `remember_marker`.
- `src/marker_landing.lua`: no track without an item.
- `scripts/tcm-cues.lua`: the unlinked row state, the Re-create marker menu entry, the ignored-duplicate count.
- Existing tests for item storage and landing; a new host-level test with a fake API for claimed ids.
