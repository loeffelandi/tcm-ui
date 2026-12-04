# Proposal

## Why

The cue list opens as a floating window at a fixed position, so the operator has to dock it under the arrange view and click it before the keyboard arrives. The window should come up in the bottom docker and already have focus.

## What Changes

- Each time the cue window opens, the first frame that draws docks it in REAPER's bottom docker and leaves the arrange view open. A placement saved by an earlier open does not keep it out of that docker.
- A later frame of the same open does not move the window, so a move or an undock during that open stays until the next open.
- Opening the window gives it keyboard focus once, including when the bottom docker is already showing another tab. A later click in the arrange view keeps focus there. The window does not take focus again while it stays open.
- Opening the window does not change a cue, a marker, the play position, or an undo step.
- The floating placement this script has already saved is dropped once, so the next open uses the bottom docker.

## Capabilities

### New Capabilities

- None.

### Modified Capabilities

- `cue-editor`: Each open of the cue window docks it in the bottom docker on the first drawn frame, leaves a move during that open where the user put it, and takes keyboard focus once.

## Impact

- Window open in `scripts/tcm-cues.lua`: the first drawn frame of each open forces the bottom docker, and focus is requested once per open.
- The saved ReaImGui placement for this window is removed once so the new first placement applies.
- Tests cover which docker is the bottom one, and that focus is requested once.

## Out of Scope

- Forcing the bottom docker again on a later frame of the same open after the user has moved or undocked the window.
- Taking focus again on a later frame, or when the user clicks back into the window.
- Docking any other TCM window.
- Changing the arrange view, the transport, or which REAPER project is active.
