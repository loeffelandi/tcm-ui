# Design

## Context

See proposal.md for why. The cue window already selects rows by marker id. A plain click replaces the selection, Command-click toggles one row, and shift-click fills the range from an anchor. `select_all` in `src/cue_list.lua` returns exactly the marker ids of the rows it is given and drops every other id. The toolbar no longer shows Select all. While the window is idle it forwards letter keys, including A, to the REAPER main window. Command-Backspace is handled first and is not forwarded.

## Goals / Non-Goals

**Goals:**

- Command-A replaces the selection with the cues the window is showing and sets the shift-click anchor to the first of those cues.
- The chord is not forwarded.
- A focused text field keeps Command-A for its own text.

**Non-Goals:**

- A toolbar control.
- Selecting cues the current search, filter, or tab hides.

## Decisions

### The shown rows are the selection

The chord passes the rows the window is drawing. List and side by side draw the filtered rows. Tabs draw the open tab. The resulting selection is exactly those marker ids.

Invariant: after the chord, every shown cue with a marker id is selected and no other cue is. A hidden cue that stays selected, or a shown cue that is missing, breaks that.

Rejected alternative: `header_toggle`, which keeps a cue that is outside the current table. That would leave cues selected in a tab the user cannot see. The cost of the chosen rule is that a selection in another tab is cleared.

Detection: a pure test already checks that selecting the visible rows keeps those ids and skips a hidden one. A source check confirms the chord passes the drawn rows.

### The anchor is the first shown cue

Shift-click reads one anchor. After Command-A that anchor is the first shown marker id. An empty list clears the anchor, so the next shift-click selects only the clicked cue.

Rejected alternative: leave the previous anchor. The next shift-click would replace the select-all with an old range. The cost of the chosen rule is one extra assignment on the chord.

Detection: a pure test of the anchor choice, and a source check that the chord stores it.

### The chord uses the Command modifier from Command-click

Command-click treats Control and Command as Command. The chord does the same, so Command-A and Control-A both select the shown cues.

Rejected alternative: Command only, matching Command-Backspace. Control-A would still reach REAPER and select arrange items while the list did nothing. The cost is that Control-A no longer reaches REAPER while this window is the one handling the chord.

Detection: a source check that the chord tests both modifiers and runs before shortcut forwarding. In REAPER, Command-A selects the shown cues and does not change the arrange selection.

### A text field, a menu, and a blurred window ignore the chord

The same guards as Command-Backspace apply: the window is focused, no menu is open, and no item is active. An active item is a text field, and ImGui then selects that field's text. The chord does not run, so the cue selection stays. If the key query is missing, the chord does nothing and shows no message.

Rejected alternative: select the rows even while a name is being edited. The field would lose select-all. The cost of the chosen rule is that the user leaves the field before Command-A can select rows.

Detection: a source check that the chord returns before changing the selection when an item is active, a menu is open, or the window is not focused.

### The chord is not a frame cost

It runs once per key press and walks the shown cues once. It does not run while drawing. The budget is that one walk, the same size as the rows already drawn. There is no per-frame work to measure.

## Risks / Trade-offs

- [Forwarded A still reaches REAPER] → Handle the chord before forwarding and hold the keyboard for that press, as Command-Backspace does.
- [Side by side shows several tables] → Select the filtered rows, which are the union of those columns.
- [A cue selected in another tab disappears from the selection] → That is the rule. The cue is not shown.

## Migration Plan

No stored data changes. Rollback is reverting the commit. The selection is window state and needs no migration.

## Open Questions

None.
