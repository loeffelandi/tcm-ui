# Proposal

## Why

TCM-UI was shipping its own REAPER theme and selecting it on install. The windows already follow whatever theme is loaded, and a second theme is no longer part of the product.

## What Changes

- **BREAKING** The install no longer copies a theme into REAPER and no longer selects one. Arrange, mixer, and transport stay on the theme the user already loaded.
- The Sustain theme package, its icons, DM Sans, and the palette module leave the repository.
- A TCM window still paints its chrome from the loaded REAPER theme. Its text stays the system UI font.
- Cue-list icons use that theme's text color and the text color that sits on a selected control. They no longer use a fixed palette.

## Capabilities

### New Capabilities

### Modified Capabilities

- `reaper-theme`: TCM-UI does not ship or select a REAPER theme. The window chrome requirements stay.
- `cue-editor`: Scenarios and icon colors stop naming the Sustain theme and use the loaded theme instead.

## Impact

- `scripts/install.sh` stops copying and selecting a theme. `themes/` and `src/sustain_palette.lua` go away.
- `scripts/check.sh` stops running the Sustain palette and theme tests. `README.md` no longer describes a theme install.
