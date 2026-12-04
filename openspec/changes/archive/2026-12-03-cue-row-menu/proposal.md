# Proposal

## Why

The Color column opens a picker that does not match the row, and Name, Interval, and Rename sit on the toolbar even when nothing is selected. A cue color belongs on the row, and selection belongs on the rows themselves.

## What Changes

- **BREAKING**: The Color column is removed. The list no longer sets a cue color from that column.
- **BREAKING**: The checkbox column is removed. A click selects that cue. Shift-click extends the selection in displayed order. Command-click adds or removes that cue.
- A right-click on a cue opens one menu. The menu sets that cue's own color, or clears it. The color tints the row and leaves the Executor column untinted. The same menu holds Name, Interval, and Rename, using the existing rename rules.
- When the clicked cue is part of a selection of more than one cue, the menu applies to every selected cue. Otherwise it applies to the clicked cue.
- **BREAKING**: The toolbar no longer shows Name, Interval, or Rename.
- Every remaining column can be dragged to another place. No column is pinned, and the Executor column width is not forced back on each draw.
- Setting command, fade, or delay on a selected cue still writes that value onto every selected cue.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Cue color and rename move from the Color column and the toolbar into a row menu. Selection becomes click, Shift-click, and Command-click. The row tint skips the Executor column.

## Impact

- `scripts/tcm-cues.lua` draws the selection, the row tint, the menu, and the toolbar.
- `src/reaper_host.lua` already stores a cue color and applies a rename. The menu calls those.
- The Executor cell keeps its own color menu. This change does not set the folder color or a child track color.
- Unarchived changes `cue-list-columns` and `cue-list-toolbar` still describe the Color column, the checkbox, and the toolbar rename fields. Archive those before this change, and replace the sentences that contradict this menu.
