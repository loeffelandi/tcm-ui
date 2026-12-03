# Proposal

## Why

Markers that are not yet arranged as cues should show up on the executor folder itself. A generated child named "Marker" is an extra row. The user adds overview tracks in REAPER when they want them.

## What Changes

- **BREAKING** for the unarchived `marker-track-landing` change: landing no longer creates a child track named "Marker".
- Each project marker that is not already linked to a cue item becomes an item on the executor folder track, at the marker time, linked to the same marker id. The stored marker name stays unchanged.
- A marker whose name contains an executor lands on that folder track.
- When the project has no executor folder, landing creates a folder named "Main" and places those items on it. No child track is created for the landing.
- An item that is already linked to a marker stays on its current track. Landing does not move it and does not delete an existing track.
- Moving a landed item from the folder track onto a sub-track the user created in REAPER keeps the marker id and the stored marker name.
- The cue list, the new-cue action, and hiding the ruler marker lane stay as they are.

## Capabilities

### New Capabilities

- `executor-timeline`: Where unlinked project markers land. `marker-track-landing` added a "Marker" child for this and is not archived yet. This change removes that child and lands the items on the folder track. Archive `marker-track-landing` before this change so the removal applies to the main spec.

### Modified Capabilities

## Impact

- The landing plan and the host path that inserts a "Marker" child.
- Tests that expect that child.
- Items already sitting on a "Marker" child in an open project stay there until the user moves them in REAPER.
- `scripts/tcm-ui.lua` is not edited.
