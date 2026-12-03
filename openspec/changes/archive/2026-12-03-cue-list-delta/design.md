# Design

## Context

See proposal.md for why the cue list needs the gap. The list already edits an absolute time in the Zeit column through `apply_cue_time`, which moves the item and the marker and keeps the marker id and name. `cue_list.lua` has no time-gap function. The waveform window stays parked.

## Goals / Non-Goals

**Goals:**

- One gap value per cue, computed from the whole song, and the same value in every layout.
- Editing that value reuses the existing time move.

**Non-Goals:**

- Moving every following cue to keep its own gap.
- Applying one delta to the checkbox selection.
- Coloring the row from the marker color.
- Adding the column to the waveform window.

## Decisions

### The preceding cue is the previous cue in the song

Cues are ordered by time, then by marker id. Delta is this cue's time minus the preceding cue's time. Search, the executor filter, and the layout do not pick a different predecessor. The first cue has no predecessor, so the cell is empty and an edit there does not move it.

The rejected alternative is the previous visible row. A search would change the gap, and confirming it would jump across the hidden cue. The other rejected alternative is the previous cue of the same executor. Delta would then mean a different gap in the song list than on that executor's tab.

### The gap is computed in the pure list module

`cue_list.lua` returns the preceding cue and the gap. The text is `%.3f` seconds. There is no project offset. The module does not call the host.

The rejected alternative is computing the gap while drawing the table. The tests would then need the window.

### A confirmed number becomes an absolute time

The editor turns a numeric delta and the preceding time into `preceding + delta`. The list calls the existing time move with that time. A non-number, and an edit on the first cue, does not call the move. A negative number is allowed and can place the cue before its old predecessor. The selection is not consulted.

The rejected alternative is shifting every later cue by the same amount. The request is to move the cue whose delta was edited.

## Risks / Trade-offs

- [A tab can show a gap larger than the space to the row above, because another executor's cue sits between them] → Delta means the same gap in every layout, so an edit does not depend on which tab is open.
- [A negative delta reorders the list on the next frame] → The spec allows that move. The marker id stays, so the row is still the same cue.
