# Proposal

## Why

Clicking a cue row in the list only selects it. The row's Jump to cue triangle is the only way a row moves the play position. There is no way to make a plain click on a row seek the timeline.

## What Changes

- The cue list toolbar gains a Jump control in the Live group, immediately after Live. It shows the jump icon and the word Jump, looks armed while on, and starts off. Turning it on or off does not move the play position and does not rewrite a marker.
- While Jump is on, a left click on a cue row moves the edit cursor to that cue's time and seeks playback there while playback is running. The cue stays where it is. A click on a row that is already selected jumps again. The click still performs its normal selection gesture.
- While Jump is off, a left click on a cue row only performs its selection gesture and does not move the play position.
- A click inside a field that is already in edit mode does not jump, so placing the caret does not move playback.
- The row's Jump to cue triangle keeps working whether Jump is on or off.
- Search, the filter, and the layout stay as they are. A jump does not reveal a hidden row.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Jump is a toolbar toggle after Live. While it is on, one left click on a cue row jumps to that cue. While it is off, a row click does not move playback. The row triangle stays.

## Impact

- `scripts/tcm-cues.lua` draws the button and jumps from the clicked row in `watch`.
- `src/reaper_host.lua` keeps `host.jump_to` as the jump.
- `tests/cue_list_view_test.lua` checks the toolbar position and the row jump.
