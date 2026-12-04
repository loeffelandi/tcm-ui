# Proposal

## Why

Timecode Mate cannot place two cues on one executor at one time. The cue list already warns when the same cue number repeats on an executor, and it says nothing when two cues share that executor and the same timecode frame. The operator can store a show the console will not run, and has no place in the toolbar that names the clash and jumps to it.

## What Changes

- Two or more cues on the same executor whose times format to the same hours, minutes, seconds, and frames are an error. The frame rate is the open project's. A different frame is not a clash. A cue on another executor is not a clash. A cue with an empty executor is not a clash.
- While at least one clash exists, the toolbar shows a warning control left of Help. Help stays immediately left of the settings gear, and the gear stays the rightmost control. With no clash, that control is absent.
- Opening the control lists each clash once, as the executor and the clock, even when more than two cues share that frame. Choosing an entry jumps the edit cursor to that time and seeks playback while playback is running. The cues stay where they are.
- Search, the filter, and the layout do not hide a clash. The repeated-cue-number warning stays as it is. The window stays open, and the stored cues stay stored.

## Capabilities

### New Capabilities

- (none)

### Modified Capabilities

- `cue-editor`: A shared executor and a shared timecode frame is a toolbar error. The control lists each clash and jumps to the chosen time. Help and the settings gear keep their places.

## Impact

- `src/cue_list.lua` gains a pure clash list. `scripts/tcm-cues.lua` draws the toolbar control and calls the existing jump.
- `tests/cue_list_view_test.lua` covers the clash cases and the toolbar control.
- No marker rewrite, no new dependency, and no change to the duplicate-number warning.
