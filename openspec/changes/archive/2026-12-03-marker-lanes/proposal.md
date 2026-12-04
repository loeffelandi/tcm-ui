# Proposal

## Why

CuePoints draws every flag on one shared axis over one waveform. On a show, several marker tracks share an executor and still need to be read apart, and the song waveform has to be there without a manual guide step. The timecode item is transport, not a track in that picture.

## What Changes

- **BREAKING:** Markers sit in lanes, one lane per marker track, on one shared time axis. A flag uses its track's color and stays inside that track's lane.
- Markers with no track stay visible in one neutral lane after the track lanes. Hiding a track hides its lane and its flags.
- **BREAKING:** The flat marker table under the timeline is gone. A flag shows the cue name, and activating it selects that marker.
- **BREAKING:** Every visible lane draws the same program waveform. The workspace chooses it from the show: a video item when the project has one. A timecode item is never that waveform and never a lane.
- The user can still point the waveform at another selected item, as long as that item is not timecode. Clearing that choice returns to the automatic program item.
- Out of scope: generating linear timecode in REAPER, applying the project start offset to the readout, a separate waveform per marker track, and grandMA3.

## Capabilities

### New Capabilities

- None.

### Modified Capabilities

- `cue-workspace`: The shared flag axis becomes one lane per marker track plus a neutral lane, and the waveform follows the program item instead of an optional guide. This capability is still a draft under the change `cue-workspace` and is not a main spec yet.

## Impact

- The workspace view and the ReaImGui timeline in `scripts/tcm-ui.lua`. Peak loading in `src/reaper_host.lua` must be able to read a chosen item, not only the arrange selection.
- The session view grows from one flag list and one peak cache to lanes that share one time axis and one peak cache.
- Marker names, track membership, and the TimecodeMAte syntax stay as they are.
