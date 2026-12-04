# Design

## Context

See proposal.md for why. The Name cell already builds the selected rows and calls `host.rename_cues`. The Cue cell still writes one id. `editor.number_cues` already reads `11`, `11/0.5`, `11x2/0.5`, and `11.2 x4/0.2`. The row menu still has a Renumber item and modal. Duplicate cue numbers are allowed; the list does not mark them today.

## Goals / Non-Goals

**Goals:**
- Reuse time-order selection gathering already used for rename.
- Apply the existing renumber syntax to the typed Cue text, including the first selected cue.
- Detect duplicates by executor folder plus non-empty cue number string equality.
- Keep the warning out of the InputText while the cell is focused.

**Non-Goals:**
- Keeping a Renumber item or modal in the row menu.
- Blocking or auto-fixing duplicate numbers.
- Matching cue numbers across executors.
- Showing the duplicate icon for empty numbers.

## Decisions

### The cell uses the syntax
When the Cue cell commits with a multi-selection, pass the typed text to `editor.number_cues` and write every planned row, including the first. A plain number counts by 1. A slash sets the step. An `x` repeats a block. Text that is not that syntax, including empty, is copied onto every selected cue. Rejected: a separate Renumber modal, because the Cue cell is where the number is typed.

### The menu drops Renumber
Remove the Renumber item and its modal. Help still explains the syntax. Rejected: leaving both the cell and the modal, because two places would number the same selection.

### Pure duplicate lookup
Add a pure helper (no `reaper` substring) that, given all rows, a marker id, returns the other times for the same folder and same non-empty cue number, sorted by time. The script draws a small warning icon in the Cue cell when that list is non-empty and the cell is not editing, and sets the tooltip to "Cue number N also appears on this executor at" those times as hours, minutes, seconds, and frames.

### Icon kind
Reuse the existing draw-list icon path with a new kind such as `warn`, painted beside the cue number text inside the selectable. Rejected: a separate column, so the table stays at eight columns.

## Risks / Trade-offs

- [A non-numeric cue number such as Hit is copied by the planner and rejected by the marker writer] → The planner still returns that text. The marker syntax keeps numeric cue numbers, so the stored marker stays unchanged when the text is not a number. Empty still clears.
- [String equality treats "1" and "1.0" as different] → Same as marker syntax storage; no normalization in this change.
- [Many duplicates make a long tooltip] → List every other time; operators need the full set.

## Migration Plan

No migration. Existing projects keep duplicate numbers; the icon appears on the next list draw.
