# Proposal

## Why

Side by side gives every executor the same width. A long cue list and a short one sit in equal columns, and the user cannot give one of them more room.

## What Changes

- Side by side shows a boundary between neighboring executor columns. Dragging it moves width from one column to the other. The other columns keep their share.
- Every visible column stays on screen. A column stays at least 96 pixels wide unless the row is too narrow for that, in which case the columns share the row.
- One column fills the row and has no boundary. The list layout and tabs have no boundary.
- The widths are weights on the open window, one per executor name. Closing the window drops them. The project does not store them. A drag does not write a marker, move the play position, or add an undo step.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Side by side lets the user drag the width of each executor column. All of those columns stay on screen.

## Impact

- The side-by-side layout stops dividing the row by the executor count on every frame.
- A pure width calculation is tested without REAPER. No project state and no install change.

## Out of Scope

- A horizontal scrollbar, or a column wider than the row that hides another executor.
- Reordering the columns.
- Remembering the widths after the window closes.
- Tabs, the list layout, and the widths of Time, Cue, Name, and the other fields inside one table.
