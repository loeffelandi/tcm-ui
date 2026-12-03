# Design

## Context

See proposal.md for why. The workspace view is one flag list plus one optional peak cache (`Session:view` returns `waveform_lanes = 1`). Peaks are read from the selected arrange item only when the user sets a guide. The cue-workspace design rejected a lane per track so the window would match CuePoints. This change reverses that layout choice. Marker names and track membership stay in the existing model.

## Goals / Non-Goals

**Goals:**

- Project the same markers into lanes without a new stored structure.
- Draw one program waveform, placed on the shared time axis, in every visible lane.
- Keep the timecode item out of the lane list and out of the automatic waveform.

**Non-Goals:**

- Generating linear timecode in REAPER.
- Showing the project start offset in the readout.
- A different waveform for each marker track.

## Decisions

### Lanes are a view

`Session:view` returns lanes in track-list order, then a neutral lane when any visible marker has no track. Each lane carries its flags and a reference to the same peak columns. Hiding a track drops its lane. The window draws one horizontal band per lane and one playhead across the stack.

Alternative: store lanes in project extstate. Rejected. A lane is the track the marker already belongs to.

### One waveform, aligned to the item

The host reports project items as plain records: track name, video or audio, position, length, and a way to read peaks for one item. A pure function picks the program item. Peaks are sampled across that item and drawn from its project position for its length, on the same axis as the flags.

Alternative: stretch one peak buffer across the whole visible span. Rejected. A video that does not start at zero would drift away from the flags.

### The program item

Automatic choice: the first video item whose track is not timecode. A track is timecode when its name begins with `TC` or contains `LTC` as a word. Mr24's video is the program item; the track `TC Mr24h` is not. The user can replace that choice with the selected item when it is not timecode. A timecode selection returns false and leaves the choice in place. Clearing the choice returns to the automatic item. A project with no video and no user choice draws no peaks.

Alternative: keep peaks empty until the user presses the guide button. Rejected. The Mr24 window then shows flags and no song, which is the gap this change closes.

### The single flag axis stays rejected

Alternative: every flag on one row over one waveform, which is the current window and the CuePoints reference. Rejected. Tracks that share an executor still need their flags in separate rows. The cost is a taller timeline.

### Chips stay

The lane header shows the track. The chip and the row stay the hide control already specified. This change does not remove them.

## Risks / Trade-offs

- [Many lanes in a long show] → The lane stack scrolls inside the timeline. The cue name is drawn on the flag.
- [Peak reads during playback] → Cache columns for the program item and rebuild only when the item or the zoom changes.
- [`cue-workspace` is not archived] → This delta modifies that draft. Archive `cue-workspace` before this change so the requirement headers meet a main spec.

## Migration Plan

No project data moves. The previous window is the rollback: one flag row and a manual guide. Existing extstate for tracks and membership is unchanged.

## Open Questions

None. The project start offset stays out of this change.
