# Design

## Context

See proposal.md for why. The cue list draws a checkbox column, a Color column whose picker is a full color editor plus "Match executor", and Name, Interval, and Rename on the toolbar. `TableSetColumnWidth` runs every frame for the checkbox, the Color column, and a minimum Executor width. The table flag for reordering is already set. A cue color is already stored on the item and applied by `host.set_cue_color`. Rename is already `host.rename_cues`.

## Goals / Non-Goals

**Goals:**

- Select with click, Shift-click, and Command-click.
- One right-click menu for the cue color and for rename.
- Tint the row from the cue color and leave the Executor cell alone.
- Let every remaining column stay where the user dragged it.

**Non-Goals:**

- Changing how the Executor cell sets the folder color or a child track color. That stays with `executor-color-menu`.
- Changing command, fade, and delay multi-edit. Editing one of those cells while more than one cue is selected still writes every selected cue.
- A toolbar control for the cue color.

## Decisions

### The menu targets the selection only when the clicked row is inside it

Right-click on a selected cue applies the color and the rename to every selected cue. Right-click on a cue that is not selected applies them to that cue alone and does not clear the existing selection. The rejected alternative is to always replace the selection on right-click. That would drop a multi-selection whenever the pointer misses a selected row by one.

### The tint is a cell background, not a row background

A row background would cover the Executor split. Each cell except Executor gets the cue color when that color is set. The Executor cell keeps the executor and track fill from `executor-track-cell`.

### The menu holds Name, Interval, and Rename

Those three leave the toolbar. The toolbar groups that remain are search with the filter, the layout icons, and Live, with the gear at the right. The rejected alternative is a second bar that appears only while something is selected. The user asked for one menu instead of more controls on the row.

### No column width is forced after the first show

The checkbox and Color columns go away, so the every-frame width pins go with them. The Executor minimum width is not reapplied each frame, so a drag of that column stays. The rejected alternative is keeping a floor so "Main/Marker" never clips. The user asked to move columns freely, and a floor fights that.

### Command-click is the platform modifier

On this Mac the add/remove click is Command. Shift-click uses the last plain click as the anchor and the cues in the order on screen. Cells rest as text. A plain click edits a field only when that cue is already selected.

## Risks / Trade-offs

- [A plain click in a field both selects the row and focuses the field] → The first click only selects. The next plain click on that cue edits the field. Shift-click and Command-click do not open a field.
- [Add above and Add below could copy the clicked cue] → They create one empty cue on the same track. Add above sits halfway to the previous visible cue, or one second earlier. Add below does the same toward the next cue. Delete removes the item and the marker. It uses the same selection rule as the color. Other marker names stay as they are.
- [cue-list-columns still requires a Color column, and cue-list-toolbar still requires checkboxes and toolbar rename fields] → Archive those two changes first, replace the contradicting sentences, then archive this change. Do not modify those requirements in both changes at once.
- [The saved table layout still has the old Color and checkbox columns] → Dropping the columns on the next open lets the remaining headings reorder. A saved order that names a removed column is ignored.

## Migration Plan

Reload the cue list. An already open window keeps the old columns until it is closed. No marker names are rewritten by opening the list.

## Open Questions

None.
