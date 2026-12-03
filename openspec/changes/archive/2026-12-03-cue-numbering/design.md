# Design

## Context

See proposal.md for why. Rename is planned by `editor.rename` in `src/cue_editor.lua` and written by `host.rename_cues` as cue names only. The row menu in `scripts/tcm-cues.lua` already shows Name, Interval, and Rename, and `view.menu_targets` already chooses the cues. Cue numbers are text on the marker. `is_number` in `src/marker_syntax.lua` already accepts a whole number or one decimal part. The menu commit path already wraps one undo block.

## Goals / Non-Goals

**Goals:**

- Plan cue numbers without the host, then write only `cue_number` on the cues after the first.
- Add Rename and Number as row-menu items. Each opens a modal with its own fields and reuses the menu's cue set.

**Non-Goals:**

- Drawing Name, Interval, or Step in the row menu, a toolbar control, or a change to how rename parses its interval.
- Steps below 0.01, and rewriting the first cue's stored text.

## Decisions

### Plan numbers beside rename

`editor.number_cues(cues, step, interval)` sorts by time the same way `editor.rename` does, reads the start from the first cue's `cue_number`, and returns one row per cue with `marker_id` and `cue_number`. `host.number_cues` writes those rows through `apply_cue_fields` with only `cue_number`, inside the existing batch. The first cue is left out of the write so its stored text cannot be normalized.

The rejected alternative is to compute the numbers in `scripts/tcm-cues.lua`. Rename is already testable without the host, and the numbering rules belong next to it.

### Add in decimal integers

The start and the step are parsed as decimal text and added as integers at the finer of their decimal scales. The formatted text inserts the point and drops trailing zeros. A whole result has no decimal point. An empty step uses scale zero and a distance of 1.

The rejected alternative is `tonumber` plus binary addition, then `string.format`. `0.01` does not add cleanly in binary, and a fixed two-decimal format would write `2.00` and `1.50`, which the spec forbids.

### Cycle only on a whole interval

The interval cycles only when its text is a whole number of at least 1. The offset is `(index - 1) % N` steps. Any other interval, including `2.5`, counts straight through.

The rejected alternative is rename's `tonumber(interval) >= 1` check. That check treats `2.5` as a cycle and then uses floating modulo. The numbering spec does not.

### A name suffix instead of a rename modal

The row menu shows one text field when it targets more than one cue. Enter renames those cues. A trailing whole number counts up. A trailing `x` and a whole number of at least 1 repeats a block of that length: `test 1` becomes test 1, test 2, test 3, and `test 1x2` becomes test 1, test 2, test 1. There is no Rename item and no rename modal. Renumber stays its own menu item and modal. Its one field reads `11x2/0.5` as start 11, a block of 2, and a step of 0.5, and `11.2 x4/0.2` as start 11.2, a block of 4, and a step of 0.2. A missing `x` does not repeat. A missing slash counts by 1.

The rejected alternative is a Name field plus a separate Interval field. The suffix already carries the block length.

## Risks / Trade-offs

- [Binary formatting leaks into a marker name] → Integer decimals, with tests for `0.01` from 1 and for a stored start of `1.10`.
- [Writing the first cue normalizes `1.10` to `1.1`] → The host skips that cue.
- [The main spec still describes toolbar rename until `cue-row-menu` is archived] → Step and Number are added only inside the row-menu popup. The toolbar script is not given those controls.
- [A long selection of hundredths makes long marker names] → Accepted. The syntax already stores a decimal cue number, and the step cannot be finer than `0.01`.

## Migration Plan

No stored data changes. Rollback is reverting the menu controls and the planner. Existing cue numbers stay as they were.

## Open Questions

None.
