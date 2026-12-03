# Design

## Context

See proposal.md for why. Cue color is the item `I_CUSTOMCOLOR`. Executor color is the folder track `I_CUSTOMCOLOR`. `colors.shown` still decides the marker color. The list currently paints the shown color in the selection column.

## Goals / Non-Goals

**Goals:**

- A Color column that shows only the cue color.
- An executor column filled with the folder track color, which edits that color.
- Drag to reorder columns. The selection checkbox stays first.
- The running fade bar and a live countdown use the executor color when it is set.
- An action on the selected track sets that executor color.

**Non-Goals:**

- A new theme, and a custom control drawn inside the track panel.
- Changing which color the marker stores.
- The parked waveform window.

## Decisions

### The color column does not fall back

An empty cue color stays empty in the Color column. The executor color is visible on the executor column instead. The rejected alternative is one swatch that shows whichever color is in effect, which hides whether the cue has its own color.

### Reorder uses the table flag

`ImGui_TableFlags_Reorderable` lets the user drag headings. The selection column uses `NoReorder`. The delta heading is a table header so it can be dragged, and a click still switches prev and next. Saved column order stays in the ImGui table settings.

### The track action writes the folder track

The executor color is the folder track color. The action colors that folder when the selected track is the folder or a child of it. A track outside a folder gets its own track color, and no cue marker is rewritten.

## Risks / Trade-offs

- [A saved table layout from the old column count resets widths] → The color column has a fixed width so the swatch stays visible.
- [The track panel has no slot for a script button without a theme] → The action is in the action list. The executor column is the control in the cue list.

## Migration Plan

No stored cue data changes. Reload the cue list to see the columns. Register the track action by running its loader once inside REAPER.

## Open Questions

None.
