# Proposal

## Why

The cue list search matches the cue number, the cue name, and the command. Finding every cue on one executor means typing a name that happens to contain that executor, or turning on the selected-executor filter, which follows the track selected in REAPER. The executor name is already a column, and it is the name people use to group a show.

## What Changes

- A cue stays visible when its executor name contains the search text, with the same case-insensitive substring match as the other searched fields.
- When the executor is the field that matched, the matching part of the executor name is highlighted.
- When more than one searched field contains the text, the leftmost of Executor, Cue, Name, and Befehl is the field that is highlighted.
- An empty search still hides nothing. The selected-executor checkbox is unchanged and still combines with the search.
- Time, fade, delay, and the bracket command stay out of the search.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Search narrows the list also by the executor name, and highlights that name when it is the matching field.

## Impact

- `src/cue_list.lua` decides which field matched.
- `scripts/tcm-cues.lua` draws the highlight in the Executor column.
- `tests/cue_list_view_test.lua` covers an executor hit.
- The cue-editor spec requirement for search.
