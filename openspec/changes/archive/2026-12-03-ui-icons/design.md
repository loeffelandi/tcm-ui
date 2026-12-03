# Design

## Context

See proposal.md for why the cue list and the toolbar need icons. The cue list draws its controls with ReaImGui. The Sustain theme package points `ui_img` at a folder that has no toolbar or transport images, so those buttons fall back to text on the light panels. The waveform window stays parked.

## Goals / Non-Goals

**Goals:**

- One line-icon style for the cue list and for the main toolbar and transport.
- German labels stay on the cue list.
- Toolbar and transport icons sit on `#0A0A0A`.

**Non-Goals:**

- Replacing every icon in the REAPER icon library.
- Restyling the track panel, mixer, or media-item images.
- Icon-only cue-list controls.
- Drawing macOS menus.

## Decisions

### Cue-list icons are drawn next to the label

Each named control draws a small line icon, then the existing German label. The icon uses `#F5F5F0`. On an armed control the icon uses `#0A0A0A`, matching the text already drawn on the accent fill. The icons are search, filter, list, columns, tabs, live, select-all, clear, and rename.

The rejected alternative is icon-only buttons. The labels are the names the list already uses.

### Toolbar and transport icons are theme images

The theme folder gains line-icon PNGs for the named toolbar and transport actions, including the on and off states those buttons already switch. Idle strokes are `#F5F5F0`. An on state is `#6CBB89`. Hover, where the button has a hover image, is `#7DD49B`. Record on is `#C4453C`. The toolbar and transport background images are flat `#0A0A0A`.

The rejected alternative is recoloring the whole Default 7.0 image set. This change covers the main toolbar and the transport, which are the controls that currently read as text.

## Risks / Trade-offs

- [A toolbar button outside this set still falls back to text] → The set is the main toolbar and the transport. Other toolbars stay as they are until a later change.
- [Light toolbar chrome would hide a `#F5F5F0` icon] → The toolbar and transport backgrounds are part of this change and are `#0A0A0A`.
