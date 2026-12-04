# Proposal

## Why

TimecodeMAte for grandMA2 reads a REAPER marker's name, number, time, and color. Writing that name by hand hides cue number, fade, delay, and the executor. The first TCM-UI slice gives those fields a place to live, and keeps visual tracks separate from executors so several tracks can feed one cue list.

## What Changes

- A project can hold named marker tracks. A track has a color and at most one executor. Several tracks may share one executor.
- A marker belongs to one track. Its REAPER color is the track color. Its name is generated from the track's executor and the marker's cue fields.
- Cue fields follow TimecodeMAte v2.1: optional executor `{name}`, cue number, cue name, cue command `[...]`, fade `[fade=X]`, delay `[delay=Y]`, and timecode command `<Go|Goto|Top|On|Off|Kill>`.
- A plain name from an existing session is read as written. A number at the start is the cue number, and any later number stays in the cue name. The marker number is never copied into the cue number.
- The acceptance session is `docs/Mr 24h/Mr24.RPP`: 40 markers, no executor syntax, no tracks. Reading it leaves every marker unassigned.
- The marker number stays the id. Editing the cue number does not renumber the marker.
- Out of scope: grandMA3 / TimecodeMate3, AI hit detection, CSV import and export, and the console plugin's merge, overwrite, backup, frame rate, and timecode offset.

## Capabilities

### New Capabilities

- `marker-tracks`: Named tracks with a color and an executor assignment, and markers placed on those tracks.
- `marker-syntax`: Parse and write a TimecodeMAte v2.1 marker name from cue fields. Syntax tokens may appear in any order. In a plain name, only a leading number is the cue number.

### Modified Capabilities

- None.

## Impact

- New REAPER UI on ReaImGui 0.10. No application code exists yet.
- Writes ordinary REAPER project markers (name, color, position, marker id).
- grandMA2 TimecodeMAte v2.1 consumes those markers. This slice assumes the plugin option `use_marker_color_as_track_id` is No, so color paints the cue and `{executor}` selects the list.
