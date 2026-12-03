# Proposal

## Why

Zeit and Delta show bare numbers, so the unit is not visible. The layout switch and the search field repeat their names beside icons and crowd the cue-list toolbar.

## What Changes

- The Zeit and Delta headings show the unit seconds, as `Zeit (s)` and `Delta (s)`. The cell values stay seconds with three decimal places. The live countdown stays as it is.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Zeit and Delta headings include the seconds unit. Toolbar icons belong to `cue-settings-menu`.

## Impact

- `scripts/tcm-cues.lua` draws the two headings and the toolbar. The search field and the layout buttons lose their visible labels and gain hover text.
- Smoke tests that look for the German names still find them in the hover text. A check needs to see the unit in the headings.
- Fade, Delay, the theme, and the parked waveform window are unchanged.
