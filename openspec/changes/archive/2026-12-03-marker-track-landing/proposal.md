# Proposal

## Why

Project markers are the cues Timecode Mate already matches by marker id, but they sit on the ruler. The arrange view should show those markers as items on a marker track first, so they can be dragged onto overview sub-tracks without losing the id.

## What Changes

- An executor folder gains a marker sub-track named "Marker". Existing sub-tracks stay.
- Each project marker that is not already linked to a cue item becomes an item on that marker sub-track, at the marker's time, linked to the same marker id.
- Landing does not rewrite the marker name. The 40 Mr24 markers keep their stored names and ids.
- Dragging an item onto another sub-track of the same executor keeps the marker id. Moving the item in time moves that same marker.
- The ruler marker lane is hidden. The markers stay in the project for Timecode Mate.
- The cue-workspace window stays in the repo and is not extended. A shortcut for new cues is out of scope.

## Capabilities

### New Capabilities

- `executor-timeline`: Landing existing project markers as items on an executor's marker sub-track, and keeping each marker id when that item moves. The unarchived `executor-subtracks` change introduces this capability; this change adds the landing and follow behavior.

### Modified Capabilities

## Impact

- The executor host gains a marker sub-track, item creation from existing markers, a position follow for linked markers, and a hidden ruler marker lane.
- Marker names and ids of markers that are only being shown stay as stored.
- `src/session.lua` and the ImGui window are not edited.
