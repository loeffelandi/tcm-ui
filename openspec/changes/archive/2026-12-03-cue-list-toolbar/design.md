# Design

## Context

See proposal.md for why. The toolbar in `scripts/tcm-cues.lua` paints a line icon on top of a button label, which is why Rename collides with its icon. Live is an icon, a checkbox, and the word Live. Select all and Clear selection are icon buttons in that same row. The settings gear is in the middle of the row. Each table already draws its own header row.

## Goals / Non-Goals

**Goals:**

- One header checkbox per cue table, including each side-by-side column and the tab table.
- A Live button that toggles and looks armed while on.
- A Rename button that is only the word.
- The settings gear at the right edge of the same row.
- The filter icon opens Selected Executor and Selected Track, and looks armed while either is on.

**Non-Goals:**

- The parked waveform window and the new-cue action.
- Column headings, delta mode, and the English labels from `cue-list-english`.
- The settings menu still contains only Framerate and Syntax.

## Decisions

### The header checkbox acts on that table only

Select all today replaces the whole selection with the visible rows. A header on one side-by-side column must not clear the other column. The next selection copies the current one, then either sets every cue in that table or clears those cues. Cues that are not in the table stay as they were. A hidden cue therefore keeps its selection.

The control has three looks. Unchecked when none of the table's cues are selected, checked when all of them are, and a short horizontal mark when only some are. Activating the mixed control selects the table, because not every cue in it is selected. An empty table does nothing.

The choice that was rejected is one global select-all that still lives on the toolbar. The user asked for the control in the table header.

### Live and Rename are plain buttons

Live uses the same armed colors as the layout buttons: selection fill and selection text while live mode is on, theme text while off. It has no checkbox. Live and Rename each draw a line icon, then a gap, then the word, inside a button wide enough for both. A vertical line separates search and filter, the layout icons, Live, and the rename fields.

### The gear uses the remaining width

After Rename, the cursor moves to the right edge minus the gear width, on the same line. The gear stays icon-only and still opens the existing menu. On a very narrow window the gear can sit against Rename. It does not wrap onto a second row.

## Risks / Trade-offs

- [A narrow window crowds the gear against Rename] → Keep one row, as the spec requires. Widening the window separates them.
- [ImGui has no mixed checkbox in this binding] → Draw the mark inside the header checkbox. The click behavior does not depend on a tri-state widget.
- [Tests look for Select all and Clear selection in the script] → Update those assertions in the same change.

## Migration Plan

No stored data changes. The old toolbar buttons disappear when the cue list script is reloaded. An already open cue list keeps the old row until that window is closed.

## Open Questions

None.
