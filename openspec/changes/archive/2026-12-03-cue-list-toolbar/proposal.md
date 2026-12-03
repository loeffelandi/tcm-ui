# Proposal

## Why

The cue list toolbar draws icons on top of their labels, and select, live, and settings sit in one crowded row. The list needs a single selection control in the table header, a Live control that is itself the switch, and the settings gear at the right edge.

## What Changes

- Remove the Select all and Clear selection toolbar buttons. Each cue table gets one checkbox in the header of the selection column. It selects that table's cues or clears them.
- Live is a button labeled Live. The button is the switch. It shows no checkbox and no extra icon. It looks armed while live mode is on.
- Rename is a text button labeled Rename, with no icon. The name field and Interval stay labeled and sit with it.
- The settings gear stays icon-only and moves to the right edge of the toolbar. Search, Selected executor, the layout icons, Live, and the rename fields stay on the left, in that order.
- **BREAKING** for the toolbar only: Select all and Clear selection are no longer separate controls.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Selection moves from two toolbar buttons to the table header. Live and Rename drop the colliding icon treatment. The settings gear is right-aligned.

## Impact

- `scripts/tcm-cues.lua` draws the toolbar and the table header.
- `tests/cue_list_view_test.lua` currently expects Select all and Clear selection in the script.
- The parked waveform window and the new-cue action stay as they are.
- `cue-list-english` is complete and not archived. This change does not modify the requirements that change already modifies, so either can be archived first.
