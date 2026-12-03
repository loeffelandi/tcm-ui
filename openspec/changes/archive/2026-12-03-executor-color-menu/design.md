# Design

## Context

See proposal.md for why. `executor_cell` in `scripts/tcm-cues.lua` opens the popup `exec` plus the folder name, then calls `executor_popup` on every row. While that popup is open, each row appends another color control. `set_executor_color` writes the folder track and the markers of cues that have no color of their own. `set_selected_track_color` on a child track calls that same folder write. The row already carries `folder`, `subtrack`, `executor_color`, and `track_color`.

## Goals / Non-Goals

**Goals:**

- One open menu holds one executor control, and one child-track control when the row has a sub-track.
- The child-track write does not pass through the folder-color path.

**Non-Goals:**

- A button on the track panel.
- Changing `tcm-track-color`. A selected child track still sets the folder color through that action.
- A track control on the side-by-side or tab heading. Those headings are one executor, not one child track.
- A separate Track column.

## Decisions

### Draw the menu once for the opened row

The row click records that row and opens the popup in the cell. The same cell begins the popup, and only that row does. A popup begun after the table sits on another id stack, so the click opens nothing. Beginning it on every row stacks one control per cue, because a popup that is already open accepts another begin on every row.

### The child track color is that track alone

A new host write finds the named child of the named folder and sets that track's color. It does not write a marker. The rejected alternative is `set_selected_track_color`: a child selection is defined to recolor the folder, so the menu would change Main when the user edits Drums.

### The executor control stays on the folder path

The executor control keeps `set_executor_color`. Cues with no color of their own follow the folder, and their marker colors follow, as they do today. Marker names stay. The child-track control is the one that leaves markers alone.

## Risks / Trade-offs

- [A grouped heading and a cell can both open a popup named for the same folder] → The cell menu uses the folder and the sub-track. The heading keeps the folder-only popup it already has.
- [`executor-track-cell` still says a click sets only the executor color] → Archive that change first. This change replaces the click rule.
- [The label sits on two colors] → Unchanged. This change does not recolor the text.
