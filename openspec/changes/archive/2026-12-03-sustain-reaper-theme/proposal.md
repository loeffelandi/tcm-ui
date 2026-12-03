# Proposal

## Why

REAPER still wears its own theme, so the arrange view, mixer, and dialogs do not belong to the same surface as Sustain. Coloring only the TCM windows would leave the rest of REAPER unchanged.

## What Changes

- A REAPER theme colors the whole application surface from the Sustain site palette at `https://www.sustain-vt.de`: background `#0A0A0A`, raised surface `#1A1A1A`, alternate surface `#2A2A2A`, well `#111111`, text `#F5F5F0`, muted text `#888888`, accent `#6CBB89`, accent hover `#7DD49B`, accent dim `#4A9A6A`, and a white hairline at 7% opacity.
- The theme covers arrange, track panels, mixer, transport, toolbars, timeline, marker and region lanes, media items, MIDI editor, routing, docks, tabs, and REAPER's own lists and dialogs.
- Selection, the armed toolbar state, and the play cursor use the accent green. Text on an accent fill is `#0A0A0A`.
- Record-armed controls use `#C4453C`. That red is not on the site. Record must not look like the green accent.
- Theme-drawn text uses DM Sans. Bebas Neue stays off track names, item labels, toolbars, and lists. On the site it is the display face only.
- A track, item, or marker color stored in the project stays. Uncolored tracks alternate `#0A0A0A` and `#1A1A1A`.
- Peaks on an uncolored item are `#F5F5F0`. Grid lines and dividers stay quieter than the text.
- Envelope lines stay distinguishable from each other. Meters stay green, yellow, and red, and are not recolored to the accent.
- Native macOS menus and native file dialogs stay system-drawn.
- TCM windows use the same palette and DM Sans. They are not a substitute for the REAPER theme.
- Activating the theme on the open show is out of scope until it is asked for.

## Capabilities

### New Capabilities

- `reaper-theme`: The Sustain color and type palette across the REAPER surface, including the TCM windows.

### Modified Capabilities

## Impact

- A new REAPER theme file, its images, and DM Sans as the UI face.
- TCM windows read the same palette instead of a private gray.
- The open Mr24 session is not switched to the theme by this change.
