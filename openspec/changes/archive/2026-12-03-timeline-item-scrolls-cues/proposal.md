# Proposal

## Why

Clicking a cue item in the arrange view selects it there, and TCM Cues stays where it was. The matching row has to be found by hand.

## What Changes

- Selecting one cue item in the arrange view scrolls that cue into view in TCM Cues and selects that cue alone. Other cue selections in the list are cleared. The cue's fields stay unchanged.
- Selecting an item that is not a cue does not move the list and does not change the list selection.
- Selecting more than one cue item does not move the list.
- Live mode still marks the cue at the play position. A click still scrolls to the clicked cue. Live mode does not scroll back to the marked cue until that mark changes.
- Search and the executor or track filter stay as they are. A cue they hide is not scrolled into view.
- The list layout scrolls its table. Side by side scrolls the column that contains the cue. Tabs shows that cue's executor tab and scrolls that table.
- The click does not move the play position and does not rewrite a marker.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Selecting one arrange cue item scrolls that cue into view and selects it. Live mode no longer pulls the list back until the marked cue changes.

## Impact

- `scripts/tcm-cues.lua` watches the arrange selection and scrolls the matching row.
- `src/reaper_host.lua` can report the selected cue item.
- Tests cover the scroll and the cases that must not move the list.
