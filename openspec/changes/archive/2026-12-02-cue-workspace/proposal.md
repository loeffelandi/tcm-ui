# Proposal

## Why

The marker fields need a place that can be read at a glance while a song plays. CuePoints is the visual reference: one dark workspace with the tracks on the left, the song and its flags in the center, and the cue list on the right. That workspace lives inside REAPER, beside the arrange view. The first session it has to show is `docs/Mr 24h/Mr24.RPP`: 40 markers and no tracks yet.

## What Changes

- A dockable workspace window inside REAPER, laid out like CuePoints: track list, shared timeline, marker table, and a large timecode readout.
- Tracks appear as colored rows. The executor, when set, is secondary text on the row. It is not the row's title.
- The timeline shows one guide waveform, a playhead that follows REAPER, and one flag per marker on that shared time axis. A marker with no track uses a neutral flag and an empty track cell.
- The marker table lists time, track, label, and fade for the markers currently in view.
- REAPER's arrange view remains the audio editor. This window does not replace it.
- Out of scope: writing TimecodeMAte marker names (change `ma2-marker-tracks`), grandMA3, AI hit detection, and console sync.

## Capabilities

### New Capabilities

- `cue-workspace`: The dockable REAPER window that shows tracks, the shared timeline, and the marker table.

### Modified Capabilities

- None. `marker-tracks` and `marker-syntax` are still only drafts under `ma2-marker-tracks` and are not main specs.

## Impact

- New ReaImGui 0.10 window in this repo. No UI code exists yet.
- Reads REAPER transport, the edit and play cursor, project frame rate, and peaks from a guide item.
- Does not change how markers are named. A later slice binds this window to the marker-track model.
