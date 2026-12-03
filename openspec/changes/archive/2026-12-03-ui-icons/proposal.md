# Proposal

## Why

The cue list and the REAPER toolbar are words and fallback glyphs. The actions are hard to scan, and the toolbar sits on the light fallback because the theme shipped no icons.

## What Changes

- Each cue-list control keeps its German label and gains a line icon in the Sustain palette: search, the selected executor, list, side by side, tabs, live, select all, clear selection, and rename.
- An armed cue-list control draws its icon in `#0A0A0A` on the accent. An idle icon is `#F5F5F0`.
- The main toolbar and the transport draw line icons for their standard actions. Idle icons are `#F5F5F0`, an on or armed icon is `#6CBB89`, hover is `#7DD49B`, and record is `#C4453C`.
- The toolbar and the transport use the background `#0A0A0A`, so those icons sit on the dark surface.
- Native macOS menus stay system-drawn. Stored track, item, and marker colors stay.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The cue list controls show a line icon beside the existing label.
- `reaper-theme`: The main toolbar and the transport show line icons on the dark palette.

## Impact

- Cue-list icons are drawn by the cue list script. Toolbar and transport icons are images in the Sustain theme package. Tests check the cue-list labels still exist and the theme package contains the toolbar and transport icons in the palette colors.
