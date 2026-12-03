# Proposal

## Why

Downstream reads the REAPER marker color. The cue list never writes one, and a show needs a color for the executor and a color for a single cue.

## What Changes

- An executor has one color. It is the folder track color.
- A cue can have its own color. Empty means it uses the executor color.
- The color the list shows, and the color written on the marker, is the cue color when the cue has one, and otherwise the executor color.
- Changing the executor color updates the markers of cues that have no color of their own. A cue with its own color keeps it.
- The cue list shows that color. The user can set the executor color and a cue color from the list.
- `use_marker_color_as_track_id` stays No. Writing a marker color does not turn that option on.
- The waveform window stays parked.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Executors and cues have colors, and the marker color follows them for downstream.

## Impact

- The cue list, the folder track color, the item color, and the project marker color. Tests cover the effective color and that a cue color wins over the executor color.
