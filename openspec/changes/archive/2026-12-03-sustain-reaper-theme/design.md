# Design

## Context

See proposal.md for why the Sustain site palette covers the whole REAPER surface. Default 7.0 paints many panels with images, so changing a color key in that theme does not change the panel. The site uses DM Sans for UI text and Bebas Neue for large titles. REAPER's theme does not draw the macOS menu bar or the native file dialog.

## Goals / Non-Goals

**Goals:**

- One theme zip whose panels, lists, editors, and cursors follow the palette.
- One palette source that the TCM windows read.
- Theme-drawn text in DM Sans.

**Non-Goals:**

- Restyling native macOS menus and file dialogs.
- Replacing a track, item, or marker color stored in the project.
- Selecting the theme in the open Mr24 session.
- Using Bebas Neue for track names, item labels, toolbars, or lists.

## Decisions

### A dedicated theme, not a recolor of Default 7.0

The theme is a new `.ReaperThemeZip`. Its panel, transport, toolbar, and list images are drawn from the palette, or are absent where a color key paints the surface. The color keys for arrange, tracks, mixer, transport, toolbar, timeline, markers, regions, items, peaks, MIDI editor, routing, docks, and generic lists are set from the palette.

The rejected alternative is editing Default 7.0's color keys only. Those keys are covered by that theme's images, so the surface would stay the default gray.

### The accent is interactive, and record stays red

`#6CBB89` is selection, the armed toolbar, and the play cursor. `#7DD49B` is hover. Text on that fill is `#0A0A0A`, as on the site's primary button. The edit cursor is `#F5F5F0`.

Record arm uses `#C4453C`. The site has no warning color. Painting record arm in the accent green would make it look selected.

Meters stay on the ordinary scale: green, then yellow, then red. They are not recolored to the accent or to the record red.

### Uncolored tracks alternate, stored colors win

Uncolored odd and even tracks are `#0A0A0A` and `#1A1A1A`. A stored track, item, or marker color is not rewritten. Peaks on an uncolored item are `#F5F5F0`. Grid lines and dividers are `#2A2A2A` or the 7% white hairline.

Envelope line colors stay a distinguishable set and are not all `#6CBB89`.

### DM Sans is the only UI face

REAPER's UI font is DM Sans. The theme package includes the font so the face is available. Bebas Neue is the site's display face and is not assigned to a REAPER text role.

The rejected alternative is Bebas Neue for track names. It is a headline face and is hard to read at track-label size.

### TCM windows read the same palette

A small palette module holds the hex values. The cue list and the parked waveform window use it for background, text, muted text, and accent, and draw with DM Sans. The module is not a REAPER theme and does not select one.

## Risks / Trade-offs

- [Default 7.0 images hide color keys] → This theme does not reuse those panel images unchanged.
- [REAPER cannot theme the macOS menu] → The spec leaves that menu system-drawn.
- [DM Sans is not installed] → The theme package carries the font, and the UI font preference names DM Sans.
- [Activating the theme changes the open show's look] → Implementation builds the theme and does not select it until asked.

## Migration Plan

Add the palette, the theme zip, and the TCM window colors. Leave the running REAPER theme as it is. Rollback is leaving the previous theme selected and the previous window colors in the scripts.

## Open Questions

None.
