# Proposal

## Why

Framerate and Syntax sit in the cue-list toolbar, and Select all and Clear selection still take a full label. The toolbar is too crowded for the controls the user reaches while editing.

## What Changes

- A gear icon opens a menu. Framerate and Syntax move into that menu and leave the toolbar. Their labels stay Framerate and Syntax inside the menu.
- Select all and Clear selection become icon-only. Hovering shows the English name. The check and the clear icon stay.
- Search, the layout icons, Live, Selected executor, and Rename stay as they are.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The toolbar gains a settings gear. Select all and clear selection drop their visible labels. Framerate and Syntax are not toolbar controls.
- `project-frame-rate`: The Framerate control is shown in the settings menu. Opening the cue list still applies a missing rate, and it does not place Framerate on the toolbar.

## Impact

- `scripts/tcm-cues.lua` moves the two combos into the gear menu and draws Select all and Clear selection as icon buttons.
- The frame-rate behavior is unchanged apart from where the control is drawn. Syntax choices and the marker rewrite are unchanged.
- The theme and the parked waveform window are unchanged.
