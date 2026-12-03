# Design

## Context

See proposal.md for why the fade is shown. `time_text` in `src/cue_list.lua` already returns the countdown for a cue after the play position and the cue time for the marked cue. The Zeit column is an input in `draw_rows`, which every layout uses. Fade is the number already stored on the cue, in seconds, such as `2`.

## Goals / Non-Goals

**Goals:**

- A pure remaining-fraction for one cue, tested without REAPER.
- The Zeit cell draws that fraction while the cue is running and the cell is not being edited.

**Non-Goals:**

- Changing `time_text`, the countdown, Delta, or the marked-row highlight.
- Starting the bar after Delay.
- A bar on the waveform window.
- An ADR.

## Decisions

### The fraction lives next to the countdown

`cue_list` gains a function that returns the remaining fraction or nothing. It returns 1 when the play position is the cue time, the remaining share of the fade while the position is inside the fade, and nothing before the cue, at the end of the fade, when live mode is off, or when the fade is empty, zero, or not a number. Delay is not read. The module still must not contain `reaper`.

A filling bar of the elapsed time was the alternative. The remaining width matches the countdown, which already shows what is left, and it is visible at the moment the cue starts.

### The Zeit cell swaps to the bar while the fade runs

While the fraction is present and that Zeit cell is not the active edit, the cell draws a progress bar of the remaining fraction in `#6CBB89` with the cue time as its label. The label color on the bar is `#0A0A0A`. A click on the bar opens the existing time input, so the cell can still be edited. While the input is active, the bar is not drawn. A cue that is not running keeps the input it has today.

Drawing the bar behind the input was rejected because the input paints its own background over it. A bar across the whole row was rejected because the request is the Zeit cell.

### One draw path covers every layout

The bar is drawn where `draw_rows` already draws Zeit. The list, the side-by-side columns, and the tabs all use that path.

## Risks / Trade-offs

- [The progress bar is not an editor] → A click returns the existing time input until the edit ends.
- [Overlapping fades] → Each cue in its own window draws its own bar. The countdown on a later cue is unchanged.
- [A fade stored as frames] → The stored fade is seconds, the same number the Fade column edits. A non-numeric value draws no bar.

## Migration Plan

No stored data changes. Rollback is removing the bar from the Zeit cell. Existing fades stay as they are.
