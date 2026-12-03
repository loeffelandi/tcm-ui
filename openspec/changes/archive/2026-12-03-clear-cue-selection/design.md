# Design

## Context

See proposal.md for why. The cue window keeps `state.selected` (marker id → true) and `state.anchor` (the shift-click range start). Command-A replaces that set from the shown rows in the loop, before `input.forward`. Escape is in the forwarded key list, so an idle window sends it to the REAPER main window. The toolbar packs its controls and then moves the right-hand group to the right edge, which leaves a slack gap. That gap is not a control. Selection is session state. It is not stored in the project.

## Goals / Non-Goals

**Goals:**

- One function empties the selection and the range start, and it does not call the host.
- Escape uses the same idle gate as Command-A, and it is taken only when the selection is non-empty, so forwarding still sees Escape otherwise.
- The slack gap is the empty toolbar area. A plain click there clears. A control click does not.

**Non-Goals:**

- A new toolbar control, a table-background click, or a change to field editing. Those stay as the specs already describe them.

## Decisions

### One clear replaces the selection table

`cue_window.state` gains a clear that sets `selected` to a new empty table and `anchor` to nil. It touches nothing else.

Invariant: after a clear, no marker id is selected, the range start is nil, and the project is unchanged. What breaks: a leftover id keeps Command-Backspace and a selection rename aimed at cues the user thinks are unselected, or a surviving anchor makes the next shift-click refill the old range.

Rejected: deleting keys in place. Callers that still hold the old table would see a half-cleared set. A new table is the same shape Command-A already assigns.

Detected by `tests/cue_window_state_test.lua`: a set that holds a normal id, a false flag, and a negative id becomes empty, the anchor becomes nil, and the module still does not reference the host.

### Escape is a chord ahead of forwarding

The loop already handles Command-Backspace and Command-A before `input.forward`, and both set `hold_keys` so that press is not forwarded. Escape joins that chain. The chord is true only when the window is focused, no item is active, no menu is blocking shortcuts, the key query exists, Escape was pressed, and `selection_count` is at least one. The loop then clears and sets `hold_keys`. When the count is zero, the chord is false and the existing forward path sends Escape.

Rejected: always consuming Escape. An empty selection would stop a REAPER action bound to Escape, which the idle-shortcut requirement still requires.

Rejected: clearing on the same Escape that leaves a text field. The field requirement already gives that key to the field. A second Escape, once the field is idle, clears. The cost is one extra keypress while editing, against losing the selection by leaving a cell.

Detected by `tests/cue_list_view_test.lua`: the Escape branch sits before `input.forward`, and it calls the clear. A missing `ImGui_IsKeyPressed` keeps the chord false, matching Command-A.

### The slack gap is the empty toolbar

`place_at_right` already computes the gap in front of the right-hand tools. That gap becomes a plain click target. The click clears only when the gesture is a plain click, `ui.popup_held` is false, and `block_shortcuts` is false. `popup_held` is the previous frame's menu flag, set before the toolbar draws, because a click that closes a menu belongs to that menu. Command-click and shift-click do not clear.

The frame path gains two constant queries: one key test, already the shape of the Command-A test, and one click test on that gap. Neither walks cues. The table assignment happens only when a clear succeeds.

Rejected: treating every non-hovered pixel of the toolbar row as empty. The separators are items, and the padding between icons is a few pixels, so a miss while aiming at Live would clear the selection. The cost of the narrower target is that a very narrow window has no gap; Escape still clears.

Rejected: a Clear selection button. The toolbar requirement already forbids that control, and the row has no room for it.

Detected by the same source test: the toolbar click target calls the clear, and a Live click does not. The state test covers the result.

## Risks / Trade-offs

- [A REAPER action on Escape does not run while cues are selected] → The chord is false when the selection is empty, so the next Escape is forwarded again.
- [A click that closes a menu also clears] → The previous frame's menu flag suppresses the clear. If that flag is wrong, dismissing Help would drop the selection; the source test requires the guard.
- [Arrange follow writes the selection back] → Follow replaces the selection only when the followed marker id changes. A clear leaves that id in place, so the next frame does not refill the selection.
- [A narrow window has no gap] → Escape remains the clear that does not depend on width.

## Migration Plan

Nothing is stored. Reloading the script already drops the selection. Rollback is reverting the change; the next reload returns to Command-click as the only way to remove rows from the selection.

## Open Questions

None.
