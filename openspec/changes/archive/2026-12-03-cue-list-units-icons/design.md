# Design

## Context

See proposal.md for why the units and the toolbar are changing. `draw_rows` in `scripts/tcm-cues.lua` sets the headings `Zeit` and `Delta` and is the table used by the list, the side-by-side columns, and the tabs. Cell text comes from `src/cue_list.lua`: three decimal places, and the live countdown already ends in `s`. The fade bar draws the cue time over the Zeit cell.

The toolbar draws a line icon, then a visible German label. `icon_button` builds the button caption from the label and paints the icon on its left. The search field is `InputText` with the label `Suche`, which ReaImGui draws beside the field. ReaImGui is 0.10.0.5.

## Goals / Non-Goals

**Goals:**

- One heading change covers every layout, because they share `draw_rows`.
- Icon-only controls keep the existing line icons, the armed accent fill, and the dark armed icon.
- The German name stays available as hover text, so the existing smoke checks that look for those words still find them.

**Non-Goals:**

- Appending the unit to every cell, or changing Fade and Delay.
- Making Gewählter Executor, Live, Alle auswählen, Auswahl aufheben, or Umbenennen icon-only.
- Changing the theme, the icon strokes, or the parked waveform window.

## Decisions

### The unit sits in the heading

`TableSetupColumn` uses `Zeit (s)` and `Delta (s)`. The cell values stay `%.3f`. The live countdown stays `-%.1fs`. The fade-bar label stays the cue time.

Putting ` s` on every value was rejected. The Zeit cell already switches between the time, the countdown, and the fade bar, and the unit would be repeated on every row. The heading is the same in all three layouts.

### Four controls drop the visible label

Liste, Nebeneinander, and Tabs stay buttons. The caption is no longer the German word. The icon is painted in the button, idle `#F5F5F0`, armed `#0A0A0A` on the accent fill. Hovering the button shows Liste, Nebeneinander, or Tabs.

Suche keeps the text field. The `InputText` label becomes a hidden id, so the word Suche is not drawn. The search icon stays. Hovering the icon or the field shows Suche.

Hover text uses the tooltip call that ReaImGui 0.10.0.5 already provides. No new dependency.

Icon-only for the whole toolbar was rejected. The proposal keeps labels on the controls that name a mode or an action in a longer phrase.

### Tests look at the script text

The smoke checks that search for `Suche` and `Nebeneinander` keep passing because those words are the hover text. A check asserts that the script contains `Zeit (s)` and `Delta (s)`.

## Risks / Trade-offs

- [A hidden `InputText` label changes the widget id and clears the field's undo stack] → The hidden id stays `Suche`, so the widget id does not change.
- [An icon-only button is too small to hit] → The button keeps a fixed size large enough for the 12px icon and the existing padding.
- [Hover text is unavailable without a pointer] → The names stay in the script as the tooltip strings. No second visible label is added.

## Migration Plan

No stored data changes. Rollback is restoring the two heading strings and the four visible labels.

## Open Questions

None.
