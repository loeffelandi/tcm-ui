# Design

## Context

The list's Executor cell is one selectable labeled with the folder name. Its background is the folder track color. The row already knows `folder`, `subtrack`, and `executor_color`. It does not know the color of the track the item sits on. `TableSetBgColor` paints a cell in one color. Side by side and tabs omit the Executor column and show the executor as a heading. See proposal.md for why the cell has to show the track.

## Goals / Non-Goals

**Goals:**

- One Executor cell carries the track name and both colors.
- The track color is the color of the track the cue item sits on.

**Non-Goals:**

- A separate Track column.
- Editing the child track's color from this cell. The click still sets the executor color.
- Changing the side-by-side or tab heading. Those stay the executor name in the executor color.
- Recoloring the cell text to contrast with the fill.

## Decisions

### One cell, not a Track column

The cell text is `folder .. "/" .. subtrack` when `subtrack` is not empty, and the folder name alone when the cue sits on the executor track. The rejected alternative is a Track column filled with the track color. That keeps painting simple and adds a column the list does not need. The cost is a cell that has to draw two fills.

### The track color is that track's own color

`scan_project` reads `I_CUSTOMCOLOR` from the track that owns the item and stores it on the row as the track color. The executor color stays the folder track color. A cue on the folder track has one track, so the two colors are the same source and the cell uses that one color. Color 0 means the track has no color. The cue's own color and the marker color are not used here.

### Two rectangles, then the label

After the cell is laid out, the draw list paints the left half and the right half of the cell rectangle when both colors are set. One color, or a cue on the executor track, paints the whole rectangle. No color paints nothing. The selectable is drawn on top with an empty background so the halves stay visible. `TableSetBgColor` cannot paint two colors, so it is not used for this cell.

### Archive after the column change

`cue-list-columns` still says the Executor column is filled entirely with the folder color. This change does not modify that requirement, because both deltas would then edit the same requirement. Archive `cue-list-columns` first. Before archiving this change, replace that sentence with the split rule so the main spec does not keep both.

## Risks / Trade-offs

- [The label sits on two different colors and can be hard to read] → The theme text color stays. A contrasting text color is out of scope.
- [Side by side hides the Executor column, so the track name is missing there] → The list is the view that shows the column. The grouped views keep the executor heading.
- [A child track color and the executor color are easy to confuse with the cue color] → The Color column remains the cue's own color. This cell uses only the two track colors.
