# Proposal

## Why

A long cue list scrolls its column headings out of view, so the user loses which field each column is while reading later rows.

## What Changes

- While a cue table scrolls vertically, its column header row stays fixed at the top of that table.
- The delta heading stays clickable while frozen.
- List, Side by side, and Tabs each keep their own sticky header.
- No column is frozen horizontally.
- The executor heading above a table (Side by side / Tabs) and the toolbar stay outside the table scroll.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Cue table column headers stay visible while the table scrolls vertically.

## Impact

- `scripts/tcm-cues.lua` freezes the header row of each cue table.
- `tests/cue_list_view_test.lua` asserts the freeze call.
