# Proposal

## Why

Cue and executor colors share one swatch, so a cue with no color of its own looks like it has the executor color. The executor color is the folder track color, and the list should show that on the executor column, let the user change it there and on the selected track, and use it for the live cue that is still running.

## What Changes

- The color field is its own column at the front. It shows only the cue's own color and is empty when the cue has none.
- The executor column is filled with that executor's track color. Choosing it sets the folder track color.
- The user can drag the columns into another order.
- While live mode shows a running fade, the bar uses the executor's track color. A live countdown uses that color too. An executor with no color keeps the play-cursor color for the bar.
- The selected track has an action that sets the executor color. A track inside a folder sets that folder. The folder track sets itself.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The color column, the executor column, column order, the running fade color, and the track color action.

## Impact

- `scripts/tcm-cues.lua` draws the columns and the live colors.
- `scripts/tcm-track-color.lua` sets the color of the selected track's executor.
- `scripts/install.sh` registers that action.
- Marker names stay unchanged. The marker color still follows the shown color.
- `cue-list-english` is complete and not archived. This change does not modify the heading requirements that change modifies. Those heading lists gain the color column in that change so the two stay consistent.
