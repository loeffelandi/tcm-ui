# Design

## Context

See proposal.md for why. In Tabs and Side by side the Track cell uses `row.subtrack` as its text and the track color as its fill. A cue on the executor track has an empty subtrack, so the cell is a colored bar with no name. The list layout already uses `executor_label`, which is the executor name alone in that case and `Executor/Track` on a child. The header above the table already shows the executor name and color.

## Goals / Non-Goals

**Goals:**

- The Track cell text is a pure function of the executor name and the child track name.
- The fill path for this column stays the track color.

**Non-Goals:**

- An ADR. The check is the label function and the cell calling it.
- Changing `executor_label` or the list column.

## Decisions

### The Track cell names the child, or the executor when there is no child

`cue_list.lua` gains `track_label(folder, subtrack)`. A non-empty subtrack returns that name. An empty subtrack returns the folder name. Both empty returns an empty string.

`executor_cell` uses `track_label` when the column is Track, and keeps `executor_label` for the list. The fill line stays `track_color ~= 0 and "track" or "none"`. On the executor track, `track_color` is that track's color, so the bar the screenshot shows keeps its color and gains the name.

Rejected alternative: reuse `executor_label` in the Track column. On a child that returns `Drums/Hats`. The header already says Drums, and the existing rule is that the Track cell does not repeat it. The cost of the slash form is a wider cell and a name the column was built to avoid.

Rejected alternative: leave the executor-track cell blank. That is the current row. The cue has a track, and the cell does not say which.

Invariant: a child row's Track text equals the child name and contains no slash. An executor-track row's Track text equals the executor name. What breaks: Hats under Drums reads Drums or Drums/Hats, or a cue on Drums reads nothing. `tests/cue_list_view_test.lua` asserts `track_label`. A source check asserts the Track branch calls `track_label` and the list branch still calls `executor_label`.

The choice is one string per drawn row. The column already computes a label per row. No cue scan is added. The frame budget stays the visible rows plus a constant. The published 10 ms p95 and 5 ms p50 are not retuned.

The cell still does not write a marker. An empty executor name stays blank and shows no message. One window, one project. Every cue on that executor track shows the same name. A child cue in the same table shows only its own track.

## Risks / Trade-offs

- [The header and the cell both say Drums] → That is the point of the row. The header stays the column title. The cell names the track the cue is on, which is the executor track.
- [A child and the executor share a name] → The cell shows that string once. It does not add a slash.

## Migration Plan

No stored value. Rollback is reverting the change. There is no data migration.
