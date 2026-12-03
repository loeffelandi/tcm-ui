# Design

## Context

See proposal.md for why. ReaImGui 0.10 is installed. There is no UI code. Change `ma2-marker-tracks` owns track membership and marker names and is not implemented. This window only displays a view model and follows REAPER's transport.

## Goals / Non-Goals

**Goals:**

- Draw the CuePoints arrangement inside a dockable ReaImGui window: track list, chips, one timeline, marker table, timecode readout.
- Drive the playhead, readout, and follow behavior from REAPER's play state and cursors.
- Keep time formatting and time-to-pixel math pure, so they can be tested without REAPER.

**Non-Goals:**

- Parsing or writing TimecodeMAte names.
- Editing track membership. The window receives tracks and markers.
- Replacing or re-theming the arrange view.
- One waveform lane per track.

## Decisions

### The window is ReaImGui docked in REAPER

The workspace is one ReaImGui window. Docking into a REAPER docker is the default, so it can sit beside the arrange view. The script is `scripts/tcm-ui.lua`. It loads the plain modules and stays open with `reaper.defer`, the same loop shape Ultraschall uses for ReaGirl. Transport, item selection, and the edit cursor stay REAPER's. This is also the editor for change `ma2-marker-tracks`.

Alternative: skin the arrange view to look like CuePoints. Rejected, because the track list, the shared flag timeline, and the marker table are not the arrange view. Alternative: a window outside REAPER. Rejected, because the workspace has to sit in the same session as the song.

### Flags share one time axis

Tracks are rows and chips. Markers are colored flags on one ruler, over one guide waveform. That is the CuePoints picture the spec locks in.

Alternative: a stacked lane per track, each with its own waveform. Rejected for this slice. It separates flags more clearly and it does not match the reference.

### A view model feeds the window

The window draws `{name, color, executor, visible}` tracks and `{track, time, label, fade}` markers. The acceptance fixture is the 40 Mr24 markers with no track. A second fixture, two tracks sharing one executor, checks the row layout. Replacing either fixture with the project store does not change the drawing.

### Peaks come from the guide item

On demand, cache peak columns for the guide take and draw them behind the flags. No guide means no peaks. The user sets the guide from the item selected in the arrange view.

### Time display is project time

Format seconds as hours:minutes:seconds:frames with the project frame rate. Use 30 when the project frame rate is unset. The table and the large readout share that function.

## Risks / Trade-offs

- [Shared axis hides overlapping flags] → The table and the track color still tell them apart. Stacked lanes stay a later change if this feels too tight.
- [Peak queries every frame] → Cache columns for the current zoom and rebuild only when the guide or the zoom changes.
- [Fixture data drifts from the real model] → The fixture uses the same fields the spec names, and the real store replaces it in one place.

## Migration Plan

No stored UI state in this slice. Dock position can follow ReaImGui's default. Removing the window leaves the project untouched.

## Open Questions

- None that change this spec. Whether hidden tracks are remembered with the project can wait until the real store exists.
