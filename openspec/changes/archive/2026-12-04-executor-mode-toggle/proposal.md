# Proposal

## Why

An executor's mode decides whether its cues hold or flash, and its color is how it is recognized in the arrange view. Neither had a usable control in one place: a REAPER track icon is display-only, theme patching did not render, and an inline glyph in the cue row was too small to notice. A dialog that lists the executors puts both settings where the operator already works.

## What Changes

- The cue window toolbar gains an `ExecConfig` button after the nudge buttons, separated by the usual toolbar divider.
- The button opens a modal dialog that lists every executor of the project with its name, its mode, and its color.
- In that dialog each executor can be set to `status` or `bump` and can be given an executor color.
- Every mode change and every color change is one undo step named `TCM Mode` or the existing color undo name.
- Out of scope: the REAPER track panel, patching the theme, the mixer and envelope panels, and any change to what status and bump mean.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `executor-timeline`: a new requirement states that the executor configuration dialog lists the executors and sets their mode and color.

## Impact

- `src/cue_window/toolbar.lua` draws the button and the modal.
- `src/reaper_host.lua` lists executors and reads and sets a mode and color by executor name.
- The theme-button status line and the startup theme patch are removed from the cue window.
- No project file and no marker name is affected.
