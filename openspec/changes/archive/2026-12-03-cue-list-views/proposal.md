# Proposal

## Why

The cue list is one long table. With more than one executor it is hard to find a cue, to look at one executor, or to see which cue playback has reached.

## What Changes

- The cue list gets a search. A cue stays visible when its cue number, cue name, or command contains the text, ignoring case. The matching text is highlighted. An empty search does not hide cues.
- The list can filter to the executor of the track selected in REAPER. A track inside a folder uses that folder. The filter can be turned off. With no executor selected, every executor stays visible.
- The user can switch among three layouts: one table, executors side by side, and one tab per executor.
- The list marks the last cue at or before the play position. That mark is separate from the checkbox selection.
- Live mode is a switch. While it is on, each cue after the play position shows the remaining time until that cue, with one decimal and a leading minus. The marked cue keeps its cue time. Live mode does not add the project offset.
- Search, the executor filter, and the layout apply together. Command, fade, delay, and rename keep their current selection rules.
- Select all selects exactly the cues that are visible. Deselect all clears every checkbox. Neither action changes the last-played mark or a marker.
- The waveform window is not edited.

## Capabilities

### New Capabilities

- `cue-editor`: Search, an executor filter, side-by-side and tab layouts, the last-played mark, and a live countdown. The unarchived `cue-event-editor` and `cue-multi-edit` changes introduce this capability. This change adds the list views.

### Modified Capabilities

## Impact

- The cue list window gains the search, the filter, the layout switch, the last-played mark, and live mode.
- A pure helper decides which cues match, which cue was played last, and the remaining time. The play position comes from the host that already reads it.
- `scripts/tcm-ui.lua` is not edited.
