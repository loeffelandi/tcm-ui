# Proposal

## Why

The cue row menu draws a full color wheel. That wheel makes the menu too tall for one action. The Name cell also skips the selection highlight so its cue color stays visible, while Cue, Command, Fade, and Delay do not. The row looks selected on every cell except Name.

## What Changes

- **BREAKING:** The row menu no longer draws a color wheel or a Clear control. It shows one item, Color.
- Choosing Color closes the menu and opens a Color modal. The modal shows the color the clicked cue had when it opened (Old) and the color being chosen (New). A cue with no color of its own shows an empty Old swatch, not black and not the executor color.
- Changing New writes that color onto the same cues the menu colors today, as one undo named TCM Color. Clear sits in the modal, writes no own color, and is its own TCM Color undo.
- **BREAKING:** A selected Name cell shows the same selection highlight as the Cue cell. The cue color no longer stays visible on Name while the row is selected. An unselected row still tints Name with the cue color.
- The current cue's Time and Delta cells still use the play color and still skip that selection highlight.

Out of scope: the executor cell color menu, the track-panel color button, which columns a cue color tints, rename, add, and delete.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The row menu opens a Color modal instead of drawing the wheel. The Name cell uses the same selection highlight as the other tinted cells.

## Impact

- `scripts/tcm-cues.lua`: the row menu item, the modal, and the Name cell highlight.
- `tests/cue_list_view_test.lua`: the checks that require the wheel inside the menu and the Name exception.
- The cue-editor requirements for coloring from the menu and for the Name cell while selected.
