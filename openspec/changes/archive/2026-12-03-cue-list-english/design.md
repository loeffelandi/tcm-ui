# Design

## Context

See proposal.md for why. `gap_text` and `time_from_delta` in `src/cue_list.lua` use the preceding cue only. `draw_rows` in `scripts/tcm-cues.lua` prints `Delta (s)` as a static column heading and is shared by every layout. The visible German strings are the headings, the toolbar, the interval field, the color button `Wie Executor`, and the undo names `TCM Farbe`, `TCM Zeit`, and `TCM Umbenennen`.

## Goals / Non-Goals

**Goals:**

- One mode value, default `prev`, read by the gap and by the time edit.
- The heading is the control that shows the mode and switches it. The same heading is used in every layout.
- Existing prev tests stay valid when the mode argument is omitted.

**Non-Goals:**

- Remembering the mode after the window closes.
- Translating the parked waveform window or the new-cue action.
- Changing the seconds format, the order, or the filter's neighbor rule.

## Decisions

### The heading is Δ prev or Δ next

The delta header cell is a button, not the static word Delta. It reads `Δ prev` or `Δ next`. The tooltip is the full sentence, so the relationship and the unit are both written. Clicking switches the mode and does not write a marker.

A wordless Δ with the explanation only in a tooltip was rejected. The direction has to be visible without hovering.

### Next uses the following cue as the anchor

`gap_text` in next mode returns the following cue's time minus this cue's time, or empty for the latest cue. `time_from_delta` in next mode returns the following cue's time minus the typed number. The following cue does not move. Omitted mode means prev, so the current tests keep their meaning.

### English replaces the cue-list strings in place

The replacements are Time (s), Command, Search, Selected executor, List, Side by side, Tabs, Select all, Clear selection, Rename, Interval, Match executor, TCM Color, TCM Time, and TCM Rename. `cue-settings-menu` names the same toolbar strings, so the two changes do not introduce a second vocabulary.

## Risks / Trade-offs

- [The symbol is easy to miss] → `prev` or `next` is part of the heading, and the tooltip is a full sentence.
- [A next-mode edit is a different sum] → The anchor is specified, and the following cue stays put.

## Migration Plan

No stored data changes. The mode starts at prev on every open. Rollback restores the previous-only gap and the German strings.

## Open Questions

None.
