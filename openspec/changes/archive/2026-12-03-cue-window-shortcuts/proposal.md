# Proposal

## Why

The cue list takes the keyboard as soon as its window is focused, so REAPER no longer receives main shortcuts such as space for play and stop. The Region/Marker Manager stays out of the way until a name is being typed. The cue list should do the same.

## What Changes

- While the cue window is focused, no text field is being edited, and no menu is open, REAPER main shortcuts pass through. Space starts and stops playback.
- While the search field or a cue cell is being edited, keystrokes go to that field. Escape leaves the field, and the next shortcut goes to REAPER.
- While a menu is open, keystrokes stay in the menu.
- Command-Backspace still deletes the selected cues.
- The cue list does not use arrow keys, space, or Enter to move between widgets while it is idle.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The focused cue window passes REAPER main shortcuts through unless a text field is being edited or a menu is open.

## Impact

- `scripts/tcm-cues.lua` decides when the window captures the keyboard.
- `tests/cue_list_view_test.lua` checks that idle focus does not keep the keyboard.
- Editing a cell on the second plain click stays as it is. The parked waveform window stays as it is.
