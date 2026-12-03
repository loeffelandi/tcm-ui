# Proposal

## Why

A new cue still has no arrange action, so the user cannot drop an event on the selected track the way `M` drops a marker. The built-in region/marker manager then shows one raw name, which is a poor place to edit the executor, cue, command, and fade.

## What Changes

- A REAPER action creates one cue item on the selected track at the edit cursor and creates its project marker immediately. The marker id stays with that item. The item length is only a grab width.
- When the selected track sits inside an executor folder, the new marker's executor is that folder name. Cue number, cue name, command, fade, and delay start empty. No selected track creates nothing.
- A cue list, separate from the parked waveform window, shows each cue item as a row with time, executor, cue number, cue name, command, fade, and delay. The executor shown is the folder name.
- Editing cue number, cue name, command, fade, or delay rewrites that one marker's name in the canonical Timecode Mate order and keeps the marker id. Editing the time moves the item and the marker together.
- The waveform window and the built-in region/marker manager are left in place. This change does not remove either.

## Capabilities

### New Capabilities

- `cue-editor`: Creating a cue on the selected track from an action, and editing its executor, cue, command, and fade without the built-in region/marker manager.

### Modified Capabilities

## Impact

- A new action script and a cue-list script. The host creates the item and the marker, and writes one marker name when a field changes.
- `scripts/tcm-ui.lua` stays as it is.
- Marker ids already linked to items stay. Landing and position follow stay as they are.
