# Proposal

## Why

Editing cues in a separate window means rebuilding the timeline REAPER already has. An executor should be a track the user can split into sub-tracks, so one cue list stays readable in the arrange view, and those cues still reach Timecode Mate as markers.

## What Changes

- An executor is a folder track in the open project. Its name is the Timecode Mate executor.
- The user can add any number of sub-tracks inside that folder. A sub-track is only an overview row. Its name is not the executor.
- A cue is an item on the executor track or on one of its sub-tracks. Dragging the item between those tracks changes only the overview row.
- Each cue is translated into one project marker at the item position. The marker name uses the existing Timecode Mate syntax, and the executor in that name is the folder name.
- Collapsing the folder is REAPER's own overview. This change adds no zoom control.
- The current workspace window, the extstate track list, and the marker-syntax writer stay. Nothing in those paths is removed.

## Capabilities

### New Capabilities

- `executor-timeline`: Executor folder tracks, overview sub-tracks, cues as items, and the translation of those cues into Timecode Mate markers.

### Modified Capabilities

## Impact

- New REAPER host behavior for folder tracks, child tracks, and items, plus a translation into project markers through the existing marker-syntax writer.
- The cue-workspace window and the marker-tracks extstate model are untouched.
- One REAPER project remains one song.
