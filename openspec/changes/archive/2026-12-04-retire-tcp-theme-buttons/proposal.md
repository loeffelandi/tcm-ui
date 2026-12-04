# Proposal

## Why

The TCP theme patch did not render in the real theme, and the executor-mode-toggle change removed the startup patch. ADR 0004 and the reaper-theme spec still require the track-panel buttons, and roughly 600 lines of patch code have no caller. ADR 0013 now supersedes ADR 0004 and retires the patch; the spec and the dead code must follow.

## What Changes

- **BREAKING** (spec'd behavior): the track-panel color and mode buttons are retired. Mode and color stay reachable through the cue window toolbar and the ExecConfig dialog.
- Remove the six TCP-button requirements from the reaper-theme spec; add one requirement that TCM never modifies theme files.
- Delete `src/theme_buttons.lua`, the theme-button state/follow/remove code in `src/reaper_host.lua`, and the `tcm_probe` TCP button.
- Add a source-grep test that pins: no script calls the theme-button functions and no first-party code writes theme files.

Out of scope: the cue window's theme-following paint and system font (unchanged), the installer's theme behavior (unchanged), the ExecConfig and toolbar mode/color controls (unchanged).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reaper-theme`: remove the six track-panel button requirements; add the rule that TCM leaves theme files unchanged.

## Impact

- Code: `src/theme_buttons.lua` (deleted), `src/reaper_host.lua` (theme-button section), any reference to the `tcm_probe` button.
- Tests: new source-grep guard; existing theme tests keep covering the window paint.
- ADRs: 0013 supersedes 0004 (already created and linked).
