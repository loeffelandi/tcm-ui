# Design

## Context

See proposal.md for why. The arrange view already has folder tracks, items, and drag between tracks. `src/marker_syntax.lua` already writes the Timecode Mate marker name. The cue-workspace window and the extstate track list stay as they are.

## Goals / Non-Goals

**Goals:**

- Represent one executor as one REAPER folder track, with any number of child tracks for overview.
- Store each cue as an item on that folder or on a child, and sync those items to project markers.
- Leave markers that this sync does not own untouched, including the 40 Mr24 markers.

**Non-Goals:**

- Removing or rewriting the cue-workspace window, `src/session.lua`, or the extstate track model.
- A custom zoom control. Collapsing the folder is REAPER's overview.
- Generating LTC, transport buttons, and the project start offset.
- Treating the sub-track name as the executor.

## Decisions

### The folder track is the executor

The host creates a track with folder depth 1 and child tracks under it. The last child closes the folder. The folder name is the only executor string passed to the marker writer. Several children are how one cue list is split for overview. Collapsing the folder hides them.

Alternative: several folder tracks that share one executor name. Rejected. The example is one Main list with a Drums row and an Other row. Alternative: a sub-track whose own name is the executor. Rejected. That name is only the overview label.

### A cue is an item

An item can sit on a track and can be dragged to another track. The item name is the cue name, so the row shows that label. The remaining fields and the linked marker id live in the item notes. The item length is a short visual width and is not the fade.

Alternative: the cue is only a project marker. Rejected. A marker sits on the ruler, so it cannot be dragged onto Drums or Other.

### Sync is an explicit pass

A pure function plans the pass from cue records, the set of marker ids this path owns, and the markers already in the project. The folder name is copied into the cue's executor field before `marker_syntax.write`. An owned id that still has a cue is updated. An owned id whose cue is gone is deleted. Any other marker is left alone. The owned id set is stored in project extstate so a deleted item still identifies its marker.

Alternative: rewrite markers on every frame. Rejected. A drag would fight the sync, and an unrelated marker could be caught in the rewrite.

### The current window stays

This path is a new module and a host entry point. It does not call the session view and does not delete the ImGui window.

## Risks / Trade-offs

- [The item and the marker both show the cue] → The track is the overview. The marker is the downstream copy. Sync is the only writer of owned markers.
- [The user nests or renames tracks by hand] → Sync reads the folder structure as it is. A child of Main uses Main. A track outside every executor folder is not a cue source.
- [Owned ids and items drift] → The extstate set is the delete list. Ids are added only when this sync creates a marker.

## Migration Plan

Existing projects gain no tracks and no marker writes until the user creates an executor and syncs. Removing the new module leaves items, folders, and already written markers in the project file. The cue-workspace window still opens.

## Open Questions

None. The project start offset stays out of the marker position. The cue time is the item position in the project.
