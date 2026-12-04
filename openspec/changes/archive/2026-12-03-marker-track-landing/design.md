# Design

## Context

See proposal.md for why. `executor-subtracks` already creates a folder, stores a cue as an item, and links a marker id in the item notes. `sync_executors` rewrites marker names through `marker_syntax.write` and deletes owned ids whose items are gone. The cue-workspace window is the only deferred script. The 40 Mr24 markers are not cue items.

## Goals / Non-Goals

**Goals:**

- Add the marker sub-track and the landing items without a second marker.
- Follow item position with the linked marker id, and leave the stored name alone.
- Run that follow outside the cue-workspace window.

**Non-Goals:**

- A shortcut that creates a new cue. The window, `src/session.lua`, and `marker_syntax.write`'s order stay as they are.
- Rewriting a marker name because it was shown or dragged.
- Applying the project start offset.

## Decisions

### The marker track is the first child

Landing inserts one child named "Marker" under the executor folder, with folder depth 0, ahead of the existing children. The child that already closes the folder keeps depth -1. A folder that already has a child named "Marker" is reused.

A marker whose parsed executor matches a folder lands on that folder's marker track. A marker with no executor lands on the first folder. No folder at all creates "Main" and then "Marker".

Alternative: one project-level track outside every executor. Rejected. A drag from that track onto Drums would be the moment the cue joins an executor, and the user described the marker track as the row they move off onto the other sub-tracks.

### Landing links the existing marker

Each unlinked marker becomes one empty item at `D_POSITION` equal to the marker time, length 0.5. The length is only the grab width. The take name is the parsed cue name, or the raw marker name when the cue name is empty. The notes use the existing cue fields plus `marker=<id>`. Markers that already appear in some cue item's notes are skipped. Landing does not call `marker_syntax.write` and does not add these ids to the owned-delete set, so a later explicit sync cannot treat a missing item as a reason to delete a marker that was only being shown.

Alternative: call the existing sync after creating the items. Rejected. That sync writes the canonical name and would turn "Hero" into a `{Main}` name.

### Position follow is time only

A deferred pass reads cue items inside executor folders. When an item's position differs from its linked marker's position, it sets that marker's position and writes the previous name back. Length changes are ignored. The pass does not create or delete markers.

Alternative: call `sync_executors` on each frame. Rejected. That rewrites names and deletes owned ids.

### The arrange script is headless

A new script starts the landing once, hides the ruler marker lane, and defers the position follow. It does not create an ImGui context and does not edit `scripts/tcm-ui.lua`. The lane action is resolved by action name. Markers are not deleted.

Alternative: hide the lane by deleting the markers. Rejected. Timecode Mate matches the ids.

## Risks / Trade-offs

- [Position follow runs during a drag] → The marker id stays. Intermediate times match the item the user is moving.
- [An explicit sync later rewrites names] → Landing does not put the shown ids in the owned-delete set. Name rewrite remains the existing sync, which this change does not invoke.
- [Inserting "Marker" breaks the folder] → Only the new child uses depth 0. The closing child is left at -1.

## Migration Plan

Running the arrange script on an open project adds the marker track and the items in one undo block. Undo removes that block. Markers that were already in the project remain either way. Removing the script leaves the items and the hidden lane as REAPER state.

## Open Questions

None. The shortcut for a new cue is a later change.
