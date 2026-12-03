# Proposal

## Why

After Command-A the cue window owns every shown cue, and the only way back to nothing selected is Command-click on each row. Escape and a click on the empty toolbar are the gestures operators already reach for, and neither clears that selection today.

## What Changes

- While the cue window is focused, no text field is being edited, and no menu is open, Escape clears the window's cue selection when at least one cue is selected. That Escape is not sent to the REAPER main window.
- When nothing is selected, Escape still runs in REAPER, as it does today.
- A plain click on the toolbar row that misses every control clears the same selection. A click on Search, Filter, a layout icon, Live, Jump, Time clash, Help, or Settings does not. A click that dismisses an open menu does not.
- Clearing drops every marker id the window had selected, including cues hidden by search, filter, or another tab, and including a negative id. It also clears the shift-click range start. It does not write a marker, change a field, move the play position, change the last-played mark, change the arrange selection, or add an undo step. The user sees no message.
- A text field that is being edited still takes Escape and only leaves the field. An open menu still takes Escape. The toolbar still has no Clear selection control.

## Capabilities

### New Capabilities

- None.

### Modified Capabilities

- `cue-editor`: Escape and a plain click on the empty toolbar clear the window's cue selection. Idle shortcut forwarding no longer sends the Escape that performed that clear. After the clear, the shift-click range start is gone.

## Impact

- Cue window keyboard handling in `scripts/tcm-cues.lua` and `src/cue_window/menus.lua`: Escape is handled before shortcut forwarding, and only when the window is idle and a selection exists.
- Toolbar hit testing in `src/cue_window/toolbar.lua`: a plain click on the toolbar row outside a control clears the selection.
- Selection state in `src/cue_window/state.lua`: the selected set and the range start become empty. No host write.
- Tests in `tests/cue_window_state_test.lua` and `tests/cue_list_view_test.lua`.

## Out of Scope

- A Clear selection button or any other new toolbar control.
- A click on empty table space, on the area below the rows, or on window chrome outside the toolbar row.
- Clearing the arrange view's item selection.
- Escape while a text field is being edited, or while a menu is open.
- Command-click or shift-click on the empty toolbar.
