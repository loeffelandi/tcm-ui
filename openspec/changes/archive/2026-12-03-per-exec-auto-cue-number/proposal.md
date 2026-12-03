# Proposal

## Why

A new cue is stored with an empty cue number, so the operator has to number every hit by hand. Timecode Mate fills that number from the other cues on the same executor, and a missing number should say so instead of looking like a duplicate.

## What Changes

- **BREAKING:** The create action and Add above / Add below assign a cue number on that executor. The first cue is `1`. A cue appended after the last numbered cue gets the next free whole number. A cue placed between two numbered cues gets the first free number that sorts between them: a whole number, then a tenth (`2.1`), a hundredth (`2.01`), then a thousandth (`2.001`, `2.002`). When no such number exists, the cue number stays empty.
- When that assignment fills a number and the new cue has no name, the name becomes `Cue` plus the number (`Cue 2.001`). A name that is already set stays. Command, fade, and delay stay empty. The new marker id is not copied into the cue number.
- The number is chosen from every sub-track of the executor folder. Another executor starts at `1`. Moving a cue, renumbering a selection, and editing a field do not run this assignment again.
- An empty cue number is not a duplicate. Its Cue cell shows the same warning icon, and the tooltip is `Cue number is missing`. `Off` and `Kill` with an empty number show no icon. A repeated non-empty number still lists the other times.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Creating a cue assigns the next number on its executor and a `Cue N` name when the name is empty. An empty number warns that the cue number is missing instead of counting as a duplicate.

## Impact

- `src/cue_editor.lua` plans the number and the name. `src/reaper_host.lua` passes that executor's cues into the create action and into Add above / Add below.
- `src/cue_list.lua` and `scripts/tcm-cues.lua` split the missing-number tooltip from the duplicate tooltip.
- Existing cues keep the numbers and names they already have. A cue on a track that is not inside an executor folder still gets an empty marker name.
