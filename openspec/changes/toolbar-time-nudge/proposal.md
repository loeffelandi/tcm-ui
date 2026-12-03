# Proposal

## Why

Moving a cue by one frame means typing a new time. The cue list has no control that shifts the selected cues by a frame, by ten frames, or by a second.

## What Changes

- The cue list toolbar gains six buttons after Jump: `-1f`, `+1f`, `-10f`, `+10f`, `-1s`, `+1s`. They are their own group, after Live and Jump.
- Activating a button adds that delta to every cue selected in the list. One frame is one divided by the project frame rate. An unset or non-positive rate uses 30. Ten frames are ten of those frames. One second is one second.
- Each selected cue item and its marker move together. The marker id and the marker name stay. Unselected cues stay. The selection stays. The play position stays. No selection changes nothing.
- The move is one undo, `TCM Time`.
- Help and the settings gear stay at the right. The gear stays the rightmost control.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Six transport buttons follow Jump and shift every selected cue by one frame, ten frames, or one second. The toolbar gains that group after Live and Jump.

## Impact

- `src/cue_list.lua` turns a frame count and a second count into seconds at the project rate.
- `scripts/tcm-cues.lua` draws the buttons and moves the selected cues through the existing time edit, in one undo.
- `tests/cue_list_view_test.lua` expects three toolbar separators in the draw loop. It currently expects two.
- `timeline-jump-mode` also rewrites the toolbar order and puts Jump in the Live group. This change keeps that and adds the transport group after it. Archive this change after that one so the toolbar requirement still names Jump.
