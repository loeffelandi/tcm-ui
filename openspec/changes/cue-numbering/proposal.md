# Proposal

## Why

Cue numbers are typed one row at a time. Rename already counts a selection in time order, with an interval that repeats a block, but that only writes cue names. Numbering a selection needs the same order and the same interval, plus a step that can be as small as one hundredth.

## What Changes

- The cue row menu gains a Number item beside a Rename item. Each item opens its own modal. The rename modal has Name, Interval, and Rename. The number modal has Step, its own Interval, and Number. The row menu does not show those fields. Step and Number stay off the toolbar.
- Number applies to the same cues as Rename in that menu, in time order. The earliest cue's cue number is the start and is left as typed. Each following cue is that start plus a multiple of the step.
- An empty step counts by 1. A step of at least 0.01 counts by that distance. A step below 0.01, zero, negative, or not a number changes nothing.
- Each modal has its own interval. A whole interval of at least 1 repeats a block of that many steps, then starts again, the same way rename repeats a block of names. Any other interval does not cycle.
- An empty or non-numeric start changes nothing. Number does not change cue name, command, fade, delay, color, or marker id. One undo is named TCM Number.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The row menu numbers the same selection rename uses, reading the first cue number, a step down to 0.01, and the existing interval.

## Impact

- `scripts/tcm-cues.lua` draws Rename and Number as row-menu items, opens one modal for each, and commits one undo.
- `src/cue_editor.lua` plans the numbers. `src/reaper_host.lua` writes them through the existing cue-number edit.
- Rename keeps its current rules. The number modal's step and interval do not affect a rename.
- The row menu comes from the unarchived change `cue-row-menu`. This change adds Step and Number there and does not put them on the toolbar.
