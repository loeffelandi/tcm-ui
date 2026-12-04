# Proposal

## Why

Cues can already sit on an executor track or on a child track under it, but the cue list cannot move them there. Placing a cue on another track today means dragging the item in the arrange view. The list should do that move, and should be able to create the destination track in the same step.

## What Changes

- The row menu gains two entries, `Move exec` and `Move track`. The Executor cell keeps its color menu and gains no move entry.
- The cues that move are the same set Delete would remove: every selected cue when the clicked cue is selected and more than one cue is selected, otherwise only the clicked cue. That set is fixed when the menu entry is chosen.
- `Move exec` opens one modal. It lists the executors in the open project beside the selected executor's own track and each of its child tracks. Selecting a row does not move. Confirming a track moves the cues onto it.
- `Move track` opens the same modal for the clicked cue's executor. It lists that executor's own track and each of its child tracks, and it does not list other executors. Confirming a track moves the cues onto it.
- Both modals offer `New track`. Confirming a name and a color creates one child track under that executor, paints that color, and moves the cues onto it. The first child turns a plain executor track into a folder track.
- A move onto another executor rewrites each marker so its executor is the destination folder. Time, marker id, cue number, cue name, command, fade, delay, and cue color stay. A move that stays on the same executor leaves the marker name unchanged.
- One undo, `TCM Move`, covers the move and any track it created. A choice that changes nothing adds no undo step. Cancel, a dismissed modal, an empty name, a name already used on that executor, or a missing marker leaves every cue and every track as they were.

Out of scope: creating a new executor, moving cues in another open project, a keyboard shortcut, and changing the arrange-view drag.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The row menu moves the clicked cue or the selection onto an existing track of an executor, or onto a new child track created with a name and a color.

## Impact

- The cue list row menu, the cue item's track, a new child track and its color, and the linked marker name when the executor changes.
- Tests that describe the row menu and the move without REAPER.
- The manual's description of the row menu.
