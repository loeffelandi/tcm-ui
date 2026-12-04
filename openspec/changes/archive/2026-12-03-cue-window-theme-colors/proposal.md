# Proposal

## Why

The cue list and the waveform window always paint the Sustain palette and DM Sans, so they stay black and green when REAPER is on Default 7 or another theme. The windows should sit on the theme that is already loaded. A second theme is not part of this change.

## What Changes

- **BREAKING** A TCM window takes its chrome from the loaded REAPER theme: window background, text, muted text, edit wells, borders, buttons, tabs, the marked row, and the selected control. It does not paint the Sustain hex values when another theme is active.
- **BREAKING** TCM window text uses the system UI font. It does not load DM Sans.
- Idle cue-list icons use the theme text color. An armed control uses the theme's selected-control fill and the text color that sits on that fill. The live fade bar uses the theme's play-cursor color.
- A stored cue color and a stored executor color stay those colors. Search still highlights the match. The last played cue is still marked.
- While the Sustain theme is the loaded theme, those chrome colors remain the Sustain palette, because that theme supplies them.
- The Sustain theme package, its toolbar and transport icons, and the installer that selects that theme stay as they are.

## Capabilities

### New Capabilities

### Modified Capabilities

- `reaper-theme`: TCM windows follow the loaded theme's chrome and the system UI font instead of always using the Sustain palette and DM Sans.
- `cue-editor`: Cue-list icons and the live fade bar use those theme chrome colors. Stored cue and executor colors stay.

## Impact

- `scripts/tcm-cues.lua` and `scripts/tcm-ui.lua` stop reading `sustain_palette` for window chrome and stop loading `themes/Sustain/DMSans-Regular.ttf`.
- The Sustain theme file, `src/sustain_palette.lua`, and `scripts/install.sh` stay. Arrange, mixer, and transport change only when the user selects a theme.
