# Proposal

## Why

Selecting every shown cue takes a click on each row. Command-click and shift-click already build a selection, and the list used to have a Select all control that the toolbar no longer shows. Command-A is the gesture operators expect for the rows they can see.

## What Changes

- While the cue window is focused, no text field is being edited, and no menu is open, Command-A selects every cue the window is showing and clears every cue it is not showing.
- The Command modifier is the same one Command-click already uses.
- The next shift-click starts at the first shown cue.
- While a text field is being edited, Command-A selects that field's text and leaves the cue selection unchanged.
- Command-A does not change markers, cue fields, the play position, or the last-played mark, and it adds no undo step.
- The chord is not forwarded to the REAPER main window. This is an exception to the idle shortcut pass-through in `cue-window-shortcuts`, which is not in the main spec yet.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Command-A selects the cues the window is showing, and stays inside a text field.

## Impact

- `scripts/tcm-cues.lua` handles the chord before main-shortcut forwarding.
- `src/cue_list.lua` already returns a selection of exactly the given rows. The window passes the rows it is showing.
- Tests cover the selection result without REAPER. The chord itself is checked by reading the script source and by pressing Command-A in REAPER.

## Out of Scope

- A Select all or Clear selection toolbar control.
- Command-A while the cue window is not focused.
- Changing which arrange items are selected, beyond not forwarding this chord.
- Selecting cues that the current search, filter, or tab is not showing.
